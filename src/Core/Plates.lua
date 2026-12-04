local GH = GroupHighlight
local GetOptions = GH.GetOptions

local pendingCVars = false

local PLAYER_CVARS = { "nameplateShowFriends", "nameplateShowFriendlyPlayers", "nameplateShowAll" }
local NPC_CVARS = { "nameplateShowFriendlyNPCs", "nameplateShowFriendlyNpcs" }

local NO_ARROW_INSTANCES = { party = true, raid = true, scenario = true }
local function InNoArrowInstance()
  local inInstance, kind = IsInInstance()
  return inInstance and NO_ARROW_INSTANCES[kind] or false
end

local function Originals()
  return GroupHighlightCharDB and GroupHighlightCharDB.CVarRestore
end

GH.ApplyFriendlyPlates = function()
  local options, originals = GetOptions(), Originals()
  if not options or not originals or not C_CVar or not C_CVar.GetCVar then return end
  if InCombatLockdown() then
    pendingCVars = true
    return
  end
  pendingCVars = false
  local wanted = {}
  if GH.IsEnabled() and GH.GetMode() ~= "off" and not InNoArrowInstance() then
    for _, name in ipairs(PLAYER_CVARS) do wanted[name] = true end
  end
  local function Apply(name)
    local current = C_CVar.GetCVar(name)
    if current == nil then return end
    if wanted[name] then
      if current ~= "1" then
        if originals[name] == nil then originals[name] = current end
        pcall(C_CVar.SetCVar, name, "1")
      end
    elseif originals[name] ~= nil then
      local ok, done = pcall(C_CVar.SetCVar, name, originals[name])
      if ok and done ~= false then originals[name] = nil end
    end
  end
  for _, name in ipairs(PLAYER_CVARS) do Apply(name) end
  for _, name in ipairs(NPC_CVARS) do Apply(name) end
end
GH.GetNpcPlateStatus = function()
  if not C_CVar or not C_CVar.GetCVar then return "unavailable" end
  for _, name in ipairs(NPC_CVARS) do
    local value = C_CVar.GetCVar(name)
    if value ~= nil then return value == "1" and "on" or "off" end
  end
  return "unavailable"
end

GH.On("ADDON_LOADED", function(addonName)
  if addonName ~= GH.AddonName then return end
  GroupHighlightCharDB = GroupHighlightCharDB or {}
  if type(GroupHighlightCharDB.CVarRestore) ~= "table" then GroupHighlightCharDB.CVarRestore = {} end
  local options = GetOptions()
  if options and type(options.CVarRestore) == "table" then
    for name, value in pairs(options.CVarRestore) do
      if GroupHighlightCharDB.CVarRestore[name] == nil then GroupHighlightCharDB.CVarRestore[name] = value end
    end
  end
  if options then options.CVarRestore = nil end
end)

GH.On("PLAYER_LOGOUT", function()
  local originals = Originals()
  if not originals or not C_CVar or not C_CVar.SetCVar or InCombatLockdown() then return end
  for name, value in pairs(originals) do pcall(C_CVar.SetCVar, name, value) end
end)

GH.On("PLAYER_REGEN_ENABLED", function()
  if pendingCVars then GH.Highlight_Refresh() end
end)
GH.On("ZONE_CHANGED_NEW_AREA", function()
  GH.ApplyFriendlyPlates()
end)
