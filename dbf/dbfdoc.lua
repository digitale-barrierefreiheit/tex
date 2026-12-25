-- Lua functions of the class dbfdoc. Those that it shares with dbftalk are in dbfcommon.lua.
-- SPDX-License-Identifier: MIT

-- Looks for the typeface Facit in a list of folders. Adobe Fonts hands it out as
-- "Facit Regular.otf"; some programs write an underscore or a hyphen instead of the space.
-- Stores the folder and the start of the file names in two macros; they stay empty if the
-- typeface is missing.
function dbf.find_facit(folders, folder_macro, name_macro)
  for _, folder in ipairs(folders) do
    if folder ~= "" then
      if folder:sub(-1) ~= "/" then folder = folder .. "/" end
      for _, gap in ipairs({ " ", "_", "-" }) do
        if lfs.isfile(folder .. "Facit" .. gap .. "Regular.otf") then
          local plain = luatexbase.registernumber("catcodetable@string")
          token.set_macro(plain, folder_macro, folder)
          token.set_macro(plain, name_macro, "Facit" .. gap)
          return
        end
      end
    end
  end
end

local glue_id = node.id("glue")
local kern_id = node.id("kern")
local penalty_id = node.id("penalty")
local hlist_id = node.id("hlist")
local vlist_id = node.id("vlist")
local rule_id = node.id("rule")
local math_id = node.id("math")
local alignment_row = 4

-- Finds the places where a page may end in a long table. The class has marked them with penalties: 1
-- after the first row of a group, 2 before the last one, 3 if both is true. A row of a single line does
-- not stand alone there. The result is the height up to the first place, in scaled points.
local function find_rows(head)
  for n in node.traverse(head) do
    if n.id == hlist_id and n.subtype == alignment_row then return head end
    local found = (n.id == hlist_id or n.id == vlist_id) and find_rows(n.head)
    if found then return found end
  end
end
function dbf.divide_table(number, line_height)
  local head = find_rows(tex.box[number])
  local row, place
  local function is_low(box) return box and box.height + box.depth < 2 * line_height end
  for n in node.traverse(head) do
    if n.id == hlist_id and n.subtype == alignment_row then
      if place and place.penalty >= 2 and is_low(n) then place.penalty = 10000 end
      row, place = n, nil
    elseif n.id == penalty_id and n.penalty < 10000 then
      place = n
      if n.penalty % 2 == 1 and is_low(row) then n.penalty = 10000 end
    end
  end
  local height = 0
  for n in node.traverse(head) do
    if n.id == penalty_id and n.penalty < 10000 then break end
    if n.id == glue_id then height = height + n.width end
    if n.id == kern_id then height = height + n.kern end
    if n.id == hlist_id or n.id == vlist_id or n.id == rule_id then height = height + n.height + n.depth end
  end
  tex.sprint(height)
end

-- Ends a line of text after one of its words, with three dots, so that it is not wider than allowed. It
-- never ends inside a formula. A line without a space stays as it is.
function dbf.end_with_dots(line, dots, width)
  local box = tex.box[line]
  local room = width - tex.box[dots].width
  local place
  local in_formula = false
  for n in node.traverse(box.head) do
    if n.id == math_id then in_formula = n.subtype == 0 end
    if n.id == glue_id and n.prev and not in_formula and node.dimensions(box.head, n) <= room then place = n end
  end
  if place then
    local last, head = place.prev, box.head
    node.flush_list(place)
    last.next = node.copy_list(tex.box[dots].head)
    last.next.prev = last
    box.head = nil
    tex.box[line] = node.hpack(head)
  end
end

-- The height of the current page up to the last place where it may end, in scaled points.
function dbf.last_place()
  local height, depth, place = 0, 0, 0
  local after_box = false
  for n in node.traverse(tex.lists.page_head) do
    if n.id == penalty_id and n.penalty < 10000 or n.id == glue_id and after_box then place = height + depth end
    after_box = n.id ~= penalty_id and n.id ~= glue_id and n.id ~= kern_id
    if n.id == glue_id or n.id == kern_id then
      height = height + depth + (n.id == glue_id and n.width or n.kern)
      depth = 0
    elseif n.id == hlist_id or n.id == vlist_id or n.id == rule_id then
      height = height + depth + n.height
      depth = n.depth
    end
  end
  return place
end
