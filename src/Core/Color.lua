local GH = GroupHighlight
local GetOptions = GH.GetOptions

GH.DEFAULT_COLOR = { 1, 0.82, 0 }
local DEFAULT_COLOR = GH.DEFAULT_COLOR

local GROUP_TOKENS = { "party1", "party2", "party3", "party4" }
for index = 1, 40 do GROUP_TOKENS[#GROUP_TOKENS + 1] = "raid" .. index end

local function GroupTokenFor(unit)
  for _, token in ipairs(GROUP_TOKENS) do
    if GH.IsTrue(UnitIsUnit, unit, token) then return token end
  end
end
GH.GroupTokenFor = GroupTokenFor

local function FullName(unit)
  local ok, name, realm = pcall(UnitFullName, unit)
  if not ok or GH.IsSecret(name) or GH.IsSecret(realm) or not name then return nil end
  if not realm or realm == "" then realm = GetNormalizedRealmName and GetNormalizedRealmName() end
  if not realm or realm == "" then return nil end
  return name .. "-" .. realm, name
end

local function ColorFor(token)
  local options = GetOptions()
  local name = FullName(token)
  if name and options and options.MemberColors then
    local color = options.MemberColors[name]
    if color then return color.r, color.g, color.b end
  end
  if not GH.IsTrue(UnitIsPlayer, token) then return end
  local ok, _, class = pcall(UnitClass, token)
  if ok and not GH.IsSecret(class) and class then
    local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if color then return color.r, color.g, color.b end
  end
end

local function GetColor(unit, token)
  if token == nil then token = GroupTokenFor(unit) end
  local r, g, b = ColorFor(token or unit)
  if not r and token then r, g, b = ColorFor(unit) end
  if r then return r, g, b end
  return DEFAULT_COLOR[1], DEFAULT_COLOR[2], DEFAULT_COLOR[3]
end
GH.GetColor = GetColor

GH.GetMemberName = function(unit, token)
  if token == nil then token = GroupTokenFor(unit) end
  local full, name = FullName(token or unit)
  if full and (token or unit == "player") then GH.ClaimBareName(name, full) end
  return full
end
