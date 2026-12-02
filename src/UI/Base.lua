GroupHighlight = GroupHighlight or {}
local UI = {}
GroupHighlight.UI = UI

UI.state = {
  syncing = false,
  window = nil,
  scroll = nil,
  content = nil,
  strip = nil,
  boxes = nil,
  firstMember = nil,
  previewMember = nil,
}

UI.WHITE = "Interface\\Buttons\\WHITE8X8"

UI.THEME = {
  ACCENT = { 1, 0.82, 0, 1 },
  WINDOW = { 0.06, 0.06, 0.07, 0.96 },
  HEADER = { 0.11, 0.11, 0.12, 1 },
  TITLE_TEXT = { 1, 0.82, 0, 1 },
  SUBTITLE_TEXT = { 0.62, 0.62, 0.66, 1 },
  BORDER = { 0.32, 0.32, 0.35, 1 },
  LINE = { 0.25, 0.25, 0.28, 1 },
  INSET = { 0.1, 0.1, 0.11, 1 },
  BOX_BG = { 0.1, 0.1, 0.1, 0.6 },
  BOX_BORDER = { 0.4, 0.4, 0.4, 0.8 },
  BUTTON = { 0.14, 0.14, 0.16, 0.95 },
  BUTTON_HOVER = { 0.24, 0.24, 0.28, 0.98 },
  BUTTON_ON = { 0.26, 0.2, 0.04, 0.95 },
  ON_TEXT = { 1, 0.82, 0, 1 },
  TRACK = { 0.2, 0.2, 0.23, 1 },
  MUTED = { 0.62, 0.62, 0.66, 1 },
  BRIGHT = { 0.95, 0.95, 0.97, 1 },
  GREY = { 0.5, 0.52, 0.58, 1 },
  DANGER = { 1, 0.42, 0.42, 1 },
  TIP_BG = { 0.06, 0.06, 0.07, 0.98 },
  AMBER = { 1, 0.65, 0.1, 1 },
  AMBER_BG = { 0.23, 0.16, 0.03, 1 },
  AMBER_TEXT = { 1, 0.85, 0.6, 1 },
}

UI.LAYOUT = {
  MARGIN = 16,
  COLUMN = 300,
  HEADER = 47,
  ROW_H = 20,
  PREVIEW_HEIGHT = 122,
  FOOTER = 24,
  OUTER = 10,
  TOP = 10,
  COLUMN_GAP = 8,
  MIN_HEIGHT = 220,
  MAX_WIDTH = 760,
  BOX_INDENT = 8,
  BOX_BOTTOM = 6,
  BOX_GAP = 4,
  BOX_HEADER = 22,
  BOX_TITLE_X = 8,
  BOX_TITLE_Y = -6,
  MEMBER_ROWS = 5,
}
local LAYOUT = UI.LAYOUT
LAYOUT.BOX_WIDTH = LAYOUT.COLUMN + LAYOUT.BOX_INDENT * 2
LAYOUT.ONE_COLUMN = LAYOUT.BOX_WIDTH + LAYOUT.OUTER * 2
LAYOUT.TWO_COLUMNS = LAYOUT.BOX_WIDTH * 2 + LAYOUT.COLUMN_GAP + LAYOUT.OUTER * 2
LAYOUT.TWO_COLUMNS_FROM = LAYOUT.TWO_COLUMNS - 12
LAYOUT.MAX_WIDTH = LAYOUT.TWO_COLUMNS

for _, suffix in ipairs({ "Normal", "Highlight", "NormalSmall", "HighlightSmall", "NormalLarge", "NormalHuge", "Disable" }) do
  local template = _G["GameFont" .. suffix]
  if template then
    local font = CreateFont("GroupHighlightFont" .. suffix)
    font:CopyFontObject(template)
  end
end

function UI.OnePixel(line, horizontal)
  line:SetTexelSnappingBias(0)
  line:SetSnapToPixelGrid(false)
  if PixelUtil then
    if horizontal then PixelUtil.SetHeight(line, 1, 1) else PixelUtil.SetWidth(line, 1, 1) end
  else
    if horizontal then line:SetHeight(1) else line:SetWidth(1) end
  end
end

function UI.AddBorder(frame, color, alpha)
  local top, bottom, left, right = frame:CreateTexture(nil, "BORDER"), frame:CreateTexture(nil, "BORDER"),
    frame:CreateTexture(nil, "BORDER"), frame:CreateTexture(nil, "BORDER")
  top:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0);              top:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0);     bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
  left:SetPoint("TOPLEFT", top, "BOTTOMLEFT", 0, 0);            left:SetPoint("BOTTOMLEFT", bottom, "TOPLEFT", 0, 0)
  right:SetPoint("TOPRIGHT", top, "BOTTOMRIGHT", 0, 0);         right:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 0)
  UI.OnePixel(top, true); UI.OnePixel(bottom, true); UI.OnePixel(left, false); UI.OnePixel(right, false)
  local lines = { top, bottom, left, right }
  UI.SetBorderColor(lines, color, alpha)
  return lines
end

function UI.SetBorderColor(lines, color, alpha)
  for _, line in ipairs(lines) do line:SetColorTexture(color[1], color[2], color[3], alpha or color[4] or 1) end
end
function UI.ApplyOutline(frame)
  for _, region in ipairs({ frame:GetRegions() }) do
    if region.GetObjectType and region:GetObjectType() == "FontString" then
      local path, size = region:GetFont()
      if path then region:SetFont(path, size, "OUTLINE") end
    end
  end
  for _, child in ipairs({ frame:GetChildren() }) do UI.ApplyOutline(child) end
end
