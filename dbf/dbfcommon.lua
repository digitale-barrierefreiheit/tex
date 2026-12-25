-- Lua functions that the classes dbfdoc and dbftalk share: what TeX cannot do or can do only slowly.
-- SPDX-License-Identifier: MIT

dbf = dbf or {}

-- The folder of the classes, with a slash at the end. The pictures lie next to it.
function dbf.class_folder()
  local path = kpse.find_file("dbfcommon.sty", "tex") or "dbfcommon.sty"
  return path:match("^(.*/)") or "./"
end

-- A warning in the form that LaTeX gives its own, so that editors find it in the log.
function dbf.warn(text)
  local name = dbf.class_name
  local lines = text:gsub("%.$", ""):gsub("\n", "\n(" .. name .. ")" .. (" "):rep(15))
  texio.write_nl("term and log", "")
  texio.write_nl("term and log",
    "Class " .. name .. " Warning: " .. lines .. " on input line " .. tex.inputlineno .. ".")
  texio.write_nl("term and log", "")
end

-- Facit keeps some forms at code points that mean nothing, among them the proportional figures.
-- A screen reader would find no text there. This function gives every such form the text of the
-- character that it replaces. In the simple mode for formulas, such a form stands in the place of the
-- character itself.
local function restore_text(font_data)
  local raw = font_data.shared and font_data.shared.rawdata
  if not raw or not (raw.metadata.fullname or ""):find("Facit") then return end
  local characters = font_data.characters
  for _, sequence in ipairs(raw.resources.sequences) do
    if sequence.type == "gsub_single" then
      for _, step in ipairs(sequence.steps) do
        for old, new in pairs(step.coverage) do
          local from, to = characters[old], characters[new]
          if from and old < 0xE000 and (from.tounicode or "FFFD") == "FFFD" then
            from.tounicode = ("%04X"):format(old)
          end
          if from and to and new >= 0xE000 and new <= 0xF8FF and (to.tounicode or "FFFD") == "FFFD" then
            to.tounicode = from.tounicode
          end
        end
      end
    end
  end
end

-- The 7 hangs over a full stop beside it, and "7.7" can look like "77". So figures keep their distance
-- from full stops and commas.
local function separate_figures(font_data)
  local raw = font_data.shared and font_data.shared.rawdata
  if not raw or raw.dbf_figures then return end
  local figures, signs = {}, { [0x2E] = true, [0x2C] = true }
  for code, character in pairs(font_data.characters) do
    local text = type(character.tounicode) == "string" and tonumber(character.tounicode, 16) or code
    if text >= 0x30 and text <= 0x39 then figures[code] = true end
  end
  for _, sequence in ipairs(raw.resources.sequences or {}) do
    for _, step in ipairs(sequence.type == "gpos_pair" and sequence.steps or {}) do
      for first, kerns in pairs(step.coverage) do
        local others = figures[first] and signs or signs[first] and figures
        if others then
          step.coverage[first] = {}   -- a new list, because letters of the same shape share the old one
          for second, kern in pairs(kerns) do
            if not others[second] then step.coverage[first][second] = kern end
          end
        end
      end
    end
  end
  raw.dbf_figures = true
end

-- luaotfload remembers where a font file was when it read it for the first time. In a folder that has
-- moved, or in a document elsewhere that names the file by a relative path, it would find nothing, and
-- the run would end with "cannot find file ''". So such a font gets the file that this document names.
local function find_file_again(font_data, specification)
  local path = type(specification) == "string" and specification:match("^%[(.-)%]")
  if path and (font_data.filename or "") == "" and lfs.isfile(path) then font_data.filename = path end
end

-- Prepares the typefaces: the font feature "dbfl" shows the letter l with a tail (it stays an l
-- when somebody copies or searches the text), and Inter is the fallback for Facit.
function dbf.prepare_fonts()
  fonts.handlers.otf.addfeature({ name = "dbfl", type = "substitution", data = { ["l"] = "l.alt" } })
  for _, weight in ipairs({ "Regular", "SemiBold", "Bold", "ExtraBold" }) do
    luaotfload.add_fallback("dbf" .. weight, { "[Inter-" .. weight .. ".otf]:mode=node;+cv05;+cv08;" })
  end
  luatexbase.add_to_callback("luaotfload.patch_font", function(font_data, specification)
    find_file_again(font_data, specification)
    restore_text(font_data)
    separate_figures(font_data)
  end, "dbf.patch_font")
end

local glyph_id = node.id("glyph")
local disc_id = node.id("disc")
local glue_id = node.id("glue")
local kern_id = node.id("kern")
local margin_kern_id = node.id("margin_kern")
local penalty_id = node.id("penalty")
local hlist_id = node.id("hlist")
local vlist_id = node.id("vlist")
local rule_id = node.id("rule")
local math_id = node.id("math")
local par_fill = 15

-- Code: a word that is wider than a line may break anywhere, but rather after one of these signs or
-- before a backslash. The subtype of the penalty tells such a break from a break at a space.
local word_penalty = 3
local break_after = {}
for sign in ("/.,;:=&|-_)]}"):gmatch(".") do break_after[sign:byte()] = true end
local function break_word(first, last)
  local n = first
  while n ~= last do
    local after = n.next
    if n.id == glyph_id and after.id == glyph_id then
      local penalty = node.new(penalty_id, word_penalty)
      penalty.penalty = (break_after[n.char] or after.char == 92) and 1000 or 3000
      penalty.attr = n.attr
      node.insert_after(first, n, penalty)
    end
    n = after
  end
end

-- TeX calls break_code at the end of each line of a listing, just before it breaks it into lines.
-- The spaces between two words become places for a break. The result is the indentation of a
-- continued line in scaled points: that of the line itself and two characters more.
local listing_mark
function dbf.break_code(box, character_width, line_width)
  local indent = 0
  local words = {}
  local word
  for n in node.traverse(tex.nest[tex.nest.ptr].head.next) do
    if n.id == glyph_id then
      if not word then
        word = { first = n }
        table.insert(words, word)
      end
      word.last = n
    elseif n.id == glue_id and n.width > 0 then
      word = nil
      if words[1] then
        if n.prev.id == penalty_id then n.prev.penalty = 0 end
      else
        indent = indent + n.width
      end
    end
  end
  indent = indent + 2 * character_width
  for _, found in ipairs(words) do
    if node.dimensions(found.first, found.last.next) > line_width - indent then
      break_word(found.first, found.last)
    end
  end
  listing_mark = tex.box[box]
  tex.sprint(indent)
end

-- Puts a copy of the box, a fine line, in front of every continued line.
local function mark_code(head)
  local first = true
  for line in node.traverse_id(hlist_id, head) do
    if not first then line.head = node.insert_before(line.head, line.head, node.copy(listing_mark)) end
    first = false
  end
  listing_mark = nil
end

-- The natural width of the widest and the narrowest line in a box. The widest one is wider than the
-- measure if a word does not fit.
local function line_widths(number)
  local widest, narrowest = 0, math.huge
  local box = tex.getbox(number)
  if box then
    for line in node.traverse_id(hlist_id, box.head) do
      local width = 0
      for n in node.traverse(line.head) do
        if n.id == glue_id then
          -- The glue at the end of a line only fills it.
          if n.subtype ~= 9 and n.subtype ~= 8 and n.subtype ~= par_fill then width = width + n.width end
        else
          width = width + (node.dimensions(n, n.next) or 0)
        end
      end
      widest = math.max(widest, width)
      narrowest = math.min(narrowest, width)
    end
  end
  return widest, narrowest
end
function dbf.widest_line(number) return (line_widths(number)) end
function dbf.narrowest_line(number) return (select(2, line_widths(number))) end

local function has_text(head)
  for n in node.traverse(head) do
    if n.id == glyph_id or ((n.id == hlist_id or n.id == vlist_id) and has_text(n.head)) then return true end
  end
  return false
end

-- Takes a last line without any sign out of a listing. It is there if \end{verbatim} is indented.
function dbf.trim_code(number)
  local box = tex.box[number]
  local line = box and node.tail(box.head)
  while line and line.id ~= hlist_id do line = line.prev end
  if line and line.prev and not has_text(line.head) then
    local text = line.prev
    while text.prev and text.id ~= hlist_id do text = text.prev end
    if text.id == hlist_id then
      node.flush_list(text.next)
      text.next = nil
      local attributes, head = box.attr, box.head
      box.head = nil
      tex.box[number] = node.vpack(head)
      tex.box[number].attr = attributes
    end
  end
end

-- The white on the left of a letter, in scaled points.
local function side_white(font_number, character)
  local data = fonts.hashes.identifiers[font_number]
  local raw = data and data.shared and data.shared.rawdata
  local description = raw and raw.descriptions[character]
  local box = description and description.boundingbox
  return box and box[1] * data.parameters.factor
end

-- The same for a letter with a stem in the current typeface, for TeX.
function dbf.stem_white()
  return math.floor(side_white(font.current(), 72) or 0)
end

-- Large type: the white on the left of its letters is large, too, and differs from letter to letter.
-- Every line starts so that the ink of its first letter stands exactly above the stems of the text.
-- Round and pointed letters go a little further, or they would seem to stand further in, and so does
-- the J of Facit with its tail below the line. An opening quotation mark stands outside, unless
-- something else has its place there: a number in the same line, or whatever the attribute stands for.
local quotation_marks = { [0x201E] = true, [0x201A] = true, [0x201C] = true, [0x2018] = true }
local letter_j = 0x4A
local further = {}
for letter in ("CGJOQSacdeoqsAVWYvwy"):gmatch(".") do further[letter:byte()] = .012 end
local align_attribute, inside_attribute
local function align_lines(head)
  for line in node.traverse_id(hlist_id, head) do
    local n, first, outside, inside = line.head, nil, 0, false
    while n do
      if n.id == glyph_id then
        first = first or n
        inside = inside or node.has_attribute(first, inside_attribute)
        if inside or not quotation_marks[n.char] then break end
        outside = outside + n.width
      elseif n.id == kern_id and first then
        outside = outside + n.kern
      elseif (n.id == hlist_id or n.id == vlist_id) and (n.width == 0 or has_text(n.head)) then
        inside = inside or has_text(n.head)
      elseif n.id == hlist_id or n.id == vlist_id or n.id == disc_id or n.id == math_id or n.id == rule_id then
        n = nil   -- a symbol or a formula
        break
      end
      n = n.next
    end
    local stem = n and node.get_attribute(first, align_attribute)
    if not stem then return end   -- not a paragraph in large type
    local white = side_white(n.font, n.char)
    if white then
      local size = fonts.hashes.identifiers[n.font].parameters.size
      local more = n.char == letter_j and white < 0 and .05 or further[n.char] or 0
      local shift = node.new(kern_id, 1)
      shift.kern = math.floor(stem - white - outside - more * size)
      shift.attr = first.attr
      line.head = node.insert_before(line.head, first, shift)
    end
  end
end

-- Is this glyph a lower-case letter, a digit or another letter? An alternate form of a letter or digit
-- has a number of its own; the typeface knows the text that it stands for: as "0061", as a number, or as
-- a list of numbers.
local function letter_code(n)
  local code = n.char
  if code >= 0xE000 and tex.getlccode(code) == 0 then
    local character = fonts.hashes.identifiers[n.font].characters[code]
    local text = character and character.tounicode
    if type(text) == "table" then text = text[1] end
    if type(text) == "string" then text = tonumber(text:sub(1, 4), 16) end
    code = text or code
  end
  return code, tex.getlccode(code)
end
local function is_small(n)
  local code, small = letter_code(n)
  return small == code
end
local function is_word_character(n)
  local code, small = letter_code(n)
  return small ~= 0 or code >= 0x30 and code <= 0x39
end

-- A word with a hyphen may go on in the next line if enough of it stands on both lines: at least
-- three characters before the hyphen and four after it. "iOS-App" and "E-Mail" stay in one piece, and
-- so does an e-mail address, because people copy it by hand.
local automatic_hyphen = 2
local function keep_short_parts(head)
  local count, hyphens, address = 0, {}, false
  local function word_ends()
    for _, hyphen in ipairs(hyphens) do
      if address or hyphen.before < 3 or count - hyphen.before < 4 then hyphen.node.penalty = 10000 end
    end
    count, hyphens, address = 0, {}, false
  end
  for n in node.traverse(head) do
    if n.id == glyph_id then
      if is_word_character(n) then count = count + 1 end
      if n.char == 0x40 then address = true end
    elseif n.id == disc_id then
      if n.subtype == automatic_hyphen then
        table.insert(hyphens, { node = n, before = count })
      else
        for glyph in node.traverse_id(glyph_id, n.replace) do
          if is_word_character(glyph) then count = count + 1 end
        end
      end
    elseif n.id == glue_id then
      word_ends()
    end
  end
  word_ends()
end

-- A line of a heading does not end with a short word such as "und": it belongs to what follows.
local ties_attribute
local function tie_short_words(head)
  local letters = 0   -- of the word so far; -1 if it is not a short word in lower case
  for n in node.traverse(head) do
    if n.id == glyph_id then
      letters = letters >= 0 and is_small(n) and node.has_attribute(n, ties_attribute) and letters + 1 or -1
    elseif n.id == glue_id then
      if letters > 0 and letters < 4 then
        local penalty = node.new(penalty_id)
        penalty.penalty = 10000
        penalty.attr = n.attr
        node.insert_before(head, n, penalty)
      end
      letters = 0
    elseif n.id ~= kern_id then
      letters = -1
    end
  end
end

-- A number stays on one line with the word next to it that belongs to it: "§ 4", "Abs. 2", "50 %",
-- "7,8 Mio.", "28. Juni". So do the letters of an abbreviation such as "z. B.". The author does not
-- have to think of a space without a break.
local function set(words)
  local result = {}
  for word in words:gmatch("%S+") do result[word] = true end
  return result
end
local before_number = set
  "§ §§ Abb. Abs. Anm. Art. Bd. Fig. Kap. Nr. No. p. pp. Rn. S. Tab. Ziff. vol."
local after_number = set
  "% ‰ € $ °C Mio Mrd Uhr mm cm m km m² km² mg g kg t ml l s min h kB KB MB GB TB kWh bp pt px dpi"
local months = set
  "Januar Februar März April Mai Juni Juli August September Oktober November Dezember"
local one_letter = utf8.charpattern .. "%."
local function belong_together(first, second)
  first = first:gsub("^[%(%[]+", "")
  local word = second:gsub("[%.,;:!%?%)%]]+$", "")
  return before_number[first] and second:find("^%d")
    or first:find("%d$") and after_number[word]
    or first:find("^%d%d?%.$") and months[word]
    or first:find("^" .. one_letter .. "$") and second:find("^" .. one_letter)
end
local function tie_numbers(head)
  local word, previous, gap = {}, "", nil
  local function word_ends()
    local text = table.concat(word)
    if gap and belong_together(previous, text) then
      local penalty = node.new(penalty_id)
      penalty.penalty = 10000
      penalty.attr = gap.attr
      node.insert_before(head, gap, penalty)
    end
    word, previous = {}, text
  end
  for n in node.traverse(head) do
    if n.id == glyph_id then
      table.insert(word, utf8.char((letter_code(n))))
    elseif n.id == disc_id then
      for glyph in node.traverse_id(glyph_id, n.replace) do
        table.insert(word, utf8.char((letter_code(glyph))))
      end
    elseif n.id == glue_id then
      word_ends()
      gap = n
    end
  end
  word_ends()
end

-- Keeps the end of a paragraph together: a short word does not stand alone on the last line, and the
-- last word is not hyphenated. The stylesheet does the first with `text-wrap: pretty`.
local function keep_last_words(head)
  local n = node.tail(head)
  local gap
  local width = 0
  local hyphens = {}
  while n do
    if n.id == glue_id and n.subtype ~= par_fill then
      if n.stretch_order > 0 or n.width < 0 then return true end
      if width > 0 then
        gap = n
        break
      end
    elseif n.id == glyph_id then
      width = width + n.width
    elseif n.id == disc_id then
      if n.replace then width = width + (node.dimensions(n.replace) or 0) end
      if n.subtype >= 3 then table.insert(hyphens, n) end   -- 3 to 5: set by the patterns
    elseif n.id == hlist_id or n.id == vlist_id or n.id == math_id then
      return true   -- boxes, formulas and pictures at the end stay as they are
    end
    n = n.prev
  end
  if width < tex.hsize / 2 then
    for _, hyphen in ipairs(hyphens) do hyphen.penalty = 10000 end
  end
  if gap and gap.prev and width < tex.hsize / 4 then
    local penalty = node.new(penalty_id)
    penalty.penalty = 10000
    penalty.attr = gap.attr
    node.insert_before(head, gap, penalty)
  end
  return true
end

-- At the end of a line, the space between two words becomes the glue that fills the line, and the
-- tagging code writes a real space there. Where the author ends the line, and at the end of a line of
-- code, there is no space, and programs that read the structure would run two words together. So the
-- first glue after the last word gets the mark for a space. A web address or a long word of code that
-- goes on in the next line gets no space.
local space_attribute, space_font_attribute
local right_skip = 9
local function add_spaces(head, code)
  local line = head
  while line do
    local next_line = line.next
    while next_line and next_line.id ~= hlist_id do next_line = next_line.next end
    if line.id == hlist_id and (next_line or code) then
      local n = node.tail(line.head)
      local gap
      if n and n.id == glue_id and n.subtype == right_skip and node.has_attribute(n, space_attribute) == 1 then
        n = nil   -- the space of a normal line
      end
      while n and (n.id == glue_id or n.id == penalty_id or n.id == kern_id or n.id == margin_kern_id
          or n.id == hlist_id and not n.head) do
        if n.id == glue_id and (code or n.subtype ~= right_skip) then gap = n end
        if n.id == penalty_id and n.subtype == word_penalty then gap = nil end
        n = n.prev
      end
      while n and n.id == hlist_id and n.head do n = node.tail(n.head) end
      if gap and n and n.id == glyph_id then
        gap.attr = n.attr
        node.set_attribute(gap, space_attribute, 1)
        node.set_attribute(gap, space_font_attribute, n.font)
      end
    end
    line = next_line
  end
end

-- Gives the first and the last line of a paragraph the height and the depth that the class wants. The
-- glue above the first line takes the difference, so nothing moves in the middle of a page.
local function even_out(head)
  local first, last
  for line in node.traverse_id(hlist_id, head) do
    first, last = first or line, line
  end
  if not first then return end
  last.depth = math.max(last.depth, tex.dimen.l_dbf_last_depth_dim)
  tex.nest[tex.nest.ptr].prevdepth = last.depth
  local height, glue = tex.dimen.l_dbf_first_height_dim, first.prev
  if height > 0 then
    if glue and glue.id == glue_id then glue.width = glue.width + first.height - height end
    first.height = height
  end
end

-- Starts the work on paragraphs, before and after TeX breaks them into lines.
function dbf.start_paragraphs()
  align_attribute = luatexbase.attributes.l_dbf_align_attr
  inside_attribute = luatexbase.attributes.l_dbf_inside_attr
  space_attribute = luatexbase.attributes.g__tag_interwordspace_attr
  space_font_attribute = luatexbase.attributes.g__tag_interwordfont_attr
  ties_attribute = luatexbase.attributes.l_dbf_ties_attr
  luatexbase.add_to_callback("pre_linebreak_filter", function(head)
    keep_short_parts(head)
    tie_short_words(head)
    tie_numbers(head)
    return keep_last_words(head)
  end, "dbf.prepare_lines")
  luatexbase.add_to_callback("post_linebreak_filter", function(head)
    add_spaces(head, listing_mark)
    if listing_mark then mark_code(head) else align_lines(head) end
    even_out(head)
    return true
  end, "dbf.finish_lines")
end

-- A place where a line may end, but which TeX tries only if it finds no good breaks at the spaces of
-- the paragraph, just like the places between two syllables (subtype 3).
function dbf.late_break(penalty)
  local n = node.new(disc_id, 3)
  n.penalty = penalty
  n.attr = node.current_attr()
  node.write(n)
end

-- The words for a formula that has none of its own. Letters, figures and simple signs can stay as they
-- are; for everything else there is only the LaTeX source.
function dbf.formula(source, name)
  source = source:gsub("\\label%s*{[^{}]*}", "")
  source = source:gsub("{,}", ","):gsub("\\,", " "):gsub("\\%%", "%%")
  source = source:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
  if source:find("[\\^_{&]") then
    dbf.warn('The formula "' .. source .. '" has no words.\n' ..
      "Write them in front of it, as in \\mathalt{a squared}{\\(a^2\\)}")
    source = name .. " " .. source
  end
  tex.sprint(-2, source)
end
