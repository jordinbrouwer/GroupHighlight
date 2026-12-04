local GH = GroupHighlight
local L = GH.Loc
local UI = GH.UI
local THEME = UI.THEME
local GetOptions = GH.GetOptions

local WINDOW_NAME = "GroupHighlightShapePicker"
local PICKER = {
  MARGIN = 10,
  TITLE = 30,
  FOOTER = 36,
  CONTENT_WIDTH = 220,
}
PICKER.WIDTH = PICKER.CONTENT_WIDTH + PICKER.MARGIN * 2
local picker, controls, current
local state = {}

local function CopyLook(look)
  local copy = {}
  for _, key in ipairs(GH.LOOK_KEYS) do copy[key] = look[key] end
  return copy
end

local function Show()
  controls.Sync(state.look)
  picker:SetHeight(PICKER.TITLE + 10 + controls.frame:GetHeight() + 10 + PICKER.FOOTER)
  if picker:IsShown() then UI.PlaceBesideEditor(picker) end
  current.SetLook(state.look)
end

local function Change(key, value)
  state.look[key] = value
  GH.SetMemberShape(state.name, state.look)
  Show()
end

local function Build()
  picker = CreateFrame("Frame", WINDOW_NAME, UIParent)
  picker:SetFrameStrata("DIALOG")
  picker:SetToplevel(true)
  picker:EnableMouse(true)
  UI.StyleWindow(picker)

  local bar = UI.CreateHeaderBand(picker, PICKER.TITLE - 3)
  local title = bar:CreateFontString(nil, "OVERLAY", "GroupHighlightFontNormal")
  title:SetPoint("LEFT", bar, "LEFT", 12, 0)
  title:SetTextColor(unpack(THEME.TITLE_TEXT))
  title:SetText(L("shape_picker_title"))
  local frame = CreateFrame("Frame", nil, bar)
  frame:SetSize(20, 20)
  frame:SetPoint("RIGHT", bar, "RIGHT", -8, 0)
  local background = frame:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(frame)
  background:SetColorTexture(unpack(THEME.INSET))
  UI.AddBorder(frame, THEME.BORDER)
  local inner = CreateFrame("Frame", nil, frame)
  inner:SetPoint("TOPLEFT", frame, "TOPLEFT", 2, -2)
  inner:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -2, 2)
  current = GH.CreateShapeView(inner, "ARTWORK")

  controls = UI.CreateShapeControls(picker, PICKER.MARGIN, -(PICKER.TITLE + 10), PICKER.CONTENT_WIDTH, Change)
  picker:SetWidth(PICKER.WIDTH)
  local footer = picker:CreateTexture(nil, "ARTWORK")
  footer:SetColorTexture(unpack(THEME.LINE))
  footer:SetPoint("BOTTOMLEFT", picker, "BOTTOMLEFT", PICKER.MARGIN, PICKER.FOOTER)
  footer:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT", -PICKER.MARGIN, PICKER.FOOTER)
  UI.OnePixel(footer, true)
  local cancel = UI.FlatChip(picker, L("picker_cancel"), 80, 22)
  cancel:SetScript("OnClick", function() picker:Hide() end)
  cancel:SetPoint("BOTTOMLEFT", picker, "BOTTOMLEFT", PICKER.MARGIN, 7)
  local okay = UI.FlatChip(picker, L("picker_okay"), 80, 22, "primary")
  okay:SetScript("OnClick", function()
    state.accepted = true
    picker:Hide()
  end)
  okay:SetPoint("BOTTOMRIGHT", picker, "BOTTOMRIGHT", -PICKER.MARGIN, 7)

  picker:SetScript("OnHide", function()
    UI.CloseMenu()
    if not state.accepted and state.name then GH.SetMemberShape(state.name, state.original, true) end
    if GH.RepositionDrawWindow then GH.RepositionDrawWindow() end
    GH.SetPreviewMember(nil)
  end)
  tinsert(UISpecialFrames, WINDOW_NAME)
  UI.CloseOnEscape(picker)
  UI.ApplyOutline(picker)
  picker:Hide()
end

function GH.OpenShapePicker(name, unit)
  local options = GetOptions()
  if not options or not name then return end
  if not picker then Build() end
  GH.CloseColorPicker(true)
  GH.CloseDrawWindow(true)
  if picker:IsShown() then
    state.accepted = true
    picker:Hide()
  end
  local own = options.MemberShapes and options.MemberShapes[name]
  state.name, state.accepted = name, false
  state.original = own and CopyLook(own) or nil
  state.look = CopyLook(own or options)
  current.SetColor(GH.GetColor(unit))
  GH.SetPreviewMember(name, unit)
  Show()
  UI.PlaceBesideEditor(picker)
  picker:Show()
end

function GH.GetShapePickerFrame()
  return picker and picker:IsShown() and picker or nil
end

function GH.RefreshShapePicker()
  if not picker or not picker:IsShown() then return end
  for _, look in ipairs({ state.look, state.original or {} }) do
    if look.Shape == "drawing" and not GH.GetDrawing(look.DrawingId) then
      look.Shape, look.DrawingId = GH.Defaults.Shape, nil
    end
  end
  Show()
end

function GH.RepositionShapePicker()
  if picker and picker:IsShown() then UI.PlaceBesideEditor(picker) end
end

function GH.CloseShapePicker(keep)
  if picker and picker:IsShown() then
    state.accepted = keep or state.accepted
    picker:Hide()
  end
end
