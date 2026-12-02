local GH = GroupHighlight
local UI = GH.UI
local L = GH.Loc
local GetOptions = GH.GetOptions
local LAYOUT = UI.LAYOUT
local S = UI.state
local CreateBox, CreateCheckboxRow, CreateSegment = UI.CreateBox, UI.CreateCheckboxRow, UI.CreateSegment

local BAR_H = 26
local GAP = 6
local ENABLED_W = 110
local SEG_W, SEG_H = 246, 18
local SELF_W, TARGET_W = 64, 80

local enabledBox, enabledSwitch, groupBox, segHolder, modeSegment, selfCheck, targetCheck

local function BuildEnabledBox(parent)
  enabledBox = CreateBox(parent, 0, L("bar_enabled"))
  enabledBox:SetHeight(BAR_H)
  enabledBox.Title:ClearAllPoints()
  enabledBox.Title:SetPoint("LEFT", enabledBox, "LEFT", LAYOUT.BOX_INDENT, 0)
  enabledSwitch = UI.FlatSwitch(enabledBox, function(self)
    if not S.syncing then GH.SetOption("Enabled", self:GetChecked() == true) end
  end)
  enabledSwitch:SetPoint("RIGHT", enabledBox, "RIGHT", -LAYOUT.BOX_INDENT, 0)
  enabledBox:EnableMouse(true)
  enabledBox:SetScript("OnMouseUp", function(_, button)
    if button == "LeftButton" then enabledSwitch:Click() end
  end)
  UI.AddTooltip(enabledBox, L("bar_tip_enabled"), L("bar_enabled"))
end

local function BuildGroupBox(parent)
  groupBox = CreateBox(parent, 0, L("bar_group"))
  segHolder = CreateFrame("Frame", nil, groupBox)
  segHolder:SetSize(SEG_W, SEG_H)
  local entries = {}
  for _, mode in ipairs(GH.Modes) do
    entries[#entries + 1] = { key = mode, label = L("mode_" .. mode), tip = L("mode_tip_" .. mode) }
  end
  modeSegment = CreateSegment(segHolder, 0, 0, SEG_W, SEG_H, entries, function(mode)
    if GetOptions() then GH.SetMode(mode) end
  end)
  selfCheck = CreateCheckboxRow(groupBox, 0, 0, SELF_W, L("option_ShowSelf"), L("option_tip_ShowSelf"), function(value)
    GH.SetOption("ShowSelf", value)
  end)
  targetCheck = CreateCheckboxRow(groupBox, 0, 0, TARGET_W, L("option_ShowTarget"), function()
    return L("option_tip_ShowTarget") .. "\n" .. L("target_status", L("target_status_" .. GH.GetNpcPlateStatus()))
  end, function(value)
    GH.SetOption("ShowTarget", value)
  end)
end

function UI.BuildTopBar(parent)
  BuildEnabledBox(parent)
  BuildGroupBox(parent)
end

local function Anchor(frame, point, relative, relativePoint, x, y)
  frame:ClearAllPoints()
  frame:SetPoint(point, relative, relativePoint, x, y)
end

-- Places the bar at (x, y) within width avail; on two lines when it does not fit. Returns the y below it.
function UI.PlaceTopBar(x, y, avail)
  local parent = enabledBox:GetParent()
  local title = groupBox.Title
  local selfRow, targetRow = selfCheck:GetParent(), targetCheck:GetParent()
  local indent = LAYOUT.BOX_INDENT
  local need = ENABLED_W + GAP + indent + title:GetStringWidth() + 10 + SEG_W + 12 + SELF_W + 12 + TARGET_W + indent
  if avail >= need then
    Anchor(enabledBox, "TOPLEFT", parent, "TOPLEFT", x, y)
    enabledBox:SetWidth(ENABLED_W)
    Anchor(groupBox, "TOPLEFT", parent, "TOPLEFT", x + ENABLED_W + GAP, y)
    groupBox:SetSize(avail - ENABLED_W - GAP, BAR_H)
    Anchor(title, "LEFT", groupBox, "LEFT", indent, 0)
    Anchor(segHolder, "LEFT", title, "RIGHT", 10, 0)
    Anchor(targetRow, "RIGHT", groupBox, "RIGHT", -indent, 0)
    Anchor(selfRow, "RIGHT", targetRow, "LEFT", -12, 0)
    return y - BAR_H - LAYOUT.BOX_GAP
  end
  -- Narrow, as in AutomaticRoleCheck: a compact Enabled box, then everything left-aligned on two lines.
  Anchor(enabledBox, "TOPLEFT", parent, "TOPLEFT", x, y)
  enabledBox:SetWidth(ENABLED_W)
  local y2 = y - BAR_H - LAYOUT.BOX_GAP
  local height = BAR_H * 2 - 2
  Anchor(groupBox, "TOPLEFT", parent, "TOPLEFT", x, y2)
  groupBox:SetSize(avail, height)
  Anchor(title, "LEFT", groupBox, "TOPLEFT", indent, -BAR_H / 2)
  Anchor(segHolder, "LEFT", title, "RIGHT", 12, 0)
  Anchor(selfRow, "LEFT", groupBox, "BOTTOMLEFT", indent, BAR_H / 2 - 1)
  Anchor(targetRow, "LEFT", selfRow, "RIGHT", 24, 0)
  return y2 - height - LAYOUT.BOX_GAP
end

function UI.SyncTopBar(options)
  enabledSwitch:SetChecked(options.Enabled ~= false)
  modeSegment.SetSelected(options.Mode)
  selfCheck:SetChecked(options.ShowSelf == true)
  targetCheck:SetChecked(options.ShowTarget == true)
end
