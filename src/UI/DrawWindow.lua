local GH = GroupHighlight
local L = GH.Loc
local UI = GH.UI
local THEME = UI.THEME

local WINDOW_NAME = "GroupHighlightDrawWindow"
local DRAW = {
  MARGIN = 10,
  TITLE = 30,
  FOOTER = 36,
  CONTENT_WIDTH = 320,
  SWATCH = 20,
  MAX_ZOOM = 8,
  SIZES_W = 168,
}
DRAW.WIDTH = DRAW.CONTENT_WIDTH + DRAW.MARGIN * 2
DRAW.GRID = DRAW.CONTENT_WIDTH
local PLAYER = GH.DRAWING_PLAYER

local window
local ui = { across = {}, down = {}, colors = {} }
local state = { color = PLAYER, zoom = 1, panX = 0, panY = 0 }
local stroke

local Refresh, RefreshEditor

local function PlayerColor()
  local member = UI.state.previewMember or UI.state.firstMember
  return GH.GetColor(member and member.unit or "player")
end

local HexToRGB, RGBToHex = GH.FromHex, GH.ToHex

local function Select(id)
  local drawing = GH.GetDrawing(id)
  stroke = nil
  state.id = drawing and id or nil
  state.snapshot = drawing and GH.CopyDrawing(drawing) or nil
  state.work = drawing and GH.CopyDrawing(drawing) or nil
  if state.work then GH.CompactDrawing(state.work) end
  state.zoom, state.panX, state.panY = 1, 0, 0
  Refresh()
end

local function CellUnderCursor()
  local work = state.work
  local left, top = ui.board:GetLeft(), ui.board:GetTop()
  if not work or not left or not ui.grid:IsMouseOver() then return nil end
  local x, y = GetCursorPosition()
  local scale = ui.board:GetEffectiveScale()
  local cell = DRAW.GRID * state.zoom / work.Size
  local cx = math.floor((x / scale - left) / cell)
  local cy = math.floor((top - y / scale) / cell)
  if cx >= 0 and cx < work.Size and cy >= 0 and cy < work.Size then return cx, cy end
end

local function EndStroke()
  if not stroke then return end
  stroke = nil
  if state.id and GH.GetDrawing(state.id) then
    GH.CompactDrawing(state.work)
    GH.SaveDrawing(state.id, state.work)
    Refresh()
  end
end

local function PaintCell(x, y)
  if not GH.SetPixel(state.work, x, y, stroke.color) then
    GH.ShowToast(L("draw_colors_full"))
    EndStroke()
    return false
  end
  return true
end

local function PaintToCursor()
  local x, y = CellUnderCursor()
  if not x then
    stroke.x = nil
    return
  end
  if x == stroke.x and y == stroke.y then return end
  local cells = stroke.x and GH.CellsBetween(stroke.x, stroke.y, x, y) or { { x, y } }
  for _, cell in ipairs(cells) do
    if not PaintCell(cell[1], cell[2]) then return end
  end
  stroke.x, stroke.y = x, y
  ui.view.SetDrawing(state.work)
end

local function ShowGridLines(size)
  local board = ui.board
  local cell = DRAW.GRID * state.zoom / size
  local alpha = cell < 8 and 0.04 or 0.07
  for index = 1, 63 do
    local across, down = ui.across[index], ui.down[index]
    if not across then
      across = board:CreateTexture(nil, "OVERLAY")
      across:SetPoint("LEFT", board, "LEFT", 0, 0)
      across:SetPoint("RIGHT", board, "RIGHT", 0, 0)
      UI.OnePixel(across, true)
      down = board:CreateTexture(nil, "OVERLAY")
      down:SetPoint("TOP", board, "TOP", 0, 0)
      down:SetPoint("BOTTOM", board, "BOTTOM", 0, 0)
      UI.OnePixel(down, false)
      ui.across[index], ui.down[index] = across, down
    end
    local shown = index < size
    across:SetShown(shown)
    down:SetShown(shown)
    if shown then
      across:SetColorTexture(1, 1, 1, alpha)
      down:SetColorTexture(1, 1, 1, alpha)
      across:SetPoint("TOP", board, "TOP", 0, -index * cell)
      down:SetPoint("LEFT", board, "LEFT", index * cell, 0)
    end
  end
end

local function ShowZoom()
  local most = DRAW.GRID * (state.zoom - 1)
  state.panX = math.max(0, math.min(most, state.panX))
  state.panY = math.max(0, math.min(most, state.panY))
  ui.board:SetSize(DRAW.GRID * state.zoom, DRAW.GRID * state.zoom)
  ui.board:SetPoint("TOPLEFT", ui.grid, "TOPLEFT", -state.panX, state.panY)
end

local function CursorInGrid()
  local x, y = GetCursorPosition()
  local scale = ui.grid:GetEffectiveScale()
  return x / scale - ui.grid:GetLeft(), ui.grid:GetTop() - y / scale
end

local function Zoom(delta)
  local zoom = math.max(1, math.min(DRAW.MAX_ZOOM, state.zoom + delta))
  if zoom == state.zoom then return end
  local x, y = CursorInGrid()
  state.panX = (state.panX + x) * zoom / state.zoom - x
  state.panY = (state.panY + y) * zoom / state.zoom - y
  state.zoom = zoom
  ShowZoom()
  if state.work then ShowGridLines(state.work.Size) end
end

local function BuildGrid(top)
  local grid = CreateFrame("Frame", nil, window)
  grid:SetSize(DRAW.GRID, DRAW.GRID)
  grid:SetPoint("TOPLEFT", window, "TOPLEFT", DRAW.MARGIN + (DRAW.CONTENT_WIDTH - DRAW.GRID) / 2, top)
  grid:SetClipsChildren(true)
  local background = grid:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(grid)
  background:SetColorTexture(0, 0, 0, 0.35)
  ui.grid = grid
  ui.board = CreateFrame("Frame", nil, grid)
  local edge = CreateFrame("Frame", nil, grid)
  edge:SetAllPoints(grid)
  edge:SetFrameLevel(ui.board:GetFrameLevel() + 5)
  UI.AddBorder(edge, THEME.LINE)
  ui.canvas = CreateFrame("Frame", nil, ui.board)
  ui.canvas:SetAllPoints(ui.board)
  ui.view = GH.CreateShapeView(ui.canvas, "ARTWORK")
  ShowZoom()
  grid:EnableMouse(true)
  grid:EnableMouseWheel(true)
  grid:SetScript("OnMouseWheel", function(_, delta) Zoom(delta) end)
  grid:SetScript("OnMouseDown", function(_, button)
    if not state.work then return end
    UI.Tip.Hide(grid)
    if button == "MiddleButton" then
      local x, y = CursorInGrid()
      ui.pan = { x = x, y = y, panX = state.panX, panY = state.panY }
      return
    end
    if not CellUnderCursor() then return end
    stroke = { color = button ~= "RightButton" and state.color or nil, button = button }
    PaintToCursor()
  end)
  grid:SetScript("OnUpdate", function()
    if ui.pan then
      if not IsMouseButtonDown("MiddleButton") then ui.pan = nil return end
      local x, y = CursorInGrid()
      state.panX, state.panY = ui.pan.panX - (x - ui.pan.x), ui.pan.panY - (y - ui.pan.y)
      ShowZoom()
      return
    end
    if not stroke then return end
    if not IsMouseButtonDown(stroke.button) then EndStroke() return end
    PaintToCursor()
  end)
  grid:SetScript("OnMouseUp", EndStroke)
  UI.AddTooltip(grid, L("draw_tip_grid"), L("draw_name_grid"))
end

local function PaintSwatch(swatch)
  local selected = swatch.color == state.color
  UI.SetBorderColor(swatch.Border, (selected or swatch.hover) and THEME.ACCENT or THEME.BORDER)
end

local function CreateColorSwatch(tip, title)
  local swatch = UI.CreateSwatch(window)
  swatch:SetSize(DRAW.SWATCH, DRAW.SWATCH)
  swatch:SetScript("OnEnter", function(self) self.hover = true PaintSwatch(self) end)
  swatch:SetScript("OnLeave", function(self) self.hover = false PaintSwatch(self) end)
  swatch:SetScript("OnClick", function(self)
    state.color = self.color
    RefreshEditor()
  end)
  UI.AddTooltip(swatch, tip, title)
  return swatch
end

local function ColorSwatch(index)
  ui.colors[index] = ui.colors[index] or CreateColorSwatch(L("draw_tip_color"), L("draw_color"))
  return ui.colors[index]
end

local function BuildColors(y)
  ui.colorsTop = y
  ui.player = CreateColorSwatch(L("draw_tip_player_color"), L("draw_player_color"))
  ui.player.color = PLAYER
  ui.player:SetPoint("TOPLEFT", window, "TOPLEFT", DRAW.MARGIN, y)
  ui.player.Color:ClearAllPoints()
  ui.player.Color:SetPoint("TOPLEFT", ui.player, "TOPLEFT", 3, -3)
  ui.player.Color:SetPoint("BOTTOMRIGHT", ui.player, "BOTTOM", 0, 3)
  local white = ui.player:CreateTexture(nil, "ARTWORK")
  white:SetPoint("TOPLEFT", ui.player, "TOP", 0, -3)
  white:SetPoint("BOTTOMRIGHT", ui.player, "BOTTOMRIGHT", -3, 3)
  white:SetColorTexture(1, 1, 1, 1)
  ui.more = UI.FlatChip(window, "+", DRAW.SWATCH, DRAW.SWATCH, nil, L("draw_tip_more_colors"))
  ui.more:SetScript("OnClick", function()
    local r, g, b = 1, 1, 1
    if state.color ~= PLAYER then r, g, b = HexToRGB(state.color) end
    GH.OpenColorPickerFor(r, g, b, function(red, green, blue)
      state.color = RGBToHex(red, green, blue)
      RefreshEditor()
    end, window)
  end)
end

local function RefreshColors()
  ui.player.Color:SetColorTexture(PlayerColor())
  PaintSwatch(ui.player)
  local colors, seen = {}, {}
  local function Add(color)
    if color and not seen[color] then seen[color] = true colors[#colors + 1] = color end
  end
  for _, color in ipairs(state.work and state.work.Colors or {}) do Add(color) end
  Add(state.color ~= PLAYER and state.color or nil)
  local step = DRAW.SWATCH + 4
  local perRow = math.floor((DRAW.CONTENT_WIDTH + 4) / step)
  local function Place(frame, slot)
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", window, "TOPLEFT", DRAW.MARGIN + (slot % perRow) * step, ui.colorsTop - math.floor(slot / perRow) * step)
  end
  for index, color in ipairs(colors) do
    local swatch = ColorSwatch(index)
    swatch.color = color
    swatch.Color:SetColorTexture(HexToRGB(color))
    Place(swatch, index)
    PaintSwatch(swatch)
    swatch:Show()
  end
  for index = #colors + 1, #ui.colors do ui.colors[index]:Hide() end
  Place(ui.more, #colors + 1)
  local rows = math.floor((#colors + 1) / perRow) + 1
  window:SetHeight(-ui.colorsTop + rows * step + 6 + DRAW.FOOTER)
end

local function ChooseSize(size)
  local work = state.work
  if not work or size == work.Size then RefreshEditor() return end
  GH.ResampleDrawing(work, size)
  GH.SaveDrawing(state.id, work)
  Refresh()
end

RefreshEditor = function()
  if not window then return end
  local work = state.work
  ui.canvas:SetShown(work ~= nil)
  ShowZoom()
  if work then
    ui.view.SetDrawing(work)
    ui.view.SetColor(PlayerColor())
    ShowGridLines(work.Size)
  else
    ShowGridLines(1)
  end
  ui.sizes.SetSelected(work and work.Size)
  RefreshColors()
end

Refresh = function()
  local drawing = state.id and GH.GetDrawing(state.id)
  ui.title:SetText(drawing and L("draw_title") .. ": " .. drawing.Name or L("draw_title"))
  RefreshEditor()
end

local function Place()
  local picker = GH.GetShapePickerFrame and GH.GetShapePickerFrame()
  if picker then UI.PlaceBeside(window, picker) else UI.PlaceBesideEditor(window) end
end

local function Build()
  window = CreateFrame("Frame", WINDOW_NAME, UIParent)
  window:SetWidth(DRAW.WIDTH)
  window:SetFrameStrata("DIALOG")
  window:SetToplevel(true)
  window:SetClampedToScreen(true)
  window:EnableMouse(true)
  UI.StyleWindow(window)

  local bar = UI.CreateHeaderBand(window, DRAW.TITLE - 3)
  local close = UI.CreateCloseButton(bar, function() window:Hide() end)
  close:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
  ui.title = bar:CreateFontString(nil, "OVERLAY", "GroupHighlightFontNormal")
  ui.title:SetPoint("LEFT", bar, "LEFT", 12, 0)
  ui.title:SetPoint("RIGHT", close, "LEFT", -6, 0)
  ui.title:SetJustifyH("LEFT")
  ui.title:SetWordWrap(false)
  ui.title:SetTextColor(unpack(THEME.TITLE_TEXT))

  local y = -(DRAW.TITLE + 10)
  local sizesLabel = window:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  sizesLabel:SetPoint("TOPLEFT", window, "TOPLEFT", DRAW.MARGIN, y - 5)
  sizesLabel:SetText(L("draw_pixels"))
  local sizes = {}
  for _, size in ipairs(GH.DRAWING_SIZES) do
    sizes[#sizes + 1] = { key = size, label = tostring(size), title = L("draw_pixels"), tip = L("draw_tip_pixels"):format(size, size) }
  end
  ui.sizes = UI.CreateSegment(window, DRAW.MARGIN + DRAW.CONTENT_WIDTH - DRAW.SIZES_W, y, DRAW.SIZES_W, 22, sizes, ChooseSize)
  y = y - 22 - 8

  BuildGrid(y)
  y = y - DRAW.GRID - 8
  BuildColors(y)

  local footer = window:CreateTexture(nil, "ARTWORK")
  footer:SetColorTexture(unpack(THEME.LINE))
  footer:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", DRAW.MARGIN, DRAW.FOOTER)
  footer:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -DRAW.MARGIN, DRAW.FOOTER)
  UI.OnePixel(footer, true)
  local cancel = UI.FlatChip(window, L("picker_cancel"), 80, 22)
  cancel:SetScript("OnClick", function() window:Hide() end)
  cancel:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", DRAW.MARGIN, 7)
  local okay = UI.FlatChip(window, L("picker_okay"), 80, 22, "primary")
  okay:SetScript("OnClick", function()
    state.accepted = true
    window:Hide()
  end)
  okay:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -DRAW.MARGIN, 7)

  window:SetScript("OnHide", function()
    stroke, ui.pan = nil, nil
    GH.CloseColorPickerFor(window)
    if not state.accepted and state.id and state.snapshot and GH.GetDrawing(state.id) then
      if state.isNew then GH.DeleteDrawing(state.id) else GH.SaveDrawing(state.id, state.snapshot) end
    end
  end)
  tinsert(UISpecialFrames, WINDOW_NAME)
  UI.CloseOnEscape(window)
  UI.ApplyOutline(window)
  window:Hide()
end

function GH.OpenDrawWindow(id, isNew)
  if not GH.GetDrawing(id) then return end
  if not window then Build() end
  GH.CloseColorPicker(true)
  if window:IsShown() then
    state.accepted = true
    window:Hide()
  end
  state.accepted, state.isNew = false, isNew
  Select(id)
  Place()
  window:Show()
end

function GH.CloseDrawWindow(keep)
  if window and window:IsShown() then
    state.accepted = keep or state.accepted
    window:Hide()
  end
end

function GH.RefreshDrawWindow()
  if not window or not window:IsShown() then return end
  if not GH.GetDrawing(state.id) then window:Hide() return end
  if not stroke then Refresh() end
end

function GH.RepositionDrawWindow()
  if window and window:IsShown() then Place() end
end
