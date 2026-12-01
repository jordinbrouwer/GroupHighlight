local GH = GroupHighlight

local EMPTY, PLAYER = ".", "@"
local INDEX = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
local INDEX_OF = {}
for n = 1, #INDEX do INDEX_OF[INDEX:sub(n, n)] = n end

GH.DRAWING_SIZES = { 16, 32, 48, 64 }
GH.DRAWING_PLAYER = PLAYER
GH.MAX_DRAWING_COLORS = #INDEX
GH.MAX_DRAWING_NAME = 24

local TARGET = {
  Name = "Target", Size = 64, Colors = { "F2EEE4", "A39D90", "E8384F", "A81F33", "FFB3BD" },
  Pixels = table.concat({
    "..............................@@@@..............................",
    ".............................@@@@@@.............................",
    "............................@@AAAB@@............................",
    "............................@@AAAB@@............................",
    "............................@@AAAB@@............................",
    "...........................@@@AAAB@@@...........................",
    ".......................@@@@@@@AAAB@@@@@@@.......................",
    ".....................@@@@@@AAAAAAAAAB@@@@@@.....................",
    "...................@@@@AAAAAAAAAAAAAAAAAB@@@@...................",
    "..................@@@AAAAAAAAAAAAAAAAAAAAAB@@@..................",
    "................@@@AAAAAAAAAAAAAAAAAAAAAAAAAB@@@................",
    "...............@@@AAAAAAAAABBBAAABBBAAAAAAAAAB@@@...............",
    "..............@@AAAAAAABBBBB@@AAAB@@BBBBAAAAAAAB@@..............",
    ".............@@AAAAAABBB@@@@@@AAAB@@@@@@BBAAAAAAB@@.............",
    "............@@AAAAAABB@@@@@@@@AAAB@@@@@@@@BAAAAAAB@@............",
    "...........@@AAAAABBB@@@....@@AAAB@@....@@@BBAAAAAB@@...........",
    "..........@@AAAAABB@@@......@@AAAB@@......@@@BAAAAAB@@..........",
    "..........@@AAAABB@@@.......@@BBBB@@.......@@@BAAAAB@@..........",
    ".........@@AAAABB@@..........@@@@@@..........@@BAAAAB@@.........",
    "........@@AAAAAB@@............@@@@............@@AAAAAB@@........",
    "........@@AAAABB@@............................@@BAAAAB@@........",
    ".......@@AAAABB@@..............................@@BAAAAB@@.......",
    ".......@@AAAAB@@............@@@@@@@@............@@AAAAB@@.......",
    "......@@AAAABB@@...........@@@@@@@@@@...........@@BAAAAB@@......",
    "......@@AAAAB@@...........@@DDDDDDDD@@...........@@AAAAB@@......",
    "......@@AAAAB@@..........@@DDDDDDDDDD@@..........@@AAAAB@@......",
    "......@@AAAAB@@.........@@DDDDDDDCDDDD@@.........@@AAAAB@@......",
    ".....@@AAAABB@@........@@DDDDDECCCCCCDD@@........@@BAAAAB@@.....",
    "..@@@@@AAAAB@@@@@@....@@DDDDDEECCCCCCCDD@@....@@@@@@AAAAB@@@@@..",
    ".@@@@@@AAAAB@@@@@@@...@@DDDDEEECCCCCCCCD@@...@@@@@@@AAAAB@@@@@@.",
    "@@AAAAAAAAAAAAAAAB@@..@@DDDEEEECCCCCCCCC@@..@@AAAAAAAAAAAAAAAB@@",
    "@@AAAAAAAAAAAAAAAB@@..@@DDDCCCCCCCCCCCCC@@..@@AAAAAAAAAAAAAAAB@@",
    "@@AAAAAAAAAAAAAAAB@@..@@DDDCCCCCCCCCCCCC@@..@@AAAAAAAAAAAAAAAB@@",
    "@@BBBBBAAAABBBBBBB@@..@@DDCCCCCCCCCCCCCC@@..@@BBBBBBAAAABBBBBB@@",
    ".@@@@@@AAAAB@@@@@@@...@@DDDCCCCCCCCCCCCC@@...@@@@@@@AAAAB@@@@@@.",
    "..@@@@@AAAAB@@@@@@....@@DDDCCCCCCCCCCCCC@@....@@@@@@AAAAB@@@@@..",
    ".....@@BAAAAB@@........@@DDCCCCCCCCCCCC@@........@@AAAABB@@.....",
    "......@@AAAAB@@.........@@DDCCCCCCCCCC@@.........@@AAAAB@@......",
    "......@@AAAAB@@..........@@DDCCCCCCCC@@..........@@AAAAB@@......",
    "......@@AAAAB@@...........@@DDCCCCCC@@...........@@AAAAB@@......",
    "......@@BAAAAB@@...........@@@@@@@@@@...........@@AAAABB@@......",
    ".......@@AAAAB@@............@@@@@@@@............@@AAAAB@@.......",
    ".......@@BAAAAB@@..............................@@AAAABB@@.......",
    "........@@AAAAAB@@............................@@AAAAAB@@........",
    "........@@BAAAAB@@............@@@@............@@AAAABB@@........",
    ".........@@BAAAAB@@..........@@@@@@..........@@AAAABB@@.........",
    "..........@@AAAAAB@@@.......@@AAAB@@.......@@@AAAAAB@@..........",
    "..........@@BAAAAAB@@@......@@AAAB@@......@@@AAAAABB@@..........",
    "...........@@BAAAAAAB@@@....@@AAAB@@....@@@AAAAAABB@@...........",
    "............@@BAAAAAAB@@@@@@@@AAAB@@@@@@@@AAAAAABB@@............",
    ".............@@BAAAAAAAB@@@@@@AAAB@@@@@@AAAAAAABB@@.............",
    "..............@@BBAAAAAAAAAB@@AAAB@@AAAAAAAAABBB@@..............",
    "...............@@@BAAAAAAAAAAAAAAAAAAAAAAAAABB@@@...............",
    "................@@@BBAAAAAAAAAAAAAAAAAAAAABBB@@@................",
    "..................@@@BBAAAAAAAAAAAAAAAAABBB@@@..................",
    "...................@@@@BBBBAAAAAAAAABBBBB@@@@...................",
    ".....................@@@@@@BBBAAABBBB@@@@@@.....................",
    ".......................@@@@@@@AAAB@@@@@@@.......................",
    "...........................@@@AAAB@@@...........................",
    "............................@@AAAB@@............................",
    "............................@@AAAB@@............................",
    "............................@@BBBB@@............................",
    ".............................@@@@@@.............................",
    "..............................@@@@..............................",
  }),
}

local function Options() return GH.GetOptions() end
local function Library()
  local options = Options()
  return options and options.Drawings
end
local function Notify()
  if GH.NotifyChanged then GH.NotifyChanged("Drawings") end
end

local function CopyDrawing(drawing)
  local colors = {}
  for n, color in ipairs(drawing.Colors) do colors[n] = color end
  return { Name = drawing.Name, Size = drawing.Size, Colors = colors, Pixels = drawing.Pixels }
end
GH.CopyDrawing = CopyDrawing

local function IsValidSize(size)
  for _, valid in ipairs(GH.DRAWING_SIZES) do
    if size == valid then return true end
  end
  return false
end

GH.IsValidDrawing = function(drawing)
  if type(drawing) ~= "table" or type(drawing.Name) ~= "string" or drawing.Name == "" then return false end
  if not IsValidSize(drawing.Size) or type(drawing.Colors) ~= "table" or #drawing.Colors > #INDEX then return false end
  local count = 0
  for _, color in pairs(drawing.Colors) do
    count = count + 1
    if type(color) ~= "string" or not color:find("^%x%x%x%x%x%x$") then return false end
  end
  if count ~= #drawing.Colors then return false end
  local pixels = drawing.Pixels
  if type(pixels) ~= "string" or #pixels ~= drawing.Size * drawing.Size then return false end
  return not pixels:find("[^%.@" .. INDEX:sub(1, #drawing.Colors) .. "]")
end

GH.GetDrawing = function(id)
  local library = Library()
  return library and id ~= nil and library[id] or nil
end

GH.GetDrawingIds = function()
  local ids = {}
  for id in pairs(Library() or {}) do ids[#ids + 1] = id end
  local library = Library()
  table.sort(ids, function(a, b)
    local nameA, nameB = library[a].Name:lower(), library[b].Name:lower()
    if nameA ~= nameB then return nameA < nameB end
    return a < b
  end)
  return ids
end

GH.PixelColor = function(drawing, char)
  if char == PLAYER then return PLAYER end
  return drawing.Colors[INDEX_OF[char] or 0]
end

local function CompactColors(drawing)
  local used, colors, map = {}, {}, {}
  for char in drawing.Pixels:gmatch("[^%.@]") do used[char] = true end
  for n, color in ipairs(drawing.Colors) do
    local char = INDEX:sub(n, n)
    if used[char] then
      colors[#colors + 1] = color
      map[char] = INDEX:sub(#colors, #colors)
    end
  end
  drawing.Colors = colors
  drawing.Pixels = drawing.Pixels:gsub("[^%.@]", map)
end
GH.CompactDrawing = CompactColors

local function CharFor(drawing, color)
  if color == nil then return EMPTY end
  if color == PLAYER then return PLAYER end
  color = color:upper()
  for n, known in ipairs(drawing.Colors) do
    if known == color then return INDEX:sub(n, n) end
  end
  if #drawing.Colors >= #INDEX then CompactColors(drawing) end
  if #drawing.Colors >= #INDEX then return nil end
  drawing.Colors[#drawing.Colors + 1] = color
  return INDEX:sub(#drawing.Colors, #drawing.Colors)
end

GH.SetPixel = function(drawing, x, y, color)
  local char = CharFor(drawing, color)
  if not char then return false end
  local at = y * drawing.Size + x + 1
  if drawing.Pixels:sub(at, at) ~= char then
    drawing.Pixels = drawing.Pixels:sub(1, at - 1) .. char .. drawing.Pixels:sub(at + 1)
  end
  return true
end

GH.ResampleDrawing = function(drawing, size)
  local old = drawing.Size
  if size == old then return end
  local rows = {}
  for y = 0, size - 1 do
    local row = {}
    local fromY = math.floor(y * old / size)
    for x = 0, size - 1 do
      local at = fromY * old + math.floor(x * old / size) + 1
      row[x + 1] = drawing.Pixels:sub(at, at)
    end
    rows[y + 1] = table.concat(row)
  end
  drawing.Size, drawing.Pixels = size, table.concat(rows)
  CompactColors(drawing)
end

local runsCache = setmetatable({}, { __mode = "k" })
GH.DrawingState = function(drawing)
  return { pixels = drawing.Pixels, colors = drawing.Colors, count = #drawing.Colors }
end
GH.SameDrawingState = function(state, drawing)
  return state ~= nil and drawing ~= nil and state.pixels == drawing.Pixels and state.colors == drawing.Colors
    and state.count == #drawing.Colors
end
GH.DrawingRuns = function(drawing)
  local cached = runsCache[drawing]
  if GH.SameDrawingState(cached, drawing) then return cached.runs end
  local runs, size, pixels = {}, drawing.Size, drawing.Pixels
  for y = 0, size - 1 do
    local start, current
    for x = 0, size do
      local char = x < size and pixels:sub(y * size + x + 1, y * size + x + 1) or EMPTY
      if char ~= current then
        if current and current ~= EMPTY then
          runs[#runs + 1] = { start, y, x - start, GH.PixelColor(drawing, current) }
        end
        start, current = x, char
      end
    end
  end
  cached = GH.DrawingState(drawing)
  cached.runs = runs
  runsCache[drawing] = cached
  return runs
end

GH.EmptyPixels = function(size) return string.rep(EMPTY, size * size) end

local UTF8_LETTER = "[%z\1-\127\194-\244][\128-\191]*"
local function Letters(text)
  return select(2, text:gsub(UTF8_LETTER, ""))
end
local function FirstLetters(text, count)
  local letters = {}
  for letter in text:gmatch(UTF8_LETTER) do
    if #letters >= count then break end
    letters[#letters + 1] = letter
  end
  return table.concat(letters)
end

GH.ValidDrawingName = function(name, exceptId)
  if type(name) ~= "string" then return nil, "drawing_name_empty" end
  name = name:gsub("|", ""):match("^%s*(.-)%s*$")
  if name == "" then return nil, "drawing_name_empty" end
  if Letters(name) > GH.MAX_DRAWING_NAME then return nil, "drawing_name_long" end
  local lower = name:lower()
  for id, drawing in pairs(Library() or {}) do
    if id ~= exceptId and drawing.Name:lower() == lower then return nil, "drawing_name_taken" end
  end
  return name
end

GH.FreeDrawingName = function(base)
  local n = 1
  while true do
    local suffix = n == 1 and "" or (" " .. n)
    local name = FirstLetters(base, GH.MAX_DRAWING_NAME - #suffix) .. suffix
    if GH.ValidDrawingName(name) then return name end
    n = n + 1
  end
end

GH.CopyName = function(name)
  return GH.FreeDrawingName(name .. " copy")
end

local function Add(drawing)
  local options = Options()
  options.Drawings = options.Drawings or {}
  local id = type(options.NextDrawingId) == "number" and options.NextDrawingId or 1
  while options.Drawings[id] do id = id + 1 end
  options.Drawings[id] = drawing
  options.NextDrawingId = id + 1
  Notify()
  return id
end

GH.NewDrawing = function(name, size)
  local valid, reason = GH.ValidDrawingName(name)
  if not valid then return nil, reason end
  return Add({ Name = valid, Size = size, Colors = {}, Pixels = GH.EmptyPixels(size) })
end

GH.RenameDrawing = function(id, name)
  local drawing = GH.GetDrawing(id)
  local valid, reason = GH.ValidDrawingName(name, id)
  if not drawing or not valid then return false, reason end
  drawing.Name = valid
  Notify()
  return true
end

GH.DuplicateDrawing = function(id, name)
  local drawing = GH.GetDrawing(id)
  local valid, reason = GH.ValidDrawingName(name)
  if not drawing or not valid then return nil, reason end
  local copy = CopyDrawing(drawing)
  copy.Name = valid
  return Add(copy)
end

GH.DeleteDrawing = function(id)
  local options = Options()
  if not options or not GH.GetDrawing(id) then return end
  options.Drawings[id] = nil
  local function Release(look)
    if look.Shape == "drawing" and look.DrawingId == id then
      look.Shape, look.DrawingId = GH.Defaults.Shape, nil
    end
  end
  Release(options)
  for _, look in pairs(options.MemberShapes or {}) do Release(look) end
  Notify()
end

GH.SaveDrawing = function(id, drawing)
  local stored = GH.GetDrawing(id)
  if not stored then return end
  local copy = CopyDrawing(drawing)
  stored.Size, stored.Colors, stored.Pixels = copy.Size, copy.Colors, copy.Pixels
  Notify()
end

GH.SeedDrawings = function(options)
  if options.Drawings ~= nil then return end
  options.Drawings = { [1] = CopyDrawing(TARGET) }
  options.NextDrawingId = 2
end

GH.CellsBetween = function(x0, y0, x1, y1)
  local steps = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  local cells = {}
  for step = 0, steps do
    local t = steps == 0 and 0 or step / steps
    cells[#cells + 1] = { math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5) }
  end
  return cells
end
