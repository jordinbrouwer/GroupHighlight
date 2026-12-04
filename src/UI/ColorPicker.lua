local GH = GroupHighlight
local L = GH.Loc
local UI = GH.UI
local S = UI.state
local THEME = UI.THEME
local GetOptions = GH.GetOptions
local RGBToHSV, HSVToRGB, Near, Clamp01 = UI.RGBToHSV, UI.HSVToRGB, UI.Near, UI.Clamp01
local ToHex, FromHex = GH.ToHex, GH.FromHex

local WINDOW_NAME = "GroupHighlightColorPicker"
local CLASS_TOKENS = {
  "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "DEATHKNIGHT", "SHAMAN",
  "MAGE", "WARLOCK", "MONK", "DRUID", "DEMONHUNTER", "EVOKER",
}
local PICKER = {
  MARGIN = 10,
  TITLE = 30,
  FOOTER = 36,
  FIELD_HEIGHT = 64,
  HUE_HEIGHT = 10,
  PRESET = 16,
  PRESET_GAP = 3,
  PRESET_COLUMNS = 13,
}
local picker
local state = { h = 0, s = 0, v = 1, silent = false }
local presetButtons = {}
local controls = {}

local function Apply()
  if not state.name then return end
  local r, g, b = HSVToRGB(state.h, state.s, state.v)
  local cr, cg, cb = UI.GetClassColor(state.unit)
  if Near(r, cr) and Near(g, cg) and Near(b, cb) then
    GH.SetMemberColor(state.name)
  else
    GH.SetMemberColor(state.name, r, g, b)
  end
end

local function UpdateControls(keepHex)
  local r, g, b = HSVToRGB(state.h, state.s, state.v)
  state.silent = true
  controls.hue.Set(state.h)
  state.silent = false
  controls.field.Set(state.h, state.s, state.v)
  controls.new.Color:SetColorTexture(r, g, b)
  if not keepHex then controls.hex:SetText(ToHex(r, g, b)) end
  for _, button in ipairs(presetButtons) do
    local selected = Near(button.r, r) and Near(button.g, g) and Near(button.b, b)
    UI.SetBorderColor(button.Border, selected and THEME.ACCENT or THEME.BORDER)
  end
end

local function SetColor(r, g, b, user, keepHex)
  state.h, state.s, state.v = RGBToHSV(r, g, b)
  UpdateControls(keepHex)
  if user then Apply() end
end

local function CreateField(parent, y)
  local width, height = PICKER.CONTENT_WIDTH, PICKER.FIELD_HEIGHT
  local frame = CreateFrame("Frame", nil, parent)
  frame:SetSize(width, height)
  frame:SetPoint("TOPLEFT", parent, "TOPLEFT", PICKER.MARGIN, y)
  frame:EnableMouse(true)

  local base = frame:CreateTexture(nil, "BACKGROUND")
  base:SetAllPoints(frame)
  base:SetColorTexture(1, 1, 1, 1)
  local shade = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
  shade:SetAllPoints(frame)
  shade:SetColorTexture(1, 1, 1, 1)
  shade:SetGradient("VERTICAL", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 0))
  UI.AddBorder(frame, THEME.BORDER)

  local cursor = CreateFrame("Frame", nil, frame)
  cursor:SetSize(12, 12)
  UI.AddBorder(cursor, { 0, 0, 0, 1 })
  local ring = CreateFrame("Frame", nil, cursor)
  ring:SetPoint("TOPLEFT", cursor, "TOPLEFT", 1, -1)
  ring:SetPoint("BOTTOMRIGHT", cursor, "BOTTOMRIGHT", -1, 1)
  UI.AddBorder(ring, { 1, 1, 1, 1 })

  local field = {}
  function field.Set(h, s, v)
    local r, g, b = HSVToRGB(h, 1, 1)
    base:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 1), CreateColor(r, g, b, 1))
    cursor:ClearAllPoints()
    cursor:SetPoint("CENTER", frame, "TOPLEFT", s * width, -(1 - v) * height)
  end

  local dragging = false
  local function Pick()
    local left, top = frame:GetLeft(), frame:GetTop()
    if not left then return end
    local scale = frame:GetEffectiveScale()
    local cursorX, cursorY = GetCursorPosition()
    local s, v = Clamp01((cursorX / scale - left) / width), 1 - Clamp01((top - cursorY / scale) / height)
    if s == state.s and v == state.v then return end
    state.s, state.v = s, v
    UpdateControls()
    Apply()
  end
  frame:SetScript("OnMouseDown", function(_, button)
    if button ~= "LeftButton" then return end
    dragging = true
    Pick()
  end)
  frame:SetScript("OnMouseUp", function() dragging = false end)
  frame:SetScript("OnHide", function() dragging = false end)
  frame:SetScript("OnUpdate", function()
    if not dragging then return end
    if IsMouseButtonDown("LeftButton") then Pick() else dragging = false end
  end)
  UI.AddTooltip(frame, L("picker_tip_field"), L("picker_name_field"))
  return field
end

local function CreateHueBar(parent, y)
  local width, height = PICKER.CONTENT_WIDTH, PICKER.HUE_HEIGHT
  local slider = CreateFrame("Slider", nil, parent)
  slider:SetPoint("TOPLEFT", parent, "TOPLEFT", PICKER.MARGIN, y)
  slider:SetSize(width, height)
  slider:SetOrientation("HORIZONTAL")
  slider:SetMinMaxValues(0, 360)
  slider:SetValueStep(1)
  if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end

  local segments = 36
  for index = 0, segments - 1 do
    local piece = slider:CreateTexture(nil, "BACKGROUND")
    piece:SetColorTexture(HSVToRGB(index * 360 / segments, 1, 1))
    piece:SetSize(width / segments + 0.5, height)
    piece:SetPoint("LEFT", slider, "LEFT", index * width / segments, 0)
  end
  slider:SetThumbTexture(UI.WHITE)
  local thumb = slider:GetThumbTexture()
  thumb:SetSize(4, height + 4)
  thumb:SetVertexColor(1, 1, 1)

  slider:SetScript("OnValueChanged", function(_, number)
    if state.silent then return end
    state.h = math.floor(number + 0.5)
    UpdateControls()
    Apply()
  end)
  UI.AddTooltip(slider, L("picker_tip_hue"), L("picker_name_hue"))
  local control = {}
  control.Set = function(number) slider:SetValue(number) end
  return control
end

local function CreateHexBox(parent)
  local box = CreateFrame("EditBox", nil, parent)
  box:SetSize(66, 20)
  box:SetFontObject("GroupHighlightFontHighlightSmall")
  box:SetAutoFocus(false)
  box:SetMaxLetters(7)
  box:SetTextInsets(7, 7, 0, 0)
  local background = box:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(box)
  background:SetColorTexture(unpack(THEME.INSET))
  local border = UI.AddBorder(box, THEME.BORDER)
  box:SetScript("OnEditFocusGained", function() UI.SetBorderColor(border, THEME.ACCENT) end)
  box:SetScript("OnEditFocusLost", function(self)
    UI.SetBorderColor(border, THEME.BORDER)
    local r, g, b = FromHex(self:GetText())
    if r then SetColor(r, g, b, true) else UpdateControls() end
  end)
  box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  box:SetScript("OnEscapePressed", function(self)
    self:ClearFocus()
    UpdateControls()
  end)
  box:SetScript("OnTextChanged", function(self, byUser)
    if not byUser then return end
    local r, g, b = FromHex(self:GetText())
    if r then SetColor(r, g, b, true, true) end
  end)
  UI.AddTooltip(box, L("picker_tip_hex"), L("picker_name_hex"))
  return box
end

local function CreatePreset(parent, token, index)
  local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[token]
  if not color then return end
  local column = (index - 1) % PICKER.PRESET_COLUMNS
  local row = math.floor((index - 1) / PICKER.PRESET_COLUMNS)
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(PICKER.PRESET, PICKER.PRESET)
  button:SetPoint("TOPLEFT", parent, "TOPLEFT",
    PICKER.MARGIN + column * (PICKER.PRESET + PICKER.PRESET_GAP),
    parent.PresetTop - row * (PICKER.PRESET + PICKER.PRESET_GAP))
  button.r, button.g, button.b = color.r, color.g, color.b
  button.Fill = button:CreateTexture(nil, "ARTWORK")
  button.Fill:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
  button.Fill:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
  button.Fill:SetColorTexture(color.r, color.g, color.b)
  button.Border = UI.AddBorder(button, THEME.BORDER)
  button:SetScript("OnClick", function() SetColor(button.r, button.g, button.b, true) end)
  local names = LOCALIZED_CLASS_NAMES_MALE or {}
  UI.AddTooltip(button, L("picker_tip_preset"), names[token] or token)
  presetButtons[#presetButtons + 1] = button
end

local function BuildTitleBar()
  local bar = UI.CreateHeaderBand(picker, PICKER.TITLE - 3)
  controls.title = bar:CreateFontString(nil, "OVERLAY", "GroupHighlightFontNormal")
  controls.title:SetPoint("LEFT", bar, "LEFT", 12, 0)
  controls.title:SetTextColor(unpack(THEME.TITLE_TEXT))
  controls.title:SetText(L("picker_title"))

  controls.new = UI.CreateSwatch(bar)
  controls.new:SetPoint("RIGHT", bar, "RIGHT", -8, 0)
  controls.new:EnableMouse(false)
  controls.hex = CreateHexBox(bar)
  controls.hex:SetPoint("RIGHT", controls.new, "LEFT", -6, 0)
end
local function Build()
  local total = 0
  for _, token in ipairs(CLASS_TOKENS) do
    if RAID_CLASS_COLORS and RAID_CLASS_COLORS[token] then total = total + 1 end
  end
  PICKER.PRESET_COLUMNS = math.max(total, 1)
  PICKER.CONTENT_WIDTH = PICKER.PRESET_COLUMNS * PICKER.PRESET + (PICKER.PRESET_COLUMNS - 1) * PICKER.PRESET_GAP
  PICKER.WIDTH = PICKER.CONTENT_WIDTH + PICKER.MARGIN * 2

  picker = CreateFrame("Frame", WINDOW_NAME, UIParent)
  picker:SetSize(PICKER.WIDTH, 300)
  picker:SetFrameStrata("DIALOG")
  picker:SetToplevel(true)
  picker:EnableMouse(true)
  UI.StyleWindow(picker)
  BuildTitleBar()

  local y = -(PICKER.TITLE + 8)
  controls.field = CreateField(picker, y)
  y = y - PICKER.FIELD_HEIGHT - 6
  controls.hue = CreateHueBar(picker, y)
  y = y - PICKER.HUE_HEIGHT - 8

  local band = picker:CreateTexture(nil, "BACKGROUND")
  band:SetColorTexture(1, 1, 1, 0.035)
  band:SetPoint("TOPLEFT", picker, "TOPLEFT", PICKER.MARGIN - 4, y + 3)
  band:SetPoint("TOPRIGHT", picker, "TOPRIGHT", -(PICKER.MARGIN - 4), y + 3)
  band:SetHeight(PICKER.PRESET + 6)

  picker.PresetTop = y
  local index = 0
  for _, token in ipairs(CLASS_TOKENS) do
    if RAID_CLASS_COLORS and RAID_CLASS_COLORS[token] then
      index = index + 1
      CreatePreset(picker, token, index)
    end
  end
  local rows = math.ceil(index / PICKER.PRESET_COLUMNS)
  y = y - rows * (PICKER.PRESET + PICKER.PRESET_GAP) - 2

  picker:SetHeight(-y + PICKER.FOOTER)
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
    local onPick = state.onPick
    state.onPick, state.anchor = nil, nil
    if onPick then
      if state.accepted then onPick(HSVToRGB(state.h, state.s, state.v)) end
      return
    end
    if not state.accepted and state.name then
      local original = state.original
      if original then
        GH.SetMemberColor(state.name, original.r, original.g, original.b)
      else
        GH.SetMemberColor(state.name)
      end
    end
    state.name = nil
    GH.SetPreviewMember(nil)
  end)
  tinsert(UISpecialFrames, WINDOW_NAME)
  UI.CloseOnEscape(picker)
  UI.ApplyOutline(picker)
  picker:Hide()
end

function UI.PlaceBesideEditor(frame)
  local editor = _G.GroupHighlightEditor
  frame:ClearAllPoints()
  if not editor then
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    return
  end
  local members = S.boxes and S.boxes.members
  local lift = 0
  if members and members:GetBottom() and editor:GetBottom() then
    lift = math.max(0, members:GetBottom() - editor:GetBottom())
  end
  lift = math.min(lift, math.max(0, (UIParent:GetTop() or 0) - (editor:GetBottom() or 0) - frame:GetHeight()))
  if (editor:GetRight() or 0) + frame:GetWidth() + 8 > (UIParent:GetRight() or 0) then
    frame:SetPoint("BOTTOMRIGHT", editor, "BOTTOMLEFT", -8, lift)
  else
    frame:SetPoint("BOTTOMLEFT", editor, "BOTTOMRIGHT", 8, lift)
  end
end

function UI.PlaceBeside(frame, anchor)
  frame:ClearAllPoints()
  if (anchor:GetRight() or 0) + frame:GetWidth() + 8 > (UIParent:GetRight() or 0) then
    frame:SetPoint("TOPRIGHT", anchor, "TOPLEFT", -8, 0)
  else
    frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 8, 0)
  end
end

function GH.RepositionColorPicker()
  if picker then
    if state.anchor then UI.PlaceBeside(picker, state.anchor) else UI.PlaceBesideEditor(picker) end
  end
  if GH.RepositionShapePicker then GH.RepositionShapePicker() end
  if GH.RepositionDrawWindow then GH.RepositionDrawWindow() end
end
function GH.OpenColorPicker(name, unit)
  local options = GetOptions()
  if not options or not name then return end
  if not picker then Build() end
  GH.CloseShapePicker(true)
  GH.CloseDrawWindow(true)
  state.onPick, state.anchor = nil, nil
  if picker:IsShown() then
    state.accepted = true
    picker:Hide()
  end
  state.name, state.unit, state.accepted = name, unit, false
  local stored = options.MemberColors and options.MemberColors[name]
  state.original = stored and { r = stored.r, g = stored.g, b = stored.b } or nil
  local r, g, b
  if stored then r, g, b = stored.r, stored.g, stored.b else r, g, b = UI.GetClassColor(unit) end
  GH.SetPreviewMember(name, unit)
  SetColor(r, g, b, false)
  GH.RepositionColorPicker()
  picker:Show()
end

function GH.OpenColorPickerFor(r, g, b, onPick, anchor)
  if not picker then Build() end
  if picker:IsShown() then
    state.accepted = state.onPick == nil
    picker:Hide()
  end
  state.name, state.unit, state.accepted, state.onPick, state.anchor = nil, nil, false, onPick, anchor
  SetColor(r, g, b, false)
  UI.PlaceBeside(picker, anchor)
  picker:Show()
end

function GH.CloseColorPicker(keep)
  if picker and picker:IsShown() then
    state.accepted = (keep and not state.onPick) or state.accepted
    picker:Hide()
  end
end

function GH.CloseColorPickerFor(anchor)
  if picker and picker:IsShown() and state.anchor == anchor then picker:Hide() end
end
