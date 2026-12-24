#!/usr/bin/env texlua
--[[
Builds the generated files of the classes from the design system:

  dbf/dbfcommon-tokens.tex   colours and sizes, from packages/tokens/json/tokens.json, and the inks
                             for the brand colours, from docs/marke/farben.md
  dbf/dbftalk-tokens.tex     measures and colours of the slides, from scripts/slides
  dbf/assets/logo/*.pdf      the logo in three layouts, for white pages and for navy areas
  dbf/assets/motifs/*.pdf    the motifs of the logo, without a colour of their own
  dbf/assets/icons/*.pdf     the symbols, without a colour of their own

Usage, in the root of this repository:

  texlua scripts/build-assets.lua [path to the design system, default ../design-system]

Files without a colour of their own take the colour of the text around them, as `currentColor` does
in the SVG files. The script writes the same bytes for the same input, so that a run without a
change in the design system leaves no difference behind.

It needs TeX Live (texlua with zlib, and the library lualibs) and Node, because the design system
keeps the measures of the slides as JavaScript; scripts/slides.mjs reads them.
--]]

kpse.set_program_name("luatex")
require("lualibs")
local zlib = require("zlib")

local source = arg[1] or "../design-system"
local target = "dbf"

local function fail(...)
  io.stderr:write("build-assets: ", string.format(...), "\n")
  os.exit(1)
end

local function read(path)
  local file = io.open(path, "rb") or fail("cannot read %s", path)
  local text = file:read("*a")
  file:close()
  return text
end

local function write(path, text)
  local file = io.open(path, "wb") or fail("cannot write %s", path)
  file:write(text)
  file:close()
end

local function make_folder(path)
  local current = ""
  for part in path:gmatch("[^/]+") do
    current = current .. part .. "/"
    if not lfs.isdir(current) then
      assert(lfs.mkdir(current))
    end
  end
end

-- Numbers with at most four decimals and no trailing zeros.
local function number(value)
  local text = string.format("%.4f", value):gsub("0+$", ""):gsub("%.$", "")
  return text == "-0" and "0" or text
end

-------------------------------------------------------------------------------------------------
-- Paths: SVG path data becomes a list of segments { "m"|"l"|"c"|"h", x1, y1, … } in absolute
-- coordinates, which PDF can draw as they are.
-------------------------------------------------------------------------------------------------

local parameter_count = { m = 2, l = 2, h = 1, v = 1, c = 6, s = 4, q = 4, t = 2, a = 7, z = 0 }

local function tokenize(data)
  local commands, position = {}, 1
  local current, values
  local function flush()
    if not current then return end
    local count = parameter_count[current:lower()]
    if count == 0 then
      commands[#commands + 1] = { current }
      return
    end
    if #values == 0 or #values % count ~= 0 then
      fail("path command %s has %d numbers", current, #values)
    end
    for first = 1, #values, count do
      local name = current
      -- Further pairs after a moveto are linetos.
      if first > 1 and name == "M" then name = "L" elseif first > 1 and name == "m" then name = "l" end
      commands[#commands + 1] = { name, table.unpack(values, first, first + count - 1) }
    end
  end
  while true do
    position = data:find("[^%s,]", position)
    if not position then break end
    local char = data:sub(position, position)
    if char:match("%a") then
      flush()
      if not parameter_count[char:lower()] then fail("unknown path command %s", char) end
      current, values = char, {}
      position = position + 1
    elseif current:lower() == "a" and (#values % 7 == 3 or #values % 7 == 4) then
      -- The two flags of an arc may stand without a space between them.
      values[#values + 1] = tonumber(char)
      position = position + 1
    else
      local first, last = data:find("^[+-]?%d*%.?%d*", position)
      if data:find("^[eE][+-]?%d", last + 1) then
        last = select(2, data:find("^[eE][+-]?%d+", last + 1))
      end
      local value = tonumber(data:sub(first, last))
      if not value then fail('cannot read a number at "%s"', data:sub(position, position + 20)) end
      values[#values + 1] = value
      position = last + 1
    end
  end
  flush()
  return commands
end

-- An elliptical arc as cubic Bézier curves (SVG 1.1, appendix F.6).
local function arc(segments, x1, y1, rx, ry, rotation, large, sweep, x2, y2)
  if rx == 0 or ry == 0 then
    segments[#segments + 1] = { "l", x2, y2 }
    return
  end
  rx, ry = math.abs(rx), math.abs(ry)
  local phi = math.rad(rotation)
  local cos, sin = math.cos(phi), math.sin(phi)
  local dx, dy = (x1 - x2) / 2, (y1 - y2) / 2
  local px, py = cos * dx + sin * dy, -sin * dx + cos * dy
  local scale = (px * px) / (rx * rx) + (py * py) / (ry * ry)
  if scale > 1 then
    rx, ry = rx * math.sqrt(scale), ry * math.sqrt(scale)
  end
  local below = rx * rx * py * py + ry * ry * px * px
  local root = math.sqrt(math.max(0, (rx * rx * ry * ry - below) / below))
  if large == sweep then root = -root end
  local cxp, cyp = root * rx * py / ry, -root * ry * px / rx
  local cx, cy = cos * cxp - sin * cyp + (x1 + x2) / 2, sin * cxp + cos * cyp + (y1 + y2) / 2
  local start = math.atan2((py - cyp) / ry, (px - cxp) / rx)
  local stop = math.atan2((-py - cyp) / ry, (-px - cxp) / rx)
  local angle = stop - start
  if sweep == 0 and angle > 0 then angle = angle - 2 * math.pi end
  if sweep == 1 and angle < 0 then angle = angle + 2 * math.pi end
  local count = math.ceil(math.abs(angle) / (math.pi / 2) - 1e-9)
  local step = angle / count
  local handle = 4 / 3 * math.tan(step / 4)
  local function point(x, y)
    return cx + cos * rx * x - sin * ry * y, cy + sin * rx * x + cos * ry * y
  end
  for index = 0, count - 1 do
    local a, b = start + index * step, start + (index + 1) * step
    local ax, ay = point(math.cos(a) - handle * math.sin(a), math.sin(a) + handle * math.cos(a))
    local bx, by = point(math.cos(b) + handle * math.sin(b), math.sin(b) - handle * math.cos(b))
    local ex, ey = point(math.cos(b), math.sin(b))
    segments[#segments + 1] = { "c", ax, ay, bx, by, ex, ey }
  end
end

local function parse_path(data)
  local segments = {}
  local x, y, start_x, start_y = 0, 0, 0, 0
  local control_x, control_y
  for _, command in ipairs(tokenize(data)) do
    local name = command[1]
    local relative = name == name:lower()
    local kind = name:lower()
    local ox, oy = relative and x or 0, relative and y or 0
    local next_x, next_y
    if kind == "m" or kind == "l" then
      x, y = ox + command[2], oy + command[3]
      if kind == "m" then start_x, start_y = x, y end
      segments[#segments + 1] = { kind, x, y }
    elseif kind == "h" then
      x = ox + command[2]
      segments[#segments + 1] = { "l", x, y }
    elseif kind == "v" then
      y = oy + command[2]
      segments[#segments + 1] = { "l", x, y }
    elseif kind == "c" or kind == "s" then
      local first = 2
      local x1, y1
      if kind == "c" then
        x1, y1, first = ox + command[2], oy + command[3], 4
      else
        x1, y1 = control_x and 2 * x - control_x or x, control_y and 2 * y - control_y or y
      end
      local x2, y2 = ox + command[first], oy + command[first + 1]
      x, y = ox + command[first + 2], oy + command[first + 3]
      segments[#segments + 1] = { "c", x1, y1, x2, y2, x, y }
      next_x, next_y = x2, y2
    elseif kind == "a" then
      local x2, y2 = ox + command[7], oy + command[8]
      arc(segments, x, y, command[2], command[3], command[4], command[5], command[6], x2, y2)
      x, y = x2, y2
    elseif kind == "z" then
      segments[#segments + 1] = { "h" }
      x, y = start_x, start_y
    else
      fail("path command %s is not supported", name)
    end
    control_x, control_y = next_x, next_y
  end
  return segments
end

local function circle_path(cx, cy, r)
  local segments = { { "m", cx + r, cy } }
  arc(segments, cx + r, cy, r, r, 0, 0, 1, cx - r, cy)
  arc(segments, cx - r, cy, r, r, 0, 0, 1, cx + r, cy)
  segments[#segments + 1] = { "h" }
  return segments
end

local function rectangle_path(x, y, width, height)
  return {
    { "m", x, y }, { "l", x + width, y }, { "l", x + width, y + height }, { "l", x, y + height }, { "h" },
  }
end

local function draw(segments)
  local lines = {}
  for _, segment in ipairs(segments) do
    local parts = {}
    for index = 2, #segment do
      parts[#parts + 1] = number(segment[index])
    end
    parts[#parts + 1] = segment[1]
    lines[#lines + 1] = table.concat(parts, " ")
  end
  return table.concat(lines, "\n")
end

-- The outline of a convex shape with a round-cornered margin around it: what a mask cuts out when
-- its shape also has a stroke. A clipping path does the same without transparency.
local function widen(segments, margin)
  local points = {}
  local x, y
  local function add(px, py)
    local last = points[#points]
    if not last or math.abs(last[1] - px) + math.abs(last[2] - py) > 1e-6 then
      points[#points + 1] = { px, py }
    end
    x, y = px, py
  end
  for _, s in ipairs(segments) do
    if s[1] == "m" or s[1] == "l" then
      add(s[2], s[3])
    elseif s[1] == "c" then
      local x0, y0 = x, y
      for step = 1, 24 do
        local t = step / 24
        local u = 1 - t
        add(
          u ^ 3 * x0 + 3 * u * u * t * s[2] + 3 * u * t * t * s[4] + t ^ 3 * s[6],
          u ^ 3 * y0 + 3 * u * u * t * s[3] + 3 * u * t * t * s[5] + t ^ 3 * s[7]
        )
      end
    end
  end
  local first, last = points[1], points[#points]
  if math.abs(first[1] - last[1]) + math.abs(first[2] - last[2]) < 1e-3 then
    points[#points] = nil
  end
  local area = 0
  for index, p in ipairs(points) do
    local q = points[index % #points + 1]
    area = area + p[1] * q[2] - q[1] * p[2]
  end
  local side = area > 0 and 1 or -1
  local outline = {}
  local function normal(p, q)
    local dx, dy = q[1] - p[1], q[2] - p[2]
    local length = math.sqrt(dx * dx + dy * dy)
    return math.atan2(-side * dx / length, side * dy / length)
  end
  for index, p in ipairs(points) do
    local before = points[(index - 2) % #points + 1]
    local after = points[index % #points + 1]
    local a, b = normal(before, p), normal(p, after)
    local turn = (b - a) * side % (2 * math.pi)
    if turn > math.pi then turn = 0 end
    local count = math.max(1, math.ceil(turn / math.rad(7.5)))
    for step = 0, count do
      local angle = a + side * turn * step / count
      outline[#outline + 1] = { "l", p[1] + margin * math.cos(angle), p[2] + margin * math.sin(angle) }
    end
  end
  outline[1][1] = "m"
  outline[#outline + 1] = { "h" }
  return outline
end

-------------------------------------------------------------------------------------------------
-- SVG: only what the files of the design system use – groups, paths, circles, rectangles, classes,
-- fills, strokes, masks, and the transforms translate() and scale().
-------------------------------------------------------------------------------------------------

local function attributes(text)
  local result = {}
  for name, value in text:gmatch('([%w:-]+)%s*=%s*"([^"]*)"') do
    result[name] = value
  end
  return result
end

local function color(value)
  local hex = value:match("^#(%x+)$")
  if hex and #hex == 3 then hex = hex:gsub("%x", "%0%0") end
  if not hex or #hex ~= 6 then fail("cannot read the colour %s", value) end
  local parts = {}
  for part in hex:gmatch("%x%x") do
    parts[#parts + 1] = number(tonumber(part, 16) / 255)
  end
  return table.concat(parts, " ")
end

local line_caps = { butt = 0, round = 1, square = 2 }
local line_joins = { miter = 0, round = 1, bevel = 2 }

local function shape(name, a)
  if name == "path" then return parse_path(a.d) end
  if name == "circle" then return circle_path(tonumber(a.cx), tonumber(a.cy), tonumber(a.r)) end
  return rectangle_path(tonumber(a.x or 0), tonumber(a.y or 0), tonumber(a.width), tonumber(a.height))
end

-- `keep` chooses the shapes to draw by their number in the file; without it, all are drawn.
-- `drop_color` leaves all colours out, so that the drawing takes the colour of the text.
local function svg_to_content(svg, options)
  options = options or {}
  svg = svg:gsub("<!%-%-.-%-%->", ""):gsub("<%?.-%?>", ""):gsub("<title>.-</title>", "")
  local classes = {}
  svg = svg:gsub("<style>(.-)</style>", function(css)
    for name, body in css:gmatch("%.([%w-]+)%s*(%b{})") do
      classes[name] = {}
      for property, value in body:gmatch("([%w-]+)%s*:%s*([^;}]+)") do
        classes[name][property] = value:gsub("%s+$", "")
      end
    end
    return ""
  end)
  local masks = {}
  svg = svg:gsub("<mask(.-)>(.-)</mask>", function(head, body)
    masks[attributes(head).id] = body
    return ""
  end)

  local root = attributes(svg:match("<svg(.-)>"))
  local left, top, width, height = root.viewBox:match("([%d.-]+) ([%d.-]+) ([%d.-]+) ([%d.-]+)")
  left, top, width, height = tonumber(left), tonumber(top), tonumber(width), tonumber(height)

  local out = { string.format("1 0 0 -1 %s %s cm", number(-left), number(top + height)) }
  local style = {
    fill = "#000000", stroke = "none", ["stroke-width"] = "1",
    ["stroke-linecap"] = "butt", ["stroke-linejoin"] = "miter",
  }
  local stack = {}
  local shapes = 0

  local function apply(a)
    local new = setmetatable({}, { __index = style })
    for property in pairs({ fill = 1, stroke = 1, ["stroke-width"] = 1, ["stroke-linecap"] = 1, ["stroke-linejoin"] = 1 }) do
      if a[property] then new[property] = a[property] end
    end
    for property, value in pairs(classes[a.class] or {}) do new[property] = value end
    return new
  end

  local function clip(mask)
    local parts = {}
    for name, text in mask:gmatch("<(%a+)(.-)/>") do
      local a = attributes(text)
      local segments = shape(name, a)
      if a["stroke-width"] and a.stroke then
        segments = widen(segments, tonumber(a["stroke-width"]) / 2)
      end
      parts[#parts + 1] = draw(segments)
    end
    return table.concat(parts, "\n") .. "\nW* n"
  end

  for closing, name, text, empty in svg:gmatch("<(/?)(%a+)(.-)(/?)>") do
    local a = attributes(text)
    if name == "svg" and closing == "" then
      style = apply(a)
    elseif name == "g" and closing == "/" then
      out[#out + 1] = "Q"
      style = table.remove(stack)
    elseif name == "g" and empty == "" then
      stack[#stack + 1] = style
      style = apply(a)
      out[#out + 1] = "q"
      local transform = a.transform
      if transform then
        for kind, values in transform:gmatch("(%a+)%(([^)]*)%)") do
          local first, second = values:match("([%d.-]+)[%s,]*([%d.-]*)")
          first, second = tonumber(first), tonumber(second)
          if kind == "translate" then
            out[#out + 1] = string.format("1 0 0 1 %s %s cm", number(first), number(second or 0))
          elseif kind == "scale" then
            out[#out + 1] = string.format("%s 0 0 %s 0 0 cm", number(first), number(second or first))
          else
            fail("transform %s is not supported", kind)
          end
        end
      end
    elseif name == "path" or name == "circle" or name == "rect" then
      shapes = shapes + 1
      if not options.keep or options.keep[shapes] then
        local own = apply(a)
        local fills, strokes = own.fill ~= "none", own.stroke ~= "none"
        out[#out + 1] = "q"
        if a.mask then out[#out + 1] = clip(masks[a.mask:match("url%(#(.-)%)")]) end
        if fills and own.fill ~= "currentColor" and not options.drop_color then
          out[#out + 1] = color(own.fill) .. " rg"
        end
        if strokes then
          if own.stroke ~= "currentColor" and not options.drop_color then
            out[#out + 1] = color(own.stroke) .. " RG"
          end
          out[#out + 1] = string.format(
            "%s w %d J %d j", number(tonumber(own["stroke-width"])),
            line_caps[own["stroke-linecap"]], line_joins[own["stroke-linejoin"]]
          )
        end
        out[#out + 1] = draw(shape(name, a))
        out[#out + 1] = fills and strokes and "B" or fills and "f" or strokes and "S" or "n"
        out[#out + 1] = "Q"
      end
    elseif name ~= "defs" and name ~= "svg" then
      fail("element <%s> is not supported", name)
    end
  end
  return table.concat(out, "\n"), width, height, shapes
end

-------------------------------------------------------------------------------------------------
-- PDF: one page with one content stream.
-------------------------------------------------------------------------------------------------

local function pdf(content, width, height)
  local stream = zlib.compress(content, 9)
  local objects = {
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Kids [3 0 R] /Count 1 >>",
    string.format(
      "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %s %s] /Resources << >> /Contents 4 0 R >>",
      number(width), number(height)
    ),
    string.format("<< /Length %d /Filter /FlateDecode >>\nstream\n%s\nendstream", #stream, stream),
  }
  local parts = { "%PDF-1.5\n%\xE2\xE3\xCF\xD3\n" }
  local length, offsets = #parts[1], {}
  for index, object in ipairs(objects) do
    offsets[index] = length
    parts[#parts + 1] = string.format("%d 0 obj\n%s\nendobj\n", index, object)
    length = length + #parts[#parts]
  end
  parts[#parts + 1] = string.format("xref\n0 %d\n0000000000 65535 f \n", #objects + 1)
  for _, offset in ipairs(offsets) do
    parts[#parts + 1] = string.format("%010d 00000 n \n", offset)
  end
  parts[#parts + 1] = string.format("trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n", #objects + 1, length)
  return table.concat(parts)
end

local function convert(from, to, options)
  local content, width, height, shapes = svg_to_content(read(source .. "/" .. from), options)
  write(target .. "/assets/" .. to .. ".pdf", pdf(content, width, height))
  return shapes
end

-------------------------------------------------------------------------------------------------
-- The files
-------------------------------------------------------------------------------------------------

if not lfs.isdir(source) then fail("there is no design system at %s", source) end
if not lfs.isdir(target) then fail("run this script in the root of the repository") end
for _, folder in ipairs({ "logo", "motifs", "icons" }) do make_folder(target .. "/assets/" .. folder) end

convert("brand/logo/logo_light.svg", "logo/logo")
convert("brand/logo/logo-wordmark_light.svg", "logo/logo-wordmark")
convert("brand/logo/logo-stacked_light.svg", "logo/logo-stacked")
convert("brand/logo/logo_white.svg", "logo/logo-white")
convert("brand/logo/logo_dark.svg", "logo/logo-dark")
convert("brand/logo/logo-wordmark_white.svg", "logo/logo-wordmark-white")
convert("brand/logo/logo-wordmark_dark.svg", "logo/logo-wordmark-dark")

for _, motif in ipairs({ "ring", "ring-outer", "speech-bubble", "three-dots", "dots-and-stripes" }) do
  convert("brand/motifs/" .. motif .. ".svg", "motifs/" .. motif)
end
-- The nine segments of the outer ring one by one, each in the frame of the whole ring. The file
-- lists them in the direction in which the logo leads from grey and blue to yellow.
local segments = 9
for index = 1, segments do
  local count = convert("brand/motifs/ring-outer.svg", "motifs/ring-segment-" .. index, { keep = { [index] = true } })
  if count ~= segments then fail("the outer ring has %d segments, not %d", count, segments) end
end
-- The foot that makes a speech bubble of the ring, in the same frame. It is the last shape of its file.
local bubble = read(source .. "/brand/motifs/speech-bubble.svg")
local _, shapes = bubble:gsub("<path ", "")
convert("brand/motifs/speech-bubble.svg", "motifs/ring-foot", { keep = { [shapes] = true } })
-- The dots and the three stripes one by one, each in the frame of all. The file begins with the four
-- dots, then follow the lower, the middle and the upper stripe; here the upper one is the first.
local list = "brand/motifs/dots-and-stripes.svg"
local pieces = convert(list, "motifs/dots", { keep = { true, true, true, true } })
if pieces ~= 7 then fail("the dots and stripes have %d pieces, not 7", pieces) end
for index = 1, 3 do convert(list, "motifs/stripe-" .. index, { keep = { [8 - index] = true } }) end

local icons, gone = {}, {}
for file in lfs.dir(source .. "/packages/icons/svg") do
  local name = file:match("^(.+)%.svg$")
  if name then icons[#icons + 1] = name end
end
table.sort(icons)
for _, icon in ipairs(icons) do
  convert("packages/icons/svg/" .. icon .. ".svg", "icons/" .. icon)
  icons[icon] = true
end
-- Symbols that the design system no longer has.
for file in lfs.dir(target .. "/assets/icons") do
  local name = file:match("^(.+)%.pdf$")
  if name and not icons[name] then gone[#gone + 1] = name end
end
for _, name in ipairs(gone) do
  os.remove(target .. "/assets/icons/" .. name .. ".pdf")
  print("build-assets: the symbol " .. name .. " is gone.")
end

-- The tokens. A colour `color.blue.700` becomes the xcolor name `dbf-blue-700`, a role
-- `color.role.text-muted` becomes `dbf-text-muted`. The roles are those of the light mode: the
-- column "Druck" of the design system is meant for printed web pages (docs/marke/farben.md).
local tokens = utilities.json.tolua(read(source .. "/packages/tokens/json/tokens.json"))
local function sorted(values)
  local names = {}
  for name in pairs(values) do names[#names + 1] = name end
  table.sort(names)
  return names
end
local lines = {
  "% Generated by scripts/build-assets.lua from the design tokens of the design system.",
  "% Do not edit: change the tokens there and run the script again.",
  "%",
  "% Colours",
}
for _, name in ipairs(sorted(tokens.primitive)) do
  local short = name:match("^color%.(.+)$")
  if short then
    lines[#lines + 1] = string.format(
      "\\definecolor{dbf-%s}{HTML}{%s}", short:gsub("%.", "-"), tokens.primitive[name]:sub(2):upper()
    )
  end
end
lines[#lines + 1] = "%"
lines[#lines + 1] = "% Colour roles"
for _, name in ipairs(sorted(tokens.roles.light)) do
  local short = name:match("^color%.role%.(.+)$")
  lines[#lines + 1] = string.format(
    "\\definecolor{dbf-%s}{HTML}{%s}", short:gsub("%.", "-"), tokens.roles.light[name]:sub(2):upper()
  )
end
lines[#lines + 1] = "%"
lines[#lines + 1] = "% Inks for the brand colours on coated paper (FOGRA39): cyan, magenta, yellow, black in percent"
local count = 0
for hex, inks in read(source .. "/docs/marke/farben.md"):gmatch("\n| [^|]-`#(%x%x%x%x%x%x)` | ([CMYK%d ]+) |") do
  local values = {}
  for ink in ("CMYK"):gmatch(".") do values[#values + 1] = inks:match(ink .. "(%d+)") or "0" end
  lines[#lines + 1] = string.format("\\dbfsetinks{%s}{%s}", hex:upper(), table.concat(values, ","))
  count = count + 1
end
if count == 0 then fail("docs/marke/farben.md contains no table of print colours") end
lines[#lines + 1] = "%"
lines[#lines + 1] = "% Sizes for print. A point of the design system is a DTP point, which TeX calls bp."
for _, name in ipairs(sorted(tokens.primitive)) do
  local value = tostring(tokens.primitive[name])
  if name:match("^print%.size%.") then
    lines[#lines + 1] = string.format("\\dbfsettoken{%s}{%s}", name, (value:gsub("pt$", "bp")))
  elseif name:match("^text%.measure") or name:match("^text%.line%-height") or name:match("^text%.tracking")
    or name:match("^icon%.scale") or name:match("^font%.print") then
    lines[#lines + 1] = string.format("\\dbfsettoken{%s}{%s}", name, value)
  end
end
lines[#lines + 1] = "%"
lines[#lines + 1] = "% The type scale of the screen as ratios to the size of the text, so that it fits every edition"
local function rem(name)
  return tonumber(tokens.primitive[name]:match("^([%d.]+)rem$")) or fail("%s is not in rem", name)
end
for _, name in ipairs(sorted(tokens.primitive)) do
  local short = name:match("^text%.size%.(.+)$")
  if short then
    lines[#lines + 1] = string.format("\\dbfsettoken{ratio.%s}{%s}", short, number(rem(name) / rem("text.size.body")))
  end
end
lines[#lines + 1] = "\\endinput"
write(target .. "/dbfcommon-tokens.tex", table.concat(lines, "\n") .. "\n")

-------------------------------------------------------------------------------------------------
-- The slides: their measures become tokens, such as slide.places.title for MEASURES.places.title,
-- and their colours take the names of the roles that they play.
-------------------------------------------------------------------------------------------------

local pipe = io.popen(string.format("node scripts/slides.mjs '%s'", source))
local slides = utilities.json.tolua(pipe and pipe:read("*a") or "")
if pipe then pipe:close() end
if type(slides) ~= "table" or not slides.measures then
  fail("scripts/slides.mjs gives no measures; does this machine have Node?")
end

local roles = {
  bg = "background", text = "text", head = "heading", muted = "text-muted", mark = "ornament", bar = "bar",
  line = "border-control", link = "link", quiet = "quiet", done = "done", voice = "voice", dots = "dots",
}
local function role(name) return roles[name] or fail("the colour %s of the slides has no role", name) end

lines = {
  "% Generated by scripts/build-assets.lua from the slides of the design system.",
  "% Do not edit: change them there and run the script again.",
  "%",
  "% Measures. A slide is 960 bp wide and 540 bp high, as in PowerPoint; places count from its top left corner.",
  "% Line heights, letter spacing and what hangs out are shares of the size of the letters.",
}
local shares = { line = true, track = true, hang = true }
local sizes = {}
for name, size in pairs(slides.measures.size) do sizes[size] = name end
local function measures(name, value)
  if name == "lines.names" then
    -- How large the part that begins is, for each number of parts: the class wants the name of that size.
    for _, parts in ipairs(sorted(value)) do
      local size = sizes[value[parts]] or fail("the slides have no size of %s points", value[parts])
      lines[#lines + 1] = string.format("\\dbfsettoken{slide.%s.%s}{%s}", name, parts, size)
    end
  elseif type(value) == "table" and value[1] then
    -- The colours of several segments or stripes
    local names = {}
    for index, color in ipairs(value) do names[index] = role(color) end
    lines[#lines + 1] = string.format("\\dbfsettoken{slide.%s}{%s}", name, table.concat(names, ","))
  elseif type(value) == "table" then
    for _, key in ipairs(sorted(value)) do measures(name .. "." .. key, value[key]) end
  elseif type(value) == "string" then
    lines[#lines + 1] = string.format("\\dbfsettoken{slide.%s}{%s}", name, role(value))
  else
    local unit = shares[name:match("^%a+")] and "" or "bp"
    lines[#lines + 1] = string.format("\\dbfsettoken{slide.%s}{%s%s}", name, number(value), unit)
  end
end
local plain = {}
for _, name in ipairs(sorted(slides.measures)) do
  local value = slides.measures[name]
  if name == "page" then
    measures("width", value[1])
    measures("height", value[2])
  elseif name == "shares" then
    -- How many segments of the ring each part of a talk gets.
    for _, parts in ipairs(sorted(value)) do
      plain[#plain + 1] = string.format("\\dbfsettoken{slide.shares.%s}{%s}", parts, table.concat(value[parts], ","))
    end
  elseif name ~= "columns" then
    measures(name, value)
  end
end
for _, line in ipairs(plain) do lines[#lines + 1] = line end

lines[#lines + 1] = "%"
lines[#lines + 1] = "% The steps from blue to yellow under a key figure"
for index, hex in ipairs(slides.steps) do
  lines[#lines + 1] = string.format("\\definecolor{dbf-step-%d}{HTML}{%s}", index, hex:sub(2):upper())
end
lines[#lines + 1] = "%"
lines[#lines + 1] = "% The colour roles of the dark mode"
for _, name in ipairs(sorted(tokens.roles.dark)) do
  lines[#lines + 1] = string.format(
    "\\dbfslidecolor{dark}{%s}{%s}", name:match("^color%.role%.(.+)$"):gsub("%.", "-"),
    tokens.roles.dark[name]:sub(2):upper()
  )
end
for _, mode in ipairs({ "light", "dark" }) do
  for _, ground in ipairs({ "page", "stage" }) do
    lines[#lines + 1] = "%"
    lines[#lines + 1] = string.format(
      "%% Colours of %s slides %s", mode, ground == "page" and "on the ground of the page" or "on navy"
    )
    for _, name in ipairs(sorted(slides.sets[mode][ground])) do
      lines[#lines + 1] = string.format(
        "\\dbfslidecolor{%s}{%s%s}{%s}", mode, ground == "stage" and "stage-" or "", role(name),
        slides.sets[mode][ground][name]:sub(2):upper()
      )
    end
  end
end
lines[#lines + 1] = "\\endinput"
write(target .. "/dbftalk-tokens.tex", table.concat(lines, "\n") .. "\n")

print(string.format("build-assets: %d symbols, 7 logos, 19 motifs and the tokens are written.", #icons))
