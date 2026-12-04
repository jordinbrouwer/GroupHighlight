local GH = GroupHighlight
local GetOptions = GH.GetOptions
local Safe, IsTrue, GetMode = GH.Safe, GH.IsTrue, GH.GetMode
local GetColor, DEFAULT_COLOR = GH.GetColor, GH.DEFAULT_COLOR

local MEDIA = GH.Media
local TEXTURES = {
  triangle_filled = MEDIA.Arrow,
  triangle_outline = MEDIA.Outline,
  chevron1 = MEDIA.Chevron1,
  chevron2_fade = MEDIA.Chevron2Fade,
  chevron2_solid = MEDIA.Chevron2Solid,
  chevron3_fade = MEDIA.Chevron3Fade,
  chevron3_solid = MEDIA.Chevron3Solid,
  diamond_filled = MEDIA.Diamond,
  diamond_outline = MEDIA.DiamondOutline,
  circle_filled = MEDIA.Circle,
  circle_outline = MEDIA.Ring,
  star_filled = MEDIA.Star,
  star_outline = MEDIA.StarOutline,
  pin_filled = MEDIA.Pin,
  pin_outline = MEDIA.PinHole,
  shield_filled = MEDIA.Shield,
  shield_outline = MEDIA.ShieldOutline,
  sword_filled = MEDIA.Sword,
  sword_outline = MEDIA.SwordOutline,
  plus_filled = MEDIA.Plus,
  plus_outline = MEDIA.PlusOutline,
  drawing_filled = MEDIA.Pencil,
}
GH.StyleTextures = TEXTURES
GH.Shapes = {
  { key = "triangle", outline = true },
  { key = "chevron" },
  { key = "diamond", outline = true },
  { key = "circle", outline = true },
  { key = "star", outline = true },
  { key = "pin", outline = true },
  { key = "shield", outline = true },
  { key = "sword", outline = true },
  { key = "plus", outline = true },
  { key = "drawing" },
}
GH.ShapeInfo = {}
for _, shape in ipairs(GH.Shapes) do GH.ShapeInfo[shape.key] = shape end

local function TextureFor(look)
  local shape = GH.ShapeInfo[look.Shape] and look.Shape or "triangle"
  if shape == "chevron" then
    local count = look.ChevronCount
    if count == 1 then return TEXTURES.chevron1 end
    return TEXTURES[(count == 3 and "chevron3" or "chevron2") .. (look.ChevronFade == false and "_solid" or "_fade")]
  end
  local outline = GH.ShapeInfo[shape].outline and look.Filled == false
  return TEXTURES[shape .. (outline and "_outline" or "_filled")]
end
GH.GetLookTexture = TextureFor

local HexColor = GH.FromHex

GH.CreateShapeView = function(frame, layer)
  local view = { stripes = {} }
  local texture = frame:CreateTexture(nil, layer)
  texture:SetAllPoints(frame)
  local r, g, b = 1, 1, 1
  local shownRuns, size = 0, 1
  local function Layout()
    local cell = frame:GetWidth() / size
    for index = 1, shownRuns do
      local stripe = view.stripes[index]
      stripe:SetPoint("TOPLEFT", frame, "TOPLEFT", stripe.x * cell, -stripe.y * cell)
      stripe:SetSize(stripe.length * cell, cell)
    end
  end
  frame:HookScript("OnSizeChanged", Layout)
  local function ShowTexture(path)
    texture:Show()
    if view.path ~= path then
      view.path = path
      texture:SetTexture(path)
    end
  end
  function view.SetDrawing(drawing)
    if drawing then texture:Hide() end
    if drawing == view.drawing and (not drawing or GH.SameDrawingState(view.state, drawing)) then return end
    view.drawing, view.state = drawing, drawing and GH.DrawingState(drawing)
    local runs = drawing and GH.DrawingRuns(drawing) or {}
    size = drawing and drawing.Size or 1
    for index, run in ipairs(runs) do
      local stripe = view.stripes[index]
      if not stripe then
        stripe = frame:CreateTexture(nil, layer)
        stripe:SetSnapToPixelGrid(false)
        stripe:SetTexelSnappingBias(0)
        view.stripes[index] = stripe
      end
      stripe.x, stripe.y, stripe.length = run[1], run[2], run[3]
      stripe.player = run[4] == GH.DRAWING_PLAYER
      if stripe.player then stripe:SetColorTexture(r, g, b, 1) else stripe:SetColorTexture(HexColor(run[4])) end
      stripe:Show()
    end
    for index = #runs + 1, #view.stripes do view.stripes[index]:Hide() end
    shownRuns = #runs
    Layout()
  end
  function view.SetLook(look)
    local drawing = look.Shape == "drawing" and GH.GetDrawing(look.DrawingId)
    view.SetDrawing(drawing or nil)
    if not drawing then ShowTexture(TextureFor(look)) end
  end
  function view.SetColor(red, green, blue)
    if red == r and green == g and blue == b and view.colored == view.state then return end
    r, g, b = red, green, blue
    view.colored = view.state
    texture:SetVertexColor(r, g, b)
    for index = 1, shownRuns do
      local stripe = view.stripes[index]
      if stripe.player then stripe:SetColorTexture(r, g, b, 1) end
    end
  end
  return view
end

GH.GetMemberLook = function(name)
  local options = GetOptions()
  if not options then return nil end
  return name and options.MemberShapes and options.MemberShapes[name] or options
end

GH.GetShownLook = function(name)
  return GH.GetMemberLook(name) or GH.Defaults
end

GH.GetMemberSize = function(name)
  local look = GH.GetMemberLook(name)
  return look and look.ArrowSize or 32, look and look.Lift or 1
end

local SELF_BASE_HEIGHT = 2400

local arrows = {}
local pool = {}
local selfArrow

local function ShouldHighlight(unit)
  local options = GetOptions()
  if not unit or not GH.IsEnabled() then return false end
  if options and options.ShowTarget and IsTrue(UnitIsUnit, unit, "target") then return true end
  if GetMode() == "off" then return false end
  if not IsTrue(UnitIsPlayer, unit) then return false end
  if IsTrue(UnitIsUnit, unit, "player") then return false end
  if GH.InMyGroup(unit) then return true end
  return GetMode() == "raid" and Safe(UnitInRaid, unit) ~= nil
end

local function CreateArrow(parent)
  local frame = CreateFrame("Frame", nil, parent)
  if frame.SetIgnoreParentAlpha then frame:SetIgnoreParentAlpha(true) end
  frame.View = GH.CreateShapeView(frame, "OVERLAY")
  return frame
end

local function ApplyLook(frame, unit, token)
  local name = GH.GetMemberName(unit, token)
  frame.View.SetLook(GH.GetShownLook(name))
  local size, lift = GH.GetMemberSize(name)
  frame:SetSize(size, size)
  return lift
end

local function AcquireArrow(plate)
  local arrow = tremove(pool) or CreateArrow(plate)
  arrow:SetParent(plate)
  arrow:Show()
  return arrow
end

local function ReleaseArrow(plate)
  local arrow = arrows[plate]
  if not arrow then return end
  arrow:Hide()
  arrow:SetParent(nil)
  arrows[plate] = nil
  tinsert(pool, arrow)
end

local function UpdatePlate(plate, unit)
  if not plate or (plate.IsForbidden and plate:IsForbidden()) then return end
  local ok, show = pcall(ShouldHighlight, unit)
  if ok and show then
    local arrow = arrows[plate]
    if not arrow then
      arrow = AcquireArrow(plate)
      arrows[plate] = arrow
    end
    local token = GH.GroupTokenFor(unit) or false
    local lift = ApplyLook(arrow, unit, token)
    arrow:ClearAllPoints()
    arrow:SetPoint("BOTTOM", plate, "CENTER", 0, lift)
    local colored, r, g, b = pcall(GetColor, unit, token)
    if not colored then r, g, b = DEFAULT_COLOR[1], DEFAULT_COLOR[2], DEFAULT_COLOR[3] end
    arrow.View.SetColor(r, g, b)
  else
    ReleaseArrow(plate)
  end
end

local selfLift = 0
local function PlaceSelfArrow()
  if not selfArrow or not selfArrow:IsShown() then return end
  local zoom = GetCameraZoom and GetCameraZoom() or 10
  selfArrow:ClearAllPoints()
  selfArrow:SetPoint("BOTTOM", UIParent, "CENTER", 0,
    SELF_BASE_HEIGHT / math.max(zoom, 2) / 2 + selfLift - 20)
end

local function UpdateSelfArrow()
  local options = GetOptions()
  if not selfArrow then return end
  if not options or not options.ShowSelf or options.Enabled == false then
    selfArrow:Hide()
    return
  end
  selfLift = ApplyLook(selfArrow, "player")
  selfArrow.View.SetColor(GetColor("player"))
  selfArrow:Show()
  PlaceSelfArrow()
end

GH.Highlight_Refresh = function()
  if not (C_NamePlate and C_NamePlate.GetNamePlates) then return end
  if not selfArrow then
    selfArrow = CreateArrow(UIParent)
    selfArrow:SetFrameStrata("BACKGROUND")
    selfArrow:Hide()
    selfArrow:EnableMouse(false)
  end
  for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
    UpdatePlate(plate, plate.namePlateUnitToken or (plate.UnitFrame and plate.UnitFrame.unit))
  end
  GH.ApplyFriendlyPlates()
  UpdateSelfArrow()
end

local elapsed = 0
CreateFrame("Frame"):SetScript("OnUpdate", function(_, delta)
  elapsed = elapsed + delta
  if elapsed < 0.05 then return end
  elapsed = 0
  PlaceSelfArrow()
end)

GH.On("NAME_PLATE_UNIT_ADDED", function(unit)
  UpdatePlate(C_NamePlate.GetNamePlateForUnit(unit), unit)
end)
GH.On("NAME_PLATE_UNIT_REMOVED", function(unit)
  ReleaseArrow(C_NamePlate.GetNamePlateForUnit(unit))
end)
GH.On("PLAYER_ENTERING_WORLD", function()
  C_Timer.After(0.5, GH.RequestRefresh)
end)
GH.On("GROUP_ROSTER_UPDATE", function() GH.RequestRefresh() end)
GH.On("UNIT_NAME_UPDATE", function(unit)
  if type(unit) == "string" and (unit:find("^party") or unit:find("^raid")) then
    GH.RequestRefresh()
  end
end)
GH.On("PLAYER_TARGET_CHANGED", function()
  local options = GetOptions()
  if options and options.ShowTarget then GH.RequestRefresh() end
end)
