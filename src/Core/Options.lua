local GH = GroupHighlight
local GetOptions = GH.GetOptions

GH.Modes = { "off", "party", "raid" }

GH.Defaults = {
  Enabled = true,
  Mode = "party",
  ShowSelf = false,
  ShowTarget = false,
  Shape = "triangle",
  Filled = true,
  ChevronCount = 2,
  ChevronFade = true,
  DrawingId = nil,
  MemberColors = {},
  MemberShapes = {},
  ArrowSize = 32,
  Lift = 1,
}

GH.Sections = {
  who = { "Enabled", "Mode", "ShowSelf", "ShowTarget" },
  look = { "Shape", "Filled", "ChevronCount", "ChevronFade", "DrawingId", "ArrowSize", "Lift" },
  members = { "MemberColors", "MemberShapes" },
}

local function CopyValue(value)
  if type(value) ~= "table" then return value end
  local copy = {}
  for key, inner in pairs(value) do
    copy[key] = CopyValue(inner)
  end
  return copy
end

GH.GetMode = function()
  local options = GetOptions()
  return options and options.Mode or "off"
end

GH.IsEnabled = function()
  local options = GetOptions()
  return options ~= nil and options.Enabled ~= false
end

GH.IsValidMode = function(mode)
  for _, value in ipairs(GH.Modes) do
    if value == mode then return true end
  end
  return false
end

local refreshPending = false
local function Refresh()
  refreshPending = false
  if GH.RefreshWindow then GH.RefreshWindow() end
  if GH.Highlight_Refresh then GH.Highlight_Refresh() end
end
local function NotifyChanged()
  if not C_Timer then return Refresh() end
  if refreshPending then return end
  refreshPending = true
  C_Timer.After(0, Refresh)
end
GH.NotifyChanged = NotifyChanged
GH.RequestRefresh = NotifyChanged

GH.SetOption = function(key, value)
  local options = GetOptions()
  if not options or options[key] == value then return false end
  options[key] = value
  NotifyChanged(key)
  return true
end

GH.SetMode = function(mode)
  if not GH.IsValidMode(mode) then return false end
  GH.SetOption("Mode", mode)
  return true
end

GH.ToggleEnabled = function()
  local options = GetOptions()
  if not options then return end
  local L = GH.Loc
  local enabled = not GH.IsEnabled()
  GH.SetOption("Enabled", enabled)
  GH.ShowToast(L("toggle_message"):format(L(enabled and "state_on" or "state_off")))
end

GH.SetMemberColor = function(name, r, g, b)
  local options = GetOptions()
  if not options or not name then return end
  options.MemberColors = options.MemberColors or {}
  options.MemberColors[name] = r and { r = r, g = g, b = b } or nil
  NotifyChanged("MemberColors")
end

local function SanitizeDrawingId(look)
  look.Drawing = nil
  if look.DrawingId ~= nil and not GH.GetDrawing(look.DrawingId) then look.DrawingId = nil end
  if look.Shape ~= "drawing" or look.DrawingId ~= nil then return end
  local first = GH.GetDrawingIds()[1]
  if first then look.DrawingId = first else look.Shape = GH.Defaults.Shape end
end

GH.LOOK_KEYS = { "Shape", "Filled", "ChevronCount", "ChevronFade", "DrawingId", "ArrowSize", "Lift" }

local function SameLook(a, b)
  return GH.GetLookTexture(a) == GH.GetLookTexture(b) and (a.Shape ~= "drawing" or a.DrawingId == b.DrawingId)
    and a.ArrowSize == b.ArrowSize and a.Lift == b.Lift
end

GH.SetMemberShape = function(name, look, exact)
  local options = GetOptions()
  if not options or not name then return end
  if look and not exact and SameLook(look, options) then look = nil end
  local copy
  if look then
    copy = {}
    for _, key in ipairs(GH.LOOK_KEYS) do copy[key] = look[key] end
    SanitizeDrawingId(copy)
  end
  options.MemberShapes = options.MemberShapes or {}
  options.MemberShapes[name] = copy
  NotifyChanged("MemberShapes")
end

GH.ResetSection = function(section)
  local options = GetOptions()
  local keys = GH.Sections[section]
  if not options or not keys then return end
  for _, key in ipairs(keys) do
    options[key] = CopyValue(GH.Defaults[key])
  end
  if section == "members" then
    if GH.CloseColorPicker then GH.CloseColorPicker(true) end
    if GH.CloseShapePicker then GH.CloseShapePicker(true) end
  end
  NotifyChanged("Defaults")
end

local DB_VERSION = 4

local function MigrateStyle(options)
  local style = options.Style
  if style == nil then return end
  options.Style = nil
  if options.Shape ~= nil then return end
  if style == "outline" then
    options.Shape, options.Filled = "triangle", false
  elseif style == "chevron1" then
    options.Shape, options.ChevronCount = "chevron", 1
  elseif style == "chevron" or style == "chevron2" then
    options.Shape, options.ChevronCount = "chevron", 2
  elseif style == "chevron3" then
    options.Shape, options.ChevronCount = "chevron", 3
  else
    options.Shape = "triangle"
  end
end

local function MigrateFilled(options)
  if options.TriangleFilled == nil then return end
  if options.Filled == nil then options.Filled = options.TriangleFilled end
  options.TriangleFilled = nil
end

-- Before Enabled existed, Off switched the whole addon off; it now means "no group".
local function MigrateEnabled(options)
  if options.Enabled == nil and options.Mode == "off" then
    options.Enabled = false
    local last = options.LastMode
    options.Mode = (last and last ~= "off" and GH.IsValidMode(last)) and last or GH.Defaults.Mode
  end
  options.LastMode = nil
end

local function Migrate(options)
  if (options.DbVersion or 0) >= DB_VERSION then return end
  MigrateStyle(options)
  MigrateFilled(options)
  MigrateEnabled(options)
  options.DbVersion = DB_VERSION
end

local function SanitizeDrawings(options)
  if type(options.Drawings) ~= "table" then options.Drawings = {} end
  for id, drawing in pairs(options.Drawings) do
    if type(id) ~= "number" or not GH.IsValidDrawing(drawing) then options.Drawings[id] = nil end
  end
  if type(options.NextDrawingId) ~= "number" then options.NextDrawingId = 1 end
  options.RecentDrawColors = nil
  SanitizeDrawingId(options)
end

local function SaneLift(lift, fallback)
  if type(lift) ~= "number" then return fallback end
  return math.max(1, math.min(50, math.floor(lift + 0.5)))
end

local function SanitizeColors(options)
  if type(options.MemberColors) ~= "table" then options.MemberColors = {} end
  for name, color in pairs(options.MemberColors) do
    if type(name) ~= "string" or type(color) ~= "table" or type(color.r) ~= "number" or type(color.g) ~= "number"
      or type(color.b) ~= "number" then
      options.MemberColors[name] = nil
    end
  end
end

local function Sanitize(options)
  local defaults = GH.Defaults
  if not GH.ShapeInfo[options.Shape] then options.Shape = defaults.Shape end
  options.Lift = SaneLift(options.Lift, defaults.Lift)
  SanitizeColors(options)
  if type(options.ArrowSize) ~= "number" then options.ArrowSize = defaults.ArrowSize end
  SanitizeDrawings(options)
  if type(options.MemberShapes) ~= "table" then options.MemberShapes = {} end
  for name, look in pairs(options.MemberShapes) do
    if type(name) ~= "string" or type(look) ~= "table" or not GH.ShapeInfo[look.Shape] then
      options.MemberShapes[name] = nil
    else
      if type(look.ArrowSize) ~= "number" then look.ArrowSize = options.ArrowSize end
      look.Lift = SaneLift(look.Lift, options.Lift)
      SanitizeDrawingId(look)
    end
  end
  local count = options.ChevronCount
  if type(count) ~= "number" or count < 1 or count > 3 then options.ChevronCount = defaults.ChevronCount end
  if not GH.IsValidMode(options.Mode) then options.Mode = defaults.Mode end
end

GH.On("ADDON_LOADED", function(addonName)
  if addonName ~= GH.AddonName then return end
  GroupHighlightDB = GroupHighlightDB or {}
  local options = GroupHighlightDB
  Migrate(options)
  GH.SeedDrawings(options)
  for key, value in pairs(GH.Defaults) do
    if options[key] == nil then options[key] = CopyValue(value) end
  end
  Sanitize(options)
  if GH.Highlight_Refresh then GH.Highlight_Refresh() end
end)

local function MigrateNames(options)
  if options.NamesWithRealm then return end
  local realm = GetNormalizedRealmName and GetNormalizedRealmName()
  if not realm or realm == "" then return end
  for _, list in ipairs({ options.MemberColors, options.MemberShapes }) do
    local renamed = {}
    for name, value in pairs(list) do
      if not name:find("-", 1, true) then renamed[name] = value end
    end
    for name, value in pairs(renamed) do
      list[name] = nil
      local full = name .. "-" .. realm
      if list[full] == nil then list[full] = value end
    end
  end
  options.NamesWithRealm = true
end

GH.On("PLAYER_LOGIN", function()
  local options = GetOptions()
  if options then
    MigrateNames(options)
    NotifyChanged()
  end
end)
