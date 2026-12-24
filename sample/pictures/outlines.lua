-- outlines.lua – turns the letters of a box into shapes
-- SPDX-License-Identifier: MIT
--
-- For drawings whose words nobody has to read, such as the text on a page in the picture. A program
-- that reads a PDF aloud or copies its text finds no words in them, only the alternative text.

local glyph_id, disc_id = node.id("glyph"), node.id("disc")
local hlist_id, vlist_id = node.id("hlist"), node.id("vlist")
local sp_per_bp = 65781.76

-- The shape of a letter as PDF code, measured from its place in the line.
local function path(n)
  local font_data = fonts.hashes.identifiers[n.font]
  local shape = fonts.hashes.shapes[n.font].glyphs[font_data.characters[n.char].index]
  local factor = font_data.parameters.factor / sp_per_bp
  local dx, dy = n.xoffset / sp_per_bp, n.yoffset / sp_per_bp
  local code = {}
  for _, segment in ipairs(shape and shape.segments or {}) do
    local count = #segment
    for i = 1, count - 1, 2 do
      table.insert(code, ("%.4f %.4f"):format(segment[i] * factor + dx, segment[i + 1] * factor + dy))
    end
    assert(segment[count] ~= "q", "outlines.lua can only draw letters of OpenType fonts with cubic curves")
    table.insert(code, segment[count])
  end
  return #code > 0 and table.concat(code, " ") .. " f"
end

local function outline(head)
  local n = head
  while n do
    local next_node = n.next
    if n.id == hlist_id or n.id == vlist_id then
      n.head = outline(n.head)
    elseif n.id == disc_id then
      n.replace = outline(n.replace)
    elseif n.id == glyph_id then
      local code = path(n)
      if code then
        local literal = node.new("whatsit", "pdf_literal")
        literal.mode = 0
        literal.data = code
        literal.attr = n.attr
        head = node.insert_before(head, n, literal)
      end
      local gap = node.new("kern", 1)
      gap.kern = n.width
      head = node.insert_before(head, n, gap)
      head = node.remove(head, n)
      node.free(n)
    end
    n = next_node
  end
  return head
end

return function(number)
  local box = tex.box[number]
  box.head = outline(box.head)
end
