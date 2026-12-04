local GH = GroupHighlight
local UI = GH.UI
local L = GH.Loc
local LAYOUT = UI.LAYOUT
local CreateBox, FinishBox = UI.CreateBox, UI.FinishBox
local CreateCheckboxRow, CreateSegment, CreateDropdown, CreateSlider = UI.CreateCheckboxRow, UI.CreateSegment, UI.CreateDropdown, UI.CreateSlider
local BOX_INDENT, BOX_HEADER = LAYOUT.BOX_INDENT, LAYOUT.BOX_HEADER

local shapeControls

local SEGMENT_W = 98
local DROPDOWN_H = 38
local DRAW_W = 64
local DRAWING_KEY = "drawing:"

function UI.CreateShapeControls(parent, x, y, width, onChange)
  local area = CreateFrame("Frame", nil, parent)
  area:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
  area:SetWidth(width)
  local shapeEntries = {}
  for _, shape in ipairs(GH.Shapes) do
    local key = shape.key
    if key ~= "drawing" then
      shapeEntries[#shapeEntries + 1] = {
        key = key, label = L("shape_" .. key), tip = L("shape_tip_" .. key),
        hint = key == "chevron" and L("shape_hint_chevron") or nil,
        icon = GH.StyleTextures[key == "chevron" and "chevron2_fade" or key .. (shape.outline and "_outline" or "_filled")],
      }
    end
  end
  local controls = { frame = area }
  local function UseDrawing(id)
    onChange("DrawingId", id)
    onChange("Shape", "drawing")
  end
  local dropdown = CreateDropdown(area, 0, 0, width, DROPDOWN_H, shapeEntries, function(key)
    if key == "new" then
      local id = GH.NewDrawing(GH.FreeDrawingName(L("drawing_default_name")), 32)
      UseDrawing(id)
      GH.OpenDrawWindow(id, true)
    elseif key:sub(1, #DRAWING_KEY) == DRAWING_KEY then
      UseDrawing(tonumber(key:sub(#DRAWING_KEY + 1)))
    else
      onChange("Shape", key)
    end
  end)
  dropdown.menuWidth = width
  local function DrawingEntry(id)
    local drawing = GH.GetDrawing(id)
    return {
      key = DRAWING_KEY .. id, label = drawing.Name, drawing = drawing, tip = L("drawing_tip_choose"),
      onRename = function(text) return GH.RenameDrawing(id, text) end,
      actions = {
        { icon = GH.Media.Bin, title = L("draw_delete"), tip = L("draw_tip_delete"), confirm = true,
          onClick = function() GH.DeleteDrawing(id) end },
        { icon = GH.Media.Copy, title = L("draw_copy"), tip = L("draw_tip_copy"), onClick = function()
          local copy = GH.DuplicateDrawing(id, GH.CopyName(drawing.Name))
          if copy then dropdown.StartRename(DRAWING_KEY .. copy) end
        end },
        { icon = GH.Media.Pencil, title = L("draw_rename"), tip = L("draw_tip_rename"),
          onClick = function() dropdown.StartRename(DRAWING_KEY .. id) end },
      },
    }
  end
  local rowY = -DROPDOWN_H - 8
  local drawButton = UI.FlatChip(area, L("drawing_open"), DRAW_W, DROPDOWN_H, nil, L("drawing_tip_open"))
  drawButton:SetScript("OnClick", function()
    GH.OpenDrawWindow(controls.look.DrawingId)
  end)
  drawButton:SetPoint("TOPLEFT", area, "TOPLEFT", width - DRAW_W, 0)
  local filledCheck = CreateCheckboxRow(area, 0, rowY, width, L("option_Filled"), L("option_tip_Filled"), function(value)
    onChange("Filled", value)
  end)
  local countRow = CreateFrame("Frame", nil, area)
  countRow:SetSize(width - SEGMENT_W - 8, LAYOUT.ROW_H)
  countRow:SetPoint("TOPLEFT", area, "TOPLEFT", 0, rowY)
  local countLabel = countRow:CreateFontString(nil, "OVERLAY", "GroupHighlightFontHighlightSmall")
  countLabel:SetPoint("LEFT", countRow, "LEFT", 0, 0)
  countLabel:SetText(L("option_ChevronCount"))
  countRow:EnableMouse(true)
  UI.AddTooltip(countRow, L("option_tip_ChevronCount"), L("option_ChevronCount"))
  local countSegment = CreateSegment(area, width - SEGMENT_W, rowY + 1, SEGMENT_W, 22, {
    { key = 1, label = "1", title = L("shape_chevron"), tip = L("chevron_count_1") },
    { key = 2, label = "2", title = L("shape_chevron"), tip = L("chevron_count_2") },
    { key = 3, label = "3", title = L("shape_chevron"), tip = L("chevron_count_3") },
  }, function(count) onChange("ChevronCount", count) end)
  local fadeCheck = CreateCheckboxRow(area, 0, rowY - LAYOUT.ROW_H - 6, width, L("option_ChevronFade"), L("option_tip_ChevronFade"), function(value)
    onChange("ChevronFade", value)
  end)
  local options = CreateFrame("Frame", nil, area)
  options:SetSize(width, 1)
  local sizeSlider = CreateSlider(area, 0, 0, width, "ArrowSize", 16, 96, "editor_size", "editor_tip_size", onChange)
  sizeSlider:GetParent():ClearAllPoints()
  sizeSlider:GetParent():SetPoint("TOPLEFT", options, "BOTTOMLEFT", 0, -8)
  local liftSlider = CreateSlider(area, 0, 0, width, "Lift", 1, 50, "editor_lift", "editor_tip_lift", onChange)
  liftSlider:GetParent():ClearAllPoints()
  liftSlider:GetParent():SetPoint("TOPLEFT", sizeSlider:GetParent(), "TOPLEFT", 0, -44)
  function controls.Sync(look)
    local wasSyncing = UI.state.syncing
    UI.state.syncing = true
    controls.look = look
    local entries = {}
    for _, entry in ipairs(shapeEntries) do entries[#entries + 1] = entry end
    entries[#entries + 1] = { heading = true, label = L("drawing_heading") }
    for _, id in ipairs(GH.GetDrawingIds()) do entries[#entries + 1] = DrawingEntry(id) end
    entries[#entries + 1] = { key = "new", label = L("drawing_new"), tip = L("drawing_tip_new") }
    dropdown.entries = entries
    local isDrawing = look.Shape == "drawing" and GH.GetDrawing(look.DrawingId) ~= nil
    dropdown.SetSelected(isDrawing and DRAWING_KEY .. look.DrawingId or look.Shape)
    dropdown.Refresh()
    dropdown.button:SetWidth(isDrawing and width - DRAW_W - 6 or width)
    drawButton:SetShown(isDrawing)
    countSegment.SetSelected(look.ChevronCount)
    local isChevron = look.Shape == "chevron"
    countRow:SetShown(isChevron)
    countSegment.SetShown(isChevron)
    fadeCheck:GetParent():SetShown(isChevron)
    local info = GH.ShapeInfo[look.Shape]
    filledCheck:GetParent():SetShown(info and info.outline or false)
    filledCheck:SetChecked(look.Filled ~= false)
    fadeCheck:SetChecked(look.ChevronFade ~= false)
    sizeSlider:SetValue(look.ArrowSize or 32)
    sizeSlider.Display(look.ArrowSize or 32)
    liftSlider:SetValue(look.Lift or 1)
    liftSlider.Display(look.Lift or 1)
    local optionsH = isDrawing and DROPDOWN_H or -rowY + LAYOUT.ROW_H + (isChevron and LAYOUT.ROW_H + 6 or 0)
    options:SetPoint("TOPLEFT", area, "TOPLEFT", 0, -optionsH + 1)
    area:SetHeight(optionsH + 8 + 44 + 40)
    UI.state.syncing = wasSyncing
  end
  return controls
end

local lookBox

function UI.BuildLookBox(parent)
  lookBox = CreateBox(parent, LAYOUT.COLUMN, L("editor_section_look"), "look")
  shapeControls = UI.CreateShapeControls(lookBox, BOX_INDENT, -BOX_HEADER, LAYOUT.COLUMN, GH.SetOption)
  shapeControls.Sync(GH.Defaults)
  FinishBox(lookBox, -(BOX_HEADER + shapeControls.frame:GetHeight()))
  return lookBox
end

function UI.SyncLookBox(options)
  shapeControls.Sync(options)
  FinishBox(lookBox, -(BOX_HEADER + shapeControls.frame:GetHeight()))
end
