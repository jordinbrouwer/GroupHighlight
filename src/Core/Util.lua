local GH = GroupHighlight

GH.IsSecret = function(value)
  return issecretvalue ~= nil and issecretvalue(value)
end

GH.Safe = function(fn, ...)
  local ok, value = pcall(fn, ...)
  if ok and not GH.IsSecret(value) then return value end
end

GH.IsTrue = function(fn, ...)
  return GH.Safe(fn, ...) == true
end

-- In a raid, "your group" is your own subgroup; UnitInParty is true for the whole raid there.
GH.InMyGroup = function(unit)
  if not (IsInRaid and IsInRaid()) then return GH.IsTrue(UnitInParty, unit) end
  if UnitInSubgroup then return GH.IsTrue(UnitInSubgroup, unit) end
  local mine, theirs = GH.Safe(UnitInRaid, "player"), GH.Safe(UnitInRaid, unit)
  if not mine or not theirs then return false end
  return select(3, GetRaidRosterInfo(mine)) == select(3, GetRaidRosterInfo(theirs))
end

-- Names are stored as "First-Last"; the game shows them with a space ("Vireny Qt").
GH.ShowName = function(name)
  return (name:gsub("%-", " "))
end

GH.ToHex = function(r, g, b)
  return ("%02X%02X%02X"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

GH.FromHex = function(text)
  local hex = (text or ""):gsub("#", "")
  if #hex ~= 6 or hex:find("%X") then return end
  return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end
