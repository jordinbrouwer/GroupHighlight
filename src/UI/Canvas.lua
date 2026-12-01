local GH = GroupHighlight
local UI = GH.UI
local GetOptions = GH.GetOptions
local S = UI.state

function UI.BuildCanvas(parent)
  S.boxes = {
    who = UI.BuildWhoBox(parent),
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
  UI.SyncWhoBox(options)
  UI.SyncLookBox(options)
  S.syncing = false
  UI.SyncMembersBox(options)
  UI.UpdatePreview()
end
