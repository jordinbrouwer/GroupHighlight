local GH = GroupHighlight
local UI = GH.UI
local L = GH.Loc
local LAYOUT, THEME = UI.LAYOUT, UI.THEME
local AddBorder, SetBorderColor, AddTooltip, Tip = UI.AddBorder, UI.SetBorderColor, UI.AddTooltip, UI.Tip
local WHITE = UI.WHITE
local BOX_INDENT, BOX_BOTTOM = LAYOUT.BOX_INDENT, LAYOUT.BOX_BOTTOM

local function AddReset(parent, section)
  local link = CreateFrame("Button", nil, parent)
  link:SetHeight(14)
  link.Icon = link:CreateTexture(nil, "ARTWORK")
  link.Icon:SetSize(9, 9)
  link.Icon:SetPoint("RIGHT", link, "RIGHT", 0, 0)
  link.Icon:SetTexture(GH.Media.Reset)
  link.Text = link:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  link.Text:SetPoint("RIGHT", link.Icon, "LEFT", -3, 0)
  link.Text:SetScale(0.85)
  local armedUntil
  local function Show(text, color)
    link.Text:SetText(text)
    link.Text:SetTextColor(color[1], color[2], color[3], 1)
    link.Icon:SetVertexColor(color[1], color[2], color[3], 1)
    link:SetWidth(text ~= "" and (link.Text:GetStringWidth() * 0.85 + 16) or 16)
  end
  local function Rest()
    armedUntil = nil
    Show("", THEME.GREY)
  end
  Rest()
  local function ShowTip()
    UI.Tip.Show(link, "RIGHT", L("editor_reset"), armedUntil and L("editor_reset_confirm") or L("editor_tip_reset_" .. section))
  end
  link:SetScript("OnEnter", function()
    if not armedUntil then Show("", THEME.ACCENT) end
    ShowTip()
  end)
  link:SetScript("OnLeave", function()
    if not armedUntil then Rest() end
    UI.Tip.Hide(link)
  end)
  link:SetScript("OnClick", function()
    if armedUntil and GetTime() < armedUntil then
      GH.ResetSection(section)
      Rest()
      return
    end
    armedUntil = GetTime() + 3
    Show(L("editor_reset_confirm"), THEME.DANGER)
    if UI.Tip.owner == link then ShowTip() end
    C_Timer.After(3, function()
      if armedUntil and GetTime() >= armedUntil then Rest() end
    end)
  end)
  return link
end

local function CreateBox(parent, width, titleText, resetSection)
  local box = CreateFrame("Frame", nil, parent)
  box:SetWidth(width + BOX_INDENT * 2)
  local background = box:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(box)
  background:SetColorTexture(unpack(THEME.BOX_BG))
  AddBorder(box, THEME.BOX_BORDER)
  box.Title = box:CreateFontString(nil, "OVERLAY", "GroupHighlightFontNormalSmall")
  box.Title:SetPoint("TOPLEFT", box, "TOPLEFT", LAYOUT.BOX_TITLE_X, LAYOUT.BOX_TITLE_Y)
  box.Title:SetTextColor(unpack(THEME.ACCENT))
  box.Title:SetText(titleText)
  if resetSection then
    AddReset(box, resetSection):SetPoint("TOPRIGHT", box, "TOPRIGHT", -5, -2)
  end
  return box
end

local function FinishBox(box, y)
  box:SetHeight(-y + BOX_BOTTOM)
end
local function CreateCheckboxRow(parent, x, y, width, labelText, tooltipText, onClick)
  local row = CreateFrame("Frame", nil, parent)
  row:SetSize(width, LAYOUT.ROW_H)
  row:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  local check = UI.FlatSwitch(row, function(self)
    if not UI.state.syncing then onClick(self:GetChecked() == true) end
  end)
  check:SetPoint("RIGHT", row, "RIGHT", 0, 0)
  local label = row:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  label:SetPoint("LEFT", row, "LEFT", 0, 0)
  label:SetText(labelText)
  row:EnableMouse(true)
  row:SetScript("OnMouseUp", function(_, button)
    if button == "LeftButton" then check:Click() end
  end)
  row:HookScript("OnEnter", function() check.hover = true check:SetChecked(check.checked) end)
  row:HookScript("OnLeave", function() check.hover = false check:SetChecked(check.checked) end)
  AddTooltip(row, tooltipText, labelText)
  return check
end

local function CreateSegment(parent, x, y, width, height, entries, onSelect, labelFont, inline)
  local segment = { buttons = {} }
  local gap = 4
  local buttonWidth = (width - gap * (#entries - 1)) / #entries
  for index, entry in ipairs(entries) do
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(buttonWidth, height)
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x + (index - 1) * (buttonWidth + gap), y)
    button.Background = button:CreateTexture(nil, "BACKGROUND")
    button.Background:SetAllPoints(button)
    button.Border = AddBorder(button, THEME.BORDER)
    button.Label = button:CreateFontString(nil, "OVERLAY", labelFont or "GroupHighlightFontHighlightSmall")
    if entry.icon and inline then
      button.Label:SetPoint("CENTER", button, "CENTER", 14, 0)
      button.Icon = button:CreateTexture(nil, "ARTWORK")
      button.Icon:SetSize(24, 24)
      button.Icon:SetPoint("RIGHT", button.Label, "LEFT", -6, 0)
      button.Icon:SetTexture(entry.icon)
      button.Icon:SetVertexColor(unpack(THEME.ACCENT))
    elseif entry.icon then
      button.Icon = button:CreateTexture(nil, "ARTWORK")
      button.Icon:SetSize(30, 30)
      button.Icon:SetPoint("TOP", button, "TOP", 0, -6)
      button.Icon:SetTexture(entry.icon)
      button.Icon:SetVertexColor(unpack(THEME.ACCENT))
      button.Label:SetPoint("BOTTOM", button, "BOTTOM", 0, 5)
    else
      button.Label:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
    button.Label:SetText(entry.label)
    button.Key = entry.key
    button:SetScript("OnClick", function()
      if not UI.state.syncing then onSelect(entry.key) end
    end)
    button:SetScript("OnEnter", function(self)
      if not self.Selected then self.Background:SetColorTexture(unpack(THEME.BUTTON_HOVER)) SetBorderColor(self.Border, THEME.ACCENT) end
    end)
    button:SetScript("OnLeave", function(self)
      if not self.Selected then self.Background:SetColorTexture(unpack(THEME.BUTTON)) SetBorderColor(self.Border, THEME.BORDER) end
    end)
    AddTooltip(button, entry.tip, entry.title or entry.label)
    button.Background:SetColorTexture(unpack(THEME.BUTTON))
    segment.buttons[index] = button
  end
  function segment.SetShown(shown)
    for _, button in ipairs(segment.buttons) do button:SetShown(shown) end
  end
  function segment.SetSelected(key)
    for _, button in ipairs(segment.buttons) do
      local selected = button.Key == key
      button.Selected = selected
      button.Background:SetColorTexture(unpack(selected and THEME.BUTTON_ON or THEME.BUTTON))
      SetBorderColor(button.Border, selected and THEME.ACCENT or THEME.BORDER)
      if selected then button.Label:SetTextColor(unpack(THEME.ON_TEXT)) else button.Label:SetTextColor(1, 1, 1, 1) end
    end
  end
  return segment
end

local menu, catcher
local function CloseMenu()
  if menu then
    if menu.owner then menu.owner.renaming = nil end
    for _, row in ipairs(menu.rows) do row.Edit:ClearFocus() end
    menu:Hide()
  end
  if catcher then catcher:Hide() end
end

local MENU_ROW = 26
local ACTION_W = 18
local OpenMenu

local function BuildMenu()
  catcher = CreateFrame("Button", nil, UIParent)
  catcher:SetFrameStrata("FULLSCREEN_DIALOG")
  catcher:SetAllPoints(UIParent)
  catcher:RegisterForClicks("AnyUp")
  catcher:SetScript("OnClick", CloseMenu)
  catcher:EnableMouseWheel(true)
  catcher:SetScript("OnMouseWheel", CloseMenu)
  menu = CreateFrame("Frame", nil, UIParent)
  menu:SetFrameStrata("FULLSCREEN_DIALOG")
  menu:SetFrameLevel(catcher:GetFrameLevel() + 10)
  menu:SetClampedToScreen(true)
  menu:EnableMouse(true)
  local background = menu:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(menu)
  background:SetColorTexture(unpack(THEME.TIP_BG))
  AddBorder(menu, THEME.ACCENT)
  menu.rows = {}
end

local function CreateEntryIcon(parent, size)
  local icon = parent:CreateTexture(nil, "ARTWORK")
  icon:SetSize(size, size)
  icon:SetVertexColor(unpack(THEME.ACCENT))
  local holder = CreateFrame("Frame", nil, parent)
  holder:SetAllPoints(icon)
  local view = GH.CreateShapeView(holder, "ARTWORK")
  function icon.SetEntry(entry)
    holder:SetShown(entry.drawing ~= nil)
    icon:SetAlpha(entry.drawing and 0 or 1)
    if entry.drawing then
      view.SetDrawing(entry.drawing)
      view.SetColor(THEME.ACCENT[1], THEME.ACCENT[2], THEME.ACCENT[3])
    else
      icon:SetTexture(entry.icon)
    end
  end
  return icon
end

local function RowAction(row, index)
  local button = row.Actions[index]
  if button then return button end
  button = UI.CreateIconButton(row, 12)
  button:SetPoint("RIGHT", row, "RIGHT", -6 - (index - 1) * ACTION_W, 0)
  button:SetScript("OnClick", function(self)
    local action = self.action
    if action.confirm and not self.armed then
      local token = {}
      self.armed, self.token = true, token
      self.Paint()
      Tip.Show(self, "RIGHT", action.title, L("editor_reset_confirm"))
      C_Timer.After(3, function()
        if self.token == token then self.armed = false self.Paint() end
      end)
      return
    end
    self.armed, self.token = false, nil
    action.onClick()
  end)
  AddTooltip(button, function() return button.armed and L("editor_reset_confirm") or button.action.tip end,
    function() return button.action.title end)
  row.Actions[index] = button
  return button
end

local function CreateRenameBox(row)
  local box = CreateFrame("EditBox", nil, row)
  box:SetPoint("LEFT", row.Icon, "RIGHT", 4, 0)
  box:SetPoint("RIGHT", row, "RIGHT", -6, 0)
  box:SetHeight(MENU_ROW - 6)
  box:SetFontObject("GroupHighlightFontHighlightSmall")
  box:SetAutoFocus(false)
  box:SetMaxLetters(GH.MAX_DRAWING_NAME)
  box:SetTextInsets(4, 4, 0, 0)
  local background = box:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(box)
  background:SetColorTexture(0, 0, 0, 0.6)
  box.Border = AddBorder(box, THEME.ACCENT)
  box:SetScript("OnEnterPressed", function(self)
    local ok, reason = self.entry.onRename(self:GetText())
    if not ok then
      SetBorderColor(self.Border, THEME.DANGER)
      GH.ShowToast(L(reason))
      return
    end
    self.dropdown.renaming = nil
    self:ClearFocus()
    self.dropdown.Refresh()
  end)
  box:SetScript("OnEscapePressed", function(self)
    self.dropdown.renaming = nil
    self:ClearFocus()
    self.dropdown.Refresh()
  end)
  box:SetScript("OnTextChanged", function(self) SetBorderColor(self.Border, THEME.ACCENT) end)
  AddTooltip(box, L("draw_tip_name"))
  return box
end

local function MenuRow(index)
  local row = menu.rows[index]
  if row then return row end
  row = CreateFrame("Button", nil, menu)
  row:SetHeight(MENU_ROW)
  row.Background = row:CreateTexture(nil, "BACKGROUND")
  row.Background:SetAllPoints(row)
  row.Icon = CreateEntryIcon(row, 20)
  row.Icon:SetPoint("LEFT", row, "LEFT", 8, 0)
  row.Label = row:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  row.Label:SetPoint("LEFT", row.Icon, "RIGHT", 8, 0)
  row.Label:SetJustifyH("LEFT")
  row.Label:SetWordWrap(false)
  row.Hint = row:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  row.Hint:SetPoint("RIGHT", row, "RIGHT", -8, 0)
  row.Actions = {}
  row.Edit = CreateRenameBox(row)
  row:SetScript("OnEnter", function(self)
    if self.heading then return end
    if not self.Selected then self.Background:SetColorTexture(unpack(THEME.BUTTON_HOVER)) end
    Tip.Show(self, "RIGHT", self.Label:GetText(), self.tip)
  end)
  row:SetScript("OnLeave", function(self)
    if not self.Selected then self.Background:SetColorTexture(0, 0, 0, 0) end
    Tip.Hide(self)
  end)
  menu.rows[index] = row
  return row
end

OpenMenu = function(dropdown)
  if not menu then BuildMenu() end
  if menu.owner and menu.owner ~= dropdown then menu.owner.renaming = nil end
  menu.owner = dropdown
  for index, entry in ipairs(dropdown.entries) do
    local row = MenuRow(index)
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", menu, "TOPLEFT", 1, -1 - (index - 1) * MENU_ROW)
    row:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -1, -1 - (index - 1) * MENU_ROW)
    row.heading = entry.heading
    row.Icon.SetEntry(entry)
    row.Label:SetText(entry.heading and entry.label:upper() or entry.label)
    row.tip = entry.tip
    row.Selected = entry.key ~= nil and entry.key == dropdown.selected
    row.Background:SetColorTexture(unpack(row.Selected and THEME.BUTTON_ON or { 0, 0, 0, 0 }))
    if row.Selected then
      row.Label:SetTextColor(unpack(THEME.ON_TEXT))
    elseif entry.heading then
      row.Label:SetTextColor(unpack(THEME.MUTED))
    else
      row.Label:SetTextColor(1, 1, 1, 1)
    end
    row.Label:ClearAllPoints()
    row.Label:SetPoint("LEFT", row, "LEFT", entry.heading and 10 or 36, 0)
    row.Label:SetPoint("RIGHT", row, "RIGHT", -8 - #(entry.actions or {}) * ACTION_W, 0)
    row.Hint:SetText(entry.hint or "")
    row.Hint:SetTextColor(unpack(THEME.MUTED))
    row.Hint:SetAlpha(row.Selected and 1 or 0.8)
    local renaming = entry.key ~= nil and dropdown.renaming == entry.key
    for _, button in ipairs(row.Actions) do button:Hide() button.armed, button.token = false, nil end
    for actionIndex, action in ipairs(entry.actions or {}) do
      local button = RowAction(row, actionIndex)
      button.action = action
      button.Icon:SetTexture(action.icon)
      button.Paint()
      button:SetShown(not renaming)
    end
    row.Label:SetShown(not renaming)
    row.Edit:SetShown(renaming)
    row.Edit.entry, row.Edit.dropdown = entry, dropdown
    if renaming and not row.Edit:HasFocus() then
      row.Edit:SetText(entry.label)
      row.Edit:SetFocus()
      row.Edit:HighlightText()
    elseif not renaming then
      row.Edit:ClearFocus()
    end
    row:SetScript("OnClick", function()
      if entry.heading or renaming then return end
      CloseMenu()
      dropdown.onSelect(entry.key)
    end)
    row:Show()
  end
  for index = #dropdown.entries + 1, #menu.rows do
    menu.rows[index].Edit:ClearFocus()
    menu.rows[index]:Hide()
  end
  menu:SetSize(dropdown.menuWidth or dropdown.button:GetWidth(), #dropdown.entries * MENU_ROW + 2)
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", dropdown.button, "BOTTOMLEFT", 0, -2)
  catcher:Show()
  menu:Show()
end

local function CreateDropdown(parent, x, y, width, height, entries, onSelect)
  local dropdown = { entries = entries, onSelect = function(key) if not UI.state.syncing then onSelect(key) end end }
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(width, height)
  button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  button.Background = button:CreateTexture(nil, "BACKGROUND")
  button.Background:SetAllPoints(button)
  button.Background:SetColorTexture(unpack(THEME.BUTTON))
  button.Border = AddBorder(button, THEME.BORDER)
  button.Icon = CreateEntryIcon(button, 24)
  button.Icon:SetPoint("LEFT", button, "LEFT", 8, 0)
  button.Label = button:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  button.Label:SetPoint("LEFT", button.Icon, "RIGHT", 8, 0)
  button.Caret = button:CreateTexture(nil, "ARTWORK")
  button.Caret:SetSize(12, 12)
  button.Caret:SetPoint("RIGHT", button, "RIGHT", -10, 0)
  button.Caret:SetTexture(GH.Media.Chevron1)
  button.Caret:SetVertexColor(unpack(THEME.MUTED))
  button.Label:SetPoint("RIGHT", button.Caret, "LEFT", -6, 0)
  button.Label:SetJustifyH("LEFT")
  button.Label:SetWordWrap(false)
  button:SetScript("OnEnter", function(self) SetBorderColor(self.Border, THEME.ACCENT) end)
  button:SetScript("OnLeave", function(self) SetBorderColor(self.Border, THEME.BORDER) end)
  button:SetScript("OnClick", function()
    if menu and menu:IsShown() then CloseMenu() else OpenMenu(dropdown) end
  end)
  dropdown.button = button
  function dropdown.SetSelected(key)
    dropdown.selected = key
    for _, entry in ipairs(dropdown.entries) do
      if entry.key == key then
        button.Icon.SetEntry(entry)
        button.Label:SetText(entry.label)
      end
    end
  end
  function dropdown.Refresh()
    if menu and menu:IsShown() and menu.owner == dropdown then OpenMenu(dropdown) end
  end
  function dropdown.StartRename(key)
    dropdown.renaming = key
    dropdown.Refresh()
  end
  return dropdown
end

local function CreateSlider(parent, x, y, width, key, minValue, maxValue, labelKey, tipKey, onChange)
  local holder = CreateFrame("Frame", nil, parent)
  holder:SetSize(width, 40)
  holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  local label = holder:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  label:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
  label:SetText(L(labelKey))
  local valueText = holder:CreateFontString(nil, "OVERLAY", "GroupHighlightFontNormalSmall")
  valueText:SetPoint("TOPRIGHT", holder, "TOPRIGHT", 0, 0)
  valueText:SetTextColor(unpack(THEME.ACCENT))

  local slider = CreateFrame("Slider", nil, holder)
  slider:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, -20)
  slider:SetSize(width, 16)
  slider:SetOrientation("HORIZONTAL")
  slider:SetMinMaxValues(minValue, maxValue)
  slider:SetValueStep(1)
  if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end

  local track = slider:CreateTexture(nil, "BACKGROUND")
  track:SetColorTexture(unpack(THEME.TRACK))
  track:SetPoint("LEFT", slider, "LEFT", 0, 0)
  track:SetPoint("RIGHT", slider, "RIGHT", 0, 0)
  track:SetHeight(4)
  local fill = slider:CreateTexture(nil, "ARTWORK")
  fill:SetColorTexture(THEME.ACCENT[1], THEME.ACCENT[2], THEME.ACCENT[3], 0.85)
  fill:SetPoint("LEFT", slider, "LEFT", 0, 0)
  fill:SetHeight(4)
  slider:SetThumbTexture(WHITE)
  local thumb = slider:GetThumbTexture()
  thumb:SetSize(8, 16)
  thumb:SetVertexColor(unpack(THEME.ACCENT))

  local function Show(value)
    valueText:SetText(tostring(value))
    fill:SetWidth(math.max(1, (value - minValue) / (maxValue - minValue) * (width - 8) + 4))
  end
  slider:SetScript("OnValueChanged", function(_, value)
    value = math.floor(value + 0.5)
    Show(value)
    if not UI.state.syncing then onChange(key, value) end
  end)
  holder:EnableMouse(true)
  AddTooltip(holder, L(tipKey), L(labelKey))
  AddTooltip(slider, L(tipKey), L(labelKey), holder)
  slider.Display = Show
  return slider
end

UI.CreateBox, UI.FinishBox, UI.CreateCheckboxRow, UI.CreateSegment, UI.CreateSlider = CreateBox, FinishBox, CreateCheckboxRow, CreateSegment, CreateSlider
UI.CreateDropdown, UI.CloseMenu = CreateDropdown, CloseMenu
