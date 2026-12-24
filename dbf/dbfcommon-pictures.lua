-- PDF pictures: what the classes do with them before LuaTeX puts them into the document.
-- SPDX-License-Identifier: MIT
--
-- Browsers, office programs and LaTeX itself write tags into their PDF files. In the code of a page,
-- tags are marks such as "this is part 3" or "this only decorates". In a document, such a mark would
-- mix with the document's own tags: "part 3" would be the wrong part, and screen readers would read
-- words from the picture there. So this file writes the picture anew without marks. What the picture
-- shows, its alternative text says. With print=cmyk, the colours change on the way (dbfdoc-cmyk.lua).

local pictures = {}
dbf.pictures = pictures

---------------------------------------------------------------------------------------------------
-- The code of a page
---------------------------------------------------------------------------------------------------

-- The pieces that this code consists of, as patterns for LPeg. A text or a small picture within the
-- code can contain anything, even what looks like a command. So `rest` takes these in one piece.
local C, Cs, P, R, S, V = lpeg.C, lpeg.Cs, lpeg.P, lpeg.R, lpeg.S, lpeg.V
local space, sign = S(" \t\r\n\f\0"), S(" \t\r\n\f\0()<>[]{}/%")
local comment = P("%") * (1 - S("\r\n")) ^ 0
local gap = (space + comment) ^ 1
local stop = #(sign + -P(1))
local name = "/" * (1 - sign) ^ 1
local text = P({ "(" * (P("\\") * P(1) + (1 - S("()")) + V(1)) ^ 0 * ")" })
local image = P("BI") * #sign * (1 - space * P("EI") * stop) ^ 0 * space * P("EI")
local rest = text + image + comment + name + (1 - sign) ^ 1 + 1
pictures.code = {
  gap = gap, name = name, rest = rest, stop = stop,
  number = S("+-") ^ -1 * (R("09") ^ 1 * (P(".") * R("09") ^ 0) ^ -1 + P(".") * R("09") ^ 1),
}

-- A mark begins with BDC or BMC and ends with EMC; MP and DP set a mark at a single point. In front of
-- the command stand the kind of the mark and its data: "/P << /MCID 3 >> BDC". Marks of the kind OC
-- stay: they belong to the layers of a drawing, and some of these may be hidden.
local kept
local function begin_mark(kind)
  table.insert(kept, kind == "/OC")
  if kind ~= "/OC" then return " " end
end
local function end_mark()
  if not table.remove(kept) then return " " end
end
local marks
do
  local list = P({ "<<" * (text + "<" * (1 - S("<>")) ^ 0 * ">" + V(1) + (1 - S("<>"))) ^ 0 * ">>" })
  local data = gap ^ -1 * (list + name) * gap ^ -1
  marks = Cs((
    C(name) * (data * "BDC" + gap * "BMC") * stop / begin_mark
    + name * (data * "DP" + gap * "MP") * stop / " "
    + "EMC" * stop / end_mark
    + rest) ^ 0)
end

---------------------------------------------------------------------------------------------------
-- The file of a picture
---------------------------------------------------------------------------------------------------

-- The types of the objects in a PDF file, as LuaTeX numbers them.
local types = {
  boolean = 2, integer = 3, real = 4, name = 5, text = 6, array = 7, dictionary = 8, stream = 9, reference = 10,
}

local function name_code(value)
  return "/" .. value:gsub("[%c \128-\255#()<>%[%]{}/%%]", function(sign) return ("#%02X"):format(sign:byte()) end)
end
local function stream_code(entries, data)
  return "<< " .. entries .. " /Length " .. #data .. " >>\nstream\n" .. data .. "\nendstream"
end
local function packed_code(entries, code)
  return stream_code(entries .. " /Filter /FlateDecode", zlib.compress(code, 9))
end

-- Some dictionaries have a role. It comes from the name under which they stand, or from the dictionary
-- around them.
local roles = {
  CharProcs = "glyphs", ColorSpace = "spaces", ExtGState = "states", Group = "group", Resources = "resources",
}
local roles_within = { glyphs = "glyph", states = "state" }
-- What stays out, by role: what a page contains beside its drawing, tags, and old kinds of packing.
local left_out = {
  page = {
    AA = true, Annots = true, B = true, LastModified = true, Metadata = true, PieceInfo = true,
    StructParents = true, Tabs = true, Thumb = true,
  },
  packed = { Alternates = true, Length = true, OPI = true, StructParent = true, StructParents = true },
  unpacked = {
    Alternates = true, DecodeParms = true, Filter = true, Length = true, OPI = true, StructParent = true,
    StructParents = true,
  },
  catalog = setmetatable({ Pages = false }, { __index = function() return true end }),
}
-- What also stays out for the print shop. PDF/X-4 forbids three of these. With OPM, white would let the
-- colour below it shine through, and DefaultCMYK would stand for another press.
local left_out_in_print = {
  spaces = { DefaultCMYK = true },
  state = { HTP = true, OPM = true, TR = true, TR2 = true },
}

-- Returns the new file. The second result tells whether the picture contained marks, the third one is
-- the name of a font that is missing in the file. `inks` is dbf.cmyk if the colours have to change
-- as well. Then DefaultRGB says which red, green and blue the photos have, because they keep theirs.
local function rebuild(document, inks, is_logo)
  local objects, numbers, waiting = {}, {}, {}
  local has_marks, missing_font = false, nil
  local masked = false   -- the part belongs to a soft mask
  local write_dictionary
  local function add(code)
    table.insert(objects, code)
    return #objects .. " 0 R"
  end
  local default_rgb = inks and " /DefaultRGB [/ICCBased " .. add(packed_code("/N 3", inks.srgb)) .. "]"

  local function write(kind, value, detail, role)
    if kind == types.reference then
      local number = masked and -detail or detail   -- the same part can also belong to the drawing
      if not numbers[number] then
        numbers[number] = add("null")
        table.insert(waiting, { place = #objects, object = value, role = role, masked = masked })
      end
      return numbers[number]
    elseif kind == types.dictionary then
      return write_dictionary(value, role)
    elseif kind == types.array then
      local space = inks and inks.pattern_space(value, masked)
      if space then return space end
      local parts = {}
      for index = 1, #value do parts[index] = write(pdfe.getfromarray(value, index)) end
      return "[" .. table.concat(parts, " ") .. "]"
    elseif kind == types.name then
      return name_code(value)
    elseif kind == types.text then
      return detail and "<" .. value .. ">" or "(" .. value .. ")"
    elseif kind == types.real then
      return (("%.9f"):format(value):gsub("0+$", ""):gsub("%.$", ""))
    elseif kind == types.integer or kind == types.boolean then
      return tostring(value)
    end
    return "null"
  end

  local function new_code(code, resources)
    kept = {}
    local new = marks:match(code)
    has_marks = has_marks or new ~= code
    return inks and inks.change_colors(new, resources and resources.ColorSpace, is_logo, masked) or new
  end
  local function page_code(page)
    local parts = {}
    local contents = page.Contents
    if pdfe.type(contents) == "pdfe.stream" then contents = { contents } end
    for index = 1, #contents do parts[index] = pdfe.readwholestream(contents[index], true) end
    local owner = page   -- a page can take its resources from the pages above it
    while owner.Parent and not owner.Resources do owner = owner.Parent end
    return add(packed_code("", new_code(table.concat(parts, "\n"), owner.Resources)))
  end

  local function write_entries(source, role)
    local parts = {}
    local skipped, skipped_in_print = left_out[role] or {}, inks and left_out_in_print[role] or {}
    for index = 1, #source do
      local key, kind, value, detail = pdfe.getfromdictionary(source, index)
      local code
      if skipped[key] or skipped_in_print[key] then
        has_marks = has_marks or role ~= "page" and key:find("^StructParent") ~= nil
      elseif role == "page" and key == "Contents" then
        code = page_code(source)
      elseif not (inks and role == "resources" and key == "ColorSpace") then
        local before = masked
        masked = masked or role == "state" and key == "SMask"
        code = inks and inks.entry_code(source, role, key, masked)
          or write(kind, value, detail, roles_within[role] or roles[key])
        masked = before
      end
      if code then table.insert(parts, name_code(key) .. " " .. code) end
    end
    if inks and role == "resources" then
      local spaces = source.ColorSpace
      local entries = spaces and write_entries(spaces, "spaces") or ""
      if not (spaces and spaces.DefaultRGB) then entries = entries .. default_rgb end
      table.insert(parts, "/ColorSpace << " .. entries .. " >>")
    end
    return table.concat(parts, " ")
  end
  function write_dictionary(source, role)
    local kind, font = source.Type, source.FontDescriptor
    if kind == "Font" and source.Subtype ~= "Type0" and source.Subtype ~= "Type3"
      and not (font and (font.FontFile or font.FontFile2 or font.FontFile3)) then
      missing_font = source.BaseFont
    end
    return "<< " .. write_entries(source, kind == "Page" and "page" or role) .. " >>"
  end
  local function write_stream(source, entries, role)
    local is_code = entries.Subtype == "Form" or entries.PatternType == 1 or role == "glyph"
    local filter = entries.Filter
    if type(filter) ~= "string" then filter = filter and filter[#filter] end
    if is_code or filter == "LZWDecode" then   -- PDF/X-4 forbids this old kind of packing
      local data = pdfe.readwholestream(source, true)
      if is_code then data = new_code(data, entries.Resources) end
      return packed_code(write_entries(entries, "unpacked"), data)
    end
    return stream_code(write_entries(entries, "packed"), (pdfe.readwholestream(source, false)))
  end

  local root = add("<< /Type /Catalog " .. write_entries(pdfe.getcatalog(document), "catalog") .. " >>")
  local index = 1
  while waiting[index] do
    local part = waiting[index]
    local kind, value, detail = pdfe.getfromreference(part.object)
    masked = part.masked
    objects[part.place] = kind == types.stream and write_stream(value, detail, part.role)
      or write(kind, value, detail, part.role)
    index = index + 1
  end

  local parts, length, offsets = { "%PDF-1.6\n%\xE2\xE3\xCF\xD3\n" }, 15, {}
  for number, code in ipairs(objects) do
    table.insert(parts, number .. " 0 obj\n" .. code .. "\nendobj\n")
    table.insert(offsets, ("%010d 00000 n \n"):format(length))
    length = length + #parts[#parts]
  end
  table.insert(parts, "xref\n0 " .. #objects + 1 .. "\n0000000000 65535 f \n" .. table.concat(offsets))
  table.insert(parts, "trailer\n<< /Size " .. #objects + 1 .. " /Root " .. root .. " >>\n")
  table.insert(parts, "startxref\n" .. length .. "\n%%EOF\n")
  return table.concat(parts), has_marks, missing_font
end

---------------------------------------------------------------------------------------------------
-- LuaTeX and LaTeX ask
---------------------------------------------------------------------------------------------------

-- LuaTeX asks for the file of every picture. Where a PDF has to change, it gets a new file that exists
-- in memory only.
local known, count = {}, 0
local function find_picture(asked)
  local path = kpse.find_file(asked, "tex", true)
  if not path or not path:lower():find("%.pdf$") then return path end
  if not known[path] then
    known[path] = path
    local inks = dbf.cmyk
    local document = pdfe.open(path)
    local done, data, has_marks, missing_font
    if document and pdfe.getstatus(document) == 0 then   -- 0: not encrypted
      local is_logo = path:find(dbf.class_folder() .. "assets/logo/", 1, true)
      done, data, has_marks, missing_font = pcall(rebuild, document, inks, is_logo)
    end
    if document then pdfe.close(document) end
    if done and (inks or has_marks) then
      kpse.record_input_file(path)   -- so that latexmk notices when the picture changes
      count = count + 1
      known[path] = pdfe.new(data, #data, "dbfdoc" .. count)
    elseif inks then
      dbf.warn('The picture "' .. asked
        .. '" stays red, green and blue. So the file does not follow PDF/X-4.')
    end
    if missing_font then
      dbf.warn('The picture "' .. asked .. '" does not contain its font '
        .. missing_font .. ".\nSave it again with embedded fonts. PDF/UA requires them.")
    end
  end
  return known[path]
end
luatexbase.add_to_callback("find_image_file", find_picture, "dbf.find_picture")

-- How many transparency groups a page of a PDF picture brings: none or one.
function pictures.count_groups(file, number)
  local path = kpse.find_file(file:gsub('"', ""), "tex")
  local document = path and pdfe.open(path)
  local page = document and pdfe.getstatus(document) == 0 and pdfe.getpage(document, tonumber(number) or 1)
  tex.sprint(-2, page and page.Group and 1 or 0)
  if document then pdfe.close(document) end
end
