local GH = GroupHighlight
local UI = GH.UI
local GetOptions = GH.GetOptions
local LAYOUT = UI.LAYOUT
local S = UI.state
local BOX_GAP = LAYOUT.BOX_GAP

local function Place(box, x, y)
  if not box:IsShown() then return y end
  box:ClearAllPoints()
  box:SetPoint("TOPLEFT", S.content, "TOPLEFT", x, y)
  return y - box:GetHeight() - BOX_GAP
end

local function PlaceBoxes(width)
  local boxes = S.boxes
  local x1 = LAYOUT.OUTER
  local endY
  if width >= LAYOUT.TWO_COLUMNS_FROM then
    local x2 = x1 + LAYOUT.BOX_WIDTH + LAYOUT.COLUMN_GAP
    local top = UI.PlaceTopBar(x1, -LAYOUT.TOP, LAYOUT.BOX_WIDTH * 2 + LAYOUT.COLUMN_GAP)
    local y1 = Place(boxes.look, x1, top)
    local y2 = Place(boxes.members, x2, Place(boxes.preview, x2, top))
    endY = math.min(y1, y2)
  else
    endY = UI.PlaceTopBar(x1, -LAYOUT.TOP, LAYOUT.BOX_WIDTH)
    for _, name in ipairs({ "look", "preview", "members" }) do endY = Place(boxes[name], x1, endY) end
  end
  return -endY - BOX_GAP + LAYOUT.TOP
end

local function FitWindow(contentHeight, stripHeight)
  local window = S.window
  local fit = math.floor(math.min(UIParent:GetHeight(), LAYOUT.HEADER + contentHeight + stripHeight + 1) + 0.5)
  S.fitHeight = fit
  if window.SetResizeBounds then
    window:SetResizeBounds(LAYOUT.ONE_COLUMN, math.min(LAYOUT.MIN_HEIGHT, fit), math.min(LAYOUT.MAX_WIDTH, UIParent:GetWidth()), fit)
  end
  local options = GetOptions()
  if options and options.EditorSize then
    -- No saved height means "fit the content", so the window grows back when hidden boxes return.
    local saved = options.EditorSize[2]
    local want = saved and math.min(saved, fit) or math.min(fit, math.floor(UIParent:GetHeight() * 0.92))
    if math.abs(window:GetHeight() - want) > 0.5 and not window.sizing then window:SetHeight(want) end
  else
    window:SetHeight(math.min(fit, math.floor(UIParent:GetHeight() * 0.92)))
  end
end

function UI.Relayout()
  if not (S.content and S.boxes) then return end
  local stripHeight = UI.FitStrip()
  local width = S.scroll:GetWidth() or LAYOUT.ONE_COLUMN
  local contentHeight = PlaceBoxes(width)
  S.content:SetWidth(width)
  S.content:SetHeight(contentHeight)
  FitWindow(contentHeight, stripHeight)
end
