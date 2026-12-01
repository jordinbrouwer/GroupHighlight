GroupHighlight = GroupHighlight or {}
local GH = GroupHighlight
GH.AddonName = ...

local MEDIA_DIR = "Interface\\AddOns\\" .. GH.AddonName .. "\\Media\\"
GH.Media = {
  Logo = MEDIA_DIR .. "Logo",
  Reset = MEDIA_DIR .. "Reset",
  Grip = MEDIA_DIR .. "Grip",
  Arrow = MEDIA_DIR .. "Arrow",
  Outline = MEDIA_DIR .. "Outline",
  Chevron1 = MEDIA_DIR .. "Chevron1",
  Chevron2Fade = MEDIA_DIR .. "Chevron2Fade",
  Chevron2Solid = MEDIA_DIR .. "Chevron2Solid",
  Chevron3Fade = MEDIA_DIR .. "Chevron3Fade",
  Chevron3Solid = MEDIA_DIR .. "Chevron3Solid",
  Diamond = MEDIA_DIR .. "Diamond",
  DiamondOutline = MEDIA_DIR .. "DiamondOutline",
  Circle = MEDIA_DIR .. "Circle",
  Ring = MEDIA_DIR .. "Ring",
  Star = MEDIA_DIR .. "Star",
  StarOutline = MEDIA_DIR .. "StarOutline",
  Pin = MEDIA_DIR .. "Pin",
  PinHole = MEDIA_DIR .. "PinHole",
  Shield = MEDIA_DIR .. "Shield",
  ShieldOutline = MEDIA_DIR .. "ShieldOutline",
  Sword = MEDIA_DIR .. "Sword",
  SwordOutline = MEDIA_DIR .. "SwordOutline",
  Plus = MEDIA_DIR .. "Plus",
  PlusOutline = MEDIA_DIR .. "PlusOutline",
  Pencil = MEDIA_DIR .. "Pencil",
  Copy = MEDIA_DIR .. "Copy",
  Bin = MEDIA_DIR .. "Bin",
}

GH.GetOptions = function()
  return GroupHighlightDB
end

local handlers = {}
local eventFrame = CreateFrame("Frame")
eventFrame:SetScript("OnEvent", function(_, event, ...)
  for _, handler in ipairs(handlers[event]) do handler(...) end
end)

GH.On = function(event, handler)
  if not handlers[event] then
    handlers[event] = {}
    eventFrame:RegisterEvent(event)
  end
  table.insert(handlers[event], handler)
end
