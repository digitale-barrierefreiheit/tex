-- The inks for the print shop: what the class dbfdoc does with print=cmyk.
-- SPDX-License-Identifier: MIT
--
-- The colours of a document are mixed from red, green and blue (sRGB). A press mixes cyan, magenta,
-- yellow and black. Which inks show the same colour depends on the paper and the press, and an ICC
-- profile describes both. This file reads the profile, calculates the inks for every colour, and
-- replaces the colours in two places: in the pages, just before they go into the PDF, and in the PDF
-- pictures, when dbfcommon-pictures.lua prepares them. Photos and gradients stay as they are and get a
-- profile of their own: PDF/X-4 allows that, and the print shop converts them for its press.

local cmyk = {}
dbf.cmyk = cmyk
local pictures = dbf.pictures

---------------------------------------------------------------------------------------------------
-- The profile
---------------------------------------------------------------------------------------------------

-- Opens a table of the profile. It turns some numbers between 0 and 1 into others: with a curve for
-- each number, a grid that holds the results for some points, and a curve for each result.
local function open_table(data, start)
  local kind = data:sub(start, start + 3)
  local inputs, outputs, points = data:byte(start + 8, start + 10)
  local format, top, first, steps_in, steps_out = ">I1", 255, start + 48, 256, 256
  if kind == "mft2" then
    format, top, first = ">I2", 65535, start + 52
    steps_in, steps_out = (">I2I2"):unpack(data, start + 48)
  elseif kind ~= "mft1" then
    return nil
  end
  local size = format:packsize()
  local function entry(index) return (format:unpack(data, first + index * size)) / top end
  local function curve(offset, steps, value)
    local place = math.min(math.max(value, 0), 1) * (steps - 1)
    local below = math.min(math.floor(place), steps - 2)
    local low, high = entry(offset + below), entry(offset + below + 1)
    return low + (high - low) * (place - below)
  end
  local grid = inputs * steps_in
  local last = grid + outputs * points ^ inputs
  return function(values)
    -- The corners of the cell of the grid around the point, each with its share in the result.
    local corners = { { 0, 1 } }
    for input = 1, inputs do
      local place = curve((input - 1) * steps_in, steps_in, values[input]) * (points - 1)
      local below = math.min(math.floor(place), points - 2)
      local share = place - below
      local more = {}
      for _, corner in ipairs(corners) do
        table.insert(more, { corner[1] * points + below, corner[2] * (1 - share) })
        table.insert(more, { corner[1] * points + below + 1, corner[2] * share })
      end
      corners = more
    end
    local result = {}
    for output = 1, outputs do
      local sum = 0
      for _, corner in ipairs(corners) do
        if corner[2] > 0 then
          sum = sum + corner[2] * entry(math.tointeger(grid + corner[1] * outputs + output - 1))
        end
      end
      result[output] = curve(math.tointeger(last + (output - 1) * steps_out), steps_out, sum)
    end
    return result
  end, kind == "mft2"
end

local function read_file(path)
  local file = assert(io.open(path, "rb"))
  local data = file:read("a")
  file:close()
  return data
end
local function set_macro(name, value)
  token.set_macro(luatexbase.registernumber("catcodetable@string"), name, value)
end

-- Reads the profile. Stores its path, its name and the printing condition in macros; the first one
-- stays empty if there is no such file, the last one if it is not a profile for four inks that this
-- file can read.
local to_inks, to_lab
function cmyk.open_profile(file, path_macro, name_macro, condition_macro)
  local path = kpse.find_file(file, "tex", true)
  if not path then return end
  set_macro(path_macro, path)
  local data = read_file(path)
  if #data < 132 or data:sub(17, 20) ~= "CMYK" or data:sub(21, 24) ~= "Lab " then return end
  local tags = {}
  for index = 0, (">I4"):unpack(data, 129) - 1 do
    local tag, offset = ("c4>I4"):unpack(data, 133 + 12 * index)
    tags[tag] = offset + 1
  end
  -- "1" stands for the relative colorimetric intent: colours stay as they are, white is the paper.
  local forth, forth_wide = open_table(data, tags.B2A1 or tags.B2A0 or 1)
  local back, back_wide = open_table(data, tags.A2B1 or tags.A2B0 or 1)
  if not (forth and back) then return end
  -- The tables count lightness and colour from 0 to 1, in two different ways.
  function to_inks(l, a, b)
    if forth_wide then return forth({ l * 652.8 / 65535, (a + 128) * 256 / 65535, (b + 128) * 256 / 65535 }) end
    return forth({ l / 100, (a + 128) / 255, (b + 128) / 255 })
  end
  function to_lab(inks)
    local l, a, b = table.unpack(back(inks))
    if back_wide then return l * 65535 / 652.8, a * 65535 / 256 - 128, b * 65535 / 256 - 128 end
    return l * 100, a * 255 - 128, b * 255 - 128
  end
  local start = tags.desc
  local name = file
  if start and data:sub(start, start + 3) == "desc" then
    name = data:sub(start + 12, start + 10 + (">I4"):unpack(data, start + 8))
  end
  set_macro(name_macro, name)
  -- The condition has a name in the registry of the ICC. "Custom" is the word for all others.
  set_macro(condition_macro, (name .. data):match("FOGRA%d+") or "Custom")
end

---------------------------------------------------------------------------------------------------
-- The inks for a colour
---------------------------------------------------------------------------------------------------

-- A colour as lightness, red-green and yellow-blue (CIELAB): the numbers say how it looks.
local function lab(red, green, blue)
  local function linear(value)
    return value <= .04045 and value / 12.92 or ((value + .055) / 1.055) ^ 2.4
  end
  local function root(value)
    return value > .008856 and value ^ (1 / 3) or 7.787 * value + 16 / 116
  end
  red, green, blue = linear(red), linear(green), linear(blue)
  local x = root((.4360747 * red + .3850649 * green + .1430804 * blue) / .9642)
  local y = root(.2225045 * red + .7168786 * green + .0606169 * blue)
  local z = root((.0139322 * red + .0971045 * green + .7141733 * blue) / .8249)
  return 116 * y - 16, 500 * (x - y), 200 * (y - z)
end

-- How different two colours look (the colour difference CIE94). Up to 2, hardly anybody sees it.
local function distance(l1, a1, b1, l2, a2, b2)
  local c1, c2 = math.sqrt(a1 ^ 2 + b1 ^ 2), math.sqrt(a2 ^ 2 + b2 ^ 2)
  local hue = math.max(0, (a1 - a2) ^ 2 + (b1 - b2) ^ 2 - (c1 - c2) ^ 2)
  return math.sqrt((l1 - l2) ^ 2 + ((c1 - c2) / (1 + .045 * c1)) ^ 2 + hue / (1 + .015 * c1) ^ 2)
end

-- Greys, and the anthracite of the text, need black ink only. Four inks never meet exactly, and
-- letters and fine lines would get coloured edges. Almost black becomes black: only a full layer of
-- ink has sharp edges, a lighter one consists of dots. A press cannot print less than 2 %.
local function black_only(l, a, b)
  local best, smallest = 0, math.huge
  for black = 0, 100 do
    local difference = distance(l, a, b, to_lab({ 0, 0, 0, black / 100 }))
    if difference < smallest then best, smallest = black, difference end
  end
  return { 0, 0, 0, best >= 95 and 100 or best < 2 and 0 or best }
end

-- The table of the profile gives a first result. Its own opposite shows how that looks on paper, and
-- where it differs, the next round aims a little further in the other direction.
local function all_inks(l, a, b)
  local best, smallest
  local aim_l, aim_a, aim_b = l, a, b
  for _ = 1, 12 do
    local inks = to_inks(aim_l, aim_a, aim_b)
    for index, ink in ipairs(inks) do   -- whole percentages
      ink = math.floor(ink * 100 + .5)
      inks[index] = ink < 2 and 0 or ink
    end
    local printed_l, printed_a, printed_b = to_lab({ inks[1] / 100, inks[2] / 100, inks[3] / 100, inks[4] / 100 })
    local difference = distance(l, a, b, printed_l, printed_a, printed_b)
    if not smallest or difference < smallest then best, smallest = inks, difference end
    aim_l = math.min(math.max(aim_l + .7 * (l - printed_l), 0), 100)
    aim_a = aim_a + .7 * (a - printed_a)
    aim_b = aim_b + .7 * (b - printed_b)
  end
  return best
end

-- The names of colours are those of the web, without the number sign: 1D71B8.
local function name_of_values(red, green, blue)
  return ("%02X%02X%02X"):format(
    math.floor(red * 255 + .5), math.floor(green * 255 + .5), math.floor(blue * 255 + .5))
end
local function values_of_name(name)
  local red, green, blue = name:match("^(%x%x)(%x%x)(%x%x)$")
  return tonumber(red, 16) / 255, tonumber(green, 16) / 255, tonumber(blue, 16) / 255
end
local function is_gray(a, b) return a ^ 2 + b ^ 2 < 9 end

-- Three lists: the values that the document sets, those of the logo, and all others.
local own_inks, logo_inks, inks_of = {}, {}, {}
local used = {}
local function inks_for(red, green, blue, in_logo)
  local name = name_of_values(red, green, blue)
  local inks = own_inks[name] or in_logo and logo_inks[name] or inks_of[name]
  if not inks then
    local l, a, b = lab(red, green, blue)
    inks = is_gray(a, b) and black_only(l, a, b) or all_inks(l, a, b)
    inks_of[name] = inks
  end
  used[inks] = name
  return inks
end

function cmyk.set_color(red, green, blue, ...) own_inks[name_of_values(red, green, blue)] = { ... } end

-- The print values of the design system. It mixes the anthracite from four inks; that is for the logo
-- only, because text needs black ink only.
function cmyk.set_brand_color(name, cyan, magenta, yellow, black)
  local inks = { cyan, magenta, yellow, black }
  local _, a, b = lab(values_of_name(name))
  logo_inks[name] = inks
  if not is_gray(a, b) or cyan + magenta + yellow == 0 then inks_of[name] = inks end
end

-- The names of the colours in the design system. If a colour has several, the usual one counts.
local usual = { "text", "text-muted", "heading", "link", "ornament", "accent", "border", "border-control" }
local function design_names()
  local names, codes = {}, {}
  local tokens = read_file(kpse.find_file("dbfcommon-tokens.tex", "tex"))
  for name, code in tokens:gmatch("\\definecolor{dbf%-(.-)}{HTML}{(%x+)}") do
    names[code], codes[name] = name, code
  end
  for _, name in ipairs(usual) do
    if codes[name] then names[codes[name]] = name end
  end
  return names
end

-- Lists the colours of the document in the log file, with the difference between screen and paper.
function cmyk.log_colors()
  local names, lines = design_names(), {}
  for inks, code in pairs(used) do
    local cyan, magenta, yellow, black = table.unpack(inks)
    local note = "black ink only"
    if cyan + magenta + yellow > 0 or black == 0 then
      local l, a, b = lab(values_of_name(code))
      note = ("difference %.1f"):format(
        distance(l, a, b, to_lab({ cyan / 100, magenta / 100, yellow / 100, black / 100 })))
    end
    local name = names[code] and "dbf-" .. names[code] or "#" .. code
    if inks == logo_inks[code] and inks ~= inks_of[code] then name = "the logo" end
    table.insert(lines, { name, ("C%-3g M%-3g Y%-3g K%-3g  %-14s  %s"):format(cyan, magenta, yellow, black, note, name) })
  end
  table.sort(lines, function(one, other) return one[1] < other[1] end)
  texio.write_nl("log", "Class dbfdoc Info: The inks for the colours of this document, in percent:")
  for _, line in ipairs(lines) do texio.write_nl("log", line[2]) end
  texio.write_nl("log", "")
end

---------------------------------------------------------------------------------------------------
-- The colours in the code of a page or a picture
---------------------------------------------------------------------------------------------------

-- PDF writes the numbers of a colour in front of a command, "1 0 0 rg" for red areas. RG stands for
-- lines, g and G for grey. With cs and CS, programs choose one of the colour spaces of the picture, and
-- then sc, scn, SC or SCN sets a colour, or a colour and the pattern to draw with it. q and Q save the
-- state and bring it back.
--
-- A drawing can also be a soft mask: its brightness says how much of something else shows through.
-- Inks would change that brightness, so its colours become greys.
local spaces, state, saved, in_logo, in_mask
local function brightness(red, green, blue) return ("%.4f"):format(.3 * red + .59 * green + .11 * blue) end
local function target(command) return command == command:lower() and "area" or "line" end
-- The number of values if it is a space for red, green and blue or for grey.
local function values_of(space)
  local kind = type(space) == "string" and space or space and pdfe.type(space) == "pdfe.array" and space[1]
  if kind == "DeviceRGB" or kind == "CalRGB" then return 3 end
  if kind == "DeviceGray" or kind == "CalGray" then return 1 end
  if kind == "ICCBased" then
    local count = space[2] and space[2].N
    return count and count < 4 and count or nil
  end
end
-- The space under a pattern that takes any colour. From now on it is always the one for inks. On the
-- pages of a document only TikZ has such a space, for hatchings, under a name of its own.
local function space_of_pattern(space)
  if type(space) == "string" then return space == "pgfprgb" and "DeviceRGB" end
  return pdfe.type(space) == "pdfe.array" and space[1] == "Pattern" and space[2]
end
local function choose_space(name, command)
  local space = spaces and spaces[name:sub(2)] or name:sub(2)
  local below = space_of_pattern(space)
  local values = values_of(below or space)
  state[target(command)] = values or 0
  return (values and not below and (in_mask and "/DeviceGray" or "/DeviceCMYK") or name) .. " " .. command
end
-- If the code sets a colour without a space, the space comes from the drawing around it, or it is grey.
local values_for = { g = 1, G = 1, rg = 3, RG = 3 }
local function set_color(values, pattern, command)
  local place = target(command)
  state[place] = values_for[command] or state[place] or (#values == 1 or #values == 3) and #values
  if #values ~= state[place] then return end   -- the code stays as it is
  for index, value in ipairs(values) do values[index] = math.min(math.max(tonumber(value), 0), 1) end
  local red, green, blue = values[1], values[2] or values[1], values[3] or values[1]
  local code
  if in_mask then
    code, command = brightness(red, green, blue), pattern and command or place == "area" and "g" or "G"
  else
    local inks = inks_for(red, green, blue, in_logo)
    code = ("%g %g %g %g"):format(inks[1] / 100, inks[2] / 100, inks[3] / 100, inks[4] / 100)
    command = pattern and command or place == "area" and "k" or "K"
  end
  return code .. " " .. (pattern and pattern .. " " or "") .. command
end
local function save_state(command)
  if command == "q" then
    table.insert(saved, { area = state.area, line = state.line })
  else
    state = table.remove(saved) or {}
  end
  return command
end

local color_code
do
  local C, Cc, Cs, Ct, P, S = lpeg.C, lpeg.Cc, lpeg.Cs, lpeg.Ct, lpeg.P, lpeg.S
  local gap, name, number = pictures.code.gap, pictures.code.name, pictures.code.number
  local rest, stop = pictures.code.rest, pictures.code.stop
  local command = P("rg") + "RG" + "g" + "G" + "scn" + "sc" + "SCN" + "SC"
  color_code = Cs((
    Ct(C(number) * (gap * C(number)) ^ 0) * (gap ^ -1 * C(name) * gap + gap * Cc(nil)) * C(command) * stop / set_color
    + C(name) * gap * C(P("cs") + "CS") * stop / choose_space
    + C(S("qQ")) * stop / save_state
    + rest) ^ 0)
end
function cmyk.change_colors(code, color_spaces, is_logo, is_mask)
  spaces, state, saved, in_logo, in_mask = color_spaces, {}, {}, is_logo, is_mask
  return color_code:match(code)
end

---------------------------------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------------------------------

local list_types = { [node.id("hlist")] = true, [node.id("vlist")] = true }
local whatsit_id, glue_id, disc_id = node.id("whatsit"), node.id("glue"), node.id("disc")
local literal, color_stack = node.subtype("pdf_literal"), node.subtype("pdf_colorstack")
local changed, changed_in_mask = {}, {}
local function change_page_colors(code)
  local known = cmyk.in_mask and changed_in_mask or changed   -- the class says when TikZ draws a mask
  known[code] = known[code] or cmyk.change_colors(code, nil, false, cmyk.in_mask)
  return known[code]
end
-- For the code of TikZ. The class sends it here before it becomes a part of the page.
function cmyk.write_code(code) tex.sprint(-2, change_page_colors(code)) end

local function change_nodes(head)
  for n in node.traverse(head) do
    if n.id == whatsit_id and (n.subtype == literal or n.subtype == color_stack) then
      local code = n.data   -- LuaTeX only gives the word "data" if the code comes from TeX
      if code and code:find("[gGcC]") then n.data = change_page_colors(code) end
    elseif list_types[n.id] then
      change_nodes(n.head)
    elseif n.id == glue_id and n.leader then
      change_nodes(n.leader)
    elseif n.id == disc_id then
      change_nodes(n.replace)
    end
  end
end

---------------------------------------------------------------------------------------------------
-- PDF pictures
---------------------------------------------------------------------------------------------------

-- The file dbfcommon-pictures.lua writes every picture anew and asks here what has to change in its
-- dictionaries. `masked` stands for the parts of a soft mask.
function cmyk.pattern_space(space, masked)
  if values_of(space_of_pattern(space)) then return masked and "[/Pattern /DeviceGray]" or "[/Pattern /DeviceCMYK]" end
end
function cmyk.entry_code(source, role, key, masked)
  if role == "group" and key == "CS" and values_of(source.CS) == 3 then
    -- Transparent colours mix as inks, or black would become four inks.
    return masked and "/DeviceGray" or "/DeviceCMYK"
  elseif masked and key == "BC" and #source.BC == 3 then   -- the colour around the mask
    return "[" .. brightness(source.BC[1], source.BC[2], source.BC[3]) .. "]"
  end
end

---------------------------------------------------------------------------------------------------
-- The start
---------------------------------------------------------------------------------------------------

function cmyk.start(srgb_macro)
  local path = assert(kpse.find_file("sRGB.icc", "tex"), "sRGB.icc from the package colorprofiles is missing")
  cmyk.srgb = read_file(path)
  set_macro(srgb_macro, path)
  -- The package luacolor writes the colours into the pages in the same callback, and before that into
  -- the boxes that TikZ keeps for later.
  luatexbase.add_to_callback("pre_shipout_filter", function(head)
    change_nodes(head)
    return true
  end, "dbf.change_colors")
  local process = oberdiek.luacolor.process
  function oberdiek.luacolor.process(box)
    process(box)
    change_nodes(tex.box[box])
  end
end
