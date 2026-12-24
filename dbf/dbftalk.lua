-- Lua functions of the class dbftalk. Those that it shares with dbfdoc are in dbfcommon.lua.
-- SPDX-License-Identifier: MIT

local glyph_id = node.id("glyph")
local disc_id = node.id("disc")
local math_id = node.id("math")
local glue_id = node.id("glue")
local kern_id = node.id("kern")
local hlist_id = node.id("hlist")
local vlist_id = node.id("vlist")
local rule_id = node.id("rule")

-- Does a line consist of words? A line with nothing but a table or a picture does not.
local function has_words(head)
  for n in node.traverse(head) do
    if n.id == glyph_id or n.id == disc_id or n.id == math_id then return true end
  end
  return false
end

-- How far a box has to move down, in scaled points, so that its first line of words stands on the given
-- baseline. If it begins with something else, such as a table, a chart or a formula, that begins exactly
-- at the upper edge, without the space that LaTeX puts above it.
function dbf.first_shift(number, baseline)
  local box = tex.box[number]
  local place = 0
  for n in node.traverse(box and box.head) do
    if n.id == hlist_id or n.id == vlist_id then
      if n.id == hlist_id and has_words(n.head) then return baseline - place - n.height end
      if n.height + n.depth > 0 then return -place end
    elseif n.id == rule_id then
      return -place
    elseif n.id == glue_id then
      place = place + n.width
    elseif n.id == kern_id then
      place = place + n.kern
    end
  end
  return 0
end

-- Does the text that has just been typeset end with a sign after which no colon belongs?
local final_signs = {}
for _, sign in utf8.codes(":?!.…") do final_signs[sign] = true end
function dbf.has_final_sign()
  local n = tex.nest.top.tail
  while n and n.id ~= glyph_id do n = n.prev end
  return n ~= nil and final_signs[n.char] == true
end
