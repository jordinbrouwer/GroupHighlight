local GH = GroupHighlight
local UI = GH.UI
local L = GH.Loc
local LAYOUT = UI.LAYOUT
local S = UI.state

local AMBER, BACKGROUND, TEXT_COLOR = UI.THEME.AMBER, UI.THEME.AMBER_BG, UI.THEME.AMBER_TEXT

function UI.BuildWarningStrip(window)
  local strip = CreateFrame("Frame", nil, window)
  strip:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", 1, 1)
  strip:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -1, 1)
  strip:SetHeight(LAYOUT.FOOTER)
  local background = strip:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(strip)
  background:SetColorTexture(unpack(BACKGROUND))
  local line = strip:CreateTexture(nil, "ARTWORK")
  line:SetColorTexture(unpack(AMBER))
  line:SetPoint("TOPLEFT", strip, "TOPLEFT", 0, 0)
  line:SetPoint("TOPRIGHT", strip, "TOPRIGHT", 0, 0)
  UI.OnePixel(line, true)
  local text = strip:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  text:SetPoint("LEFT", strip, "LEFT", 10, 0)
  text:SetPoint("RIGHT", strip, "RIGHT", -24, 0)
  text:SetJustifyH("LEFT")
  text:SetTextColor(unpack(TEXT_COLOR))
  text:SetText(L("instance_banner"))
  strip.Text = text
  S.strip = strip
  return strip
end

function UI.FitStrip()
  local strip = S.strip
  local height = math.max(LAYOUT.FOOTER, math.ceil(strip.Text:GetStringHeight()) + 12)
  if math.abs(strip:GetHeight() - height) > 0.5 then strip:SetHeight(height) end
  return height
end
