local GH = GroupHighlight
local UI = GH.UI
local GetOptions = GH.GetOptions
local S = UI.state

function UI.BuildCanvas(parent)
  UI.BuildTopBar(parent)
  S.boxes = {
    look = UI.BuildLookBox(parent),
    preview = UI.BuildPreviewBox(parent),
    members = UI.BuildMembersBox(parent),
  }
  return S.boxes
end

function UI.SyncEditor()
  local options = GetOptions()
  if not options or not S.boxes then return end
  S.syncing = true
  -- Boxes whose settings do nothing right now are hidden; Relayout closes the gap.
  local enabled, group = options.Enabled ~= false, options.Mode ~= "off"
  local anyArrow = enabled and (group or options.ShowSelf == true or options.ShowTarget == true)
  S.boxes.look:SetShown(anyArrow)
  S.boxes.preview:SetShown(anyArrow)
  S.boxes.members:SetShown(enabled and (group or options.ShowSelf == true))
  UI.SyncTopBar(options)
  UI.SyncLookBox(options)
  S.syncing = false
  UI.SyncMembersBox(options)
  UI.UpdatePreview()
  UI.Relayout()
end
