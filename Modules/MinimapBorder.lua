-- MinimapBorder: ersetzt die Rahmen der Minimap und ihrer Knoepfe durch schmale Ringe.

local module = {}
local SVG_MEDIA = "Interface/AddOns/CleanHud/media/"
-- Kehrwert des Ringradius in der SVG: der Ring liegt genau auf dem Durchmesser.
local MAP_RIM_SCALE = 512 / 492
local BUTTON_RIM_SCALE = 512 / 480
-- "Interface\Minimap\MiniMap-TrackingBorder": Standardrahmen von Addon-Knoepfen (LibDBIcon).
local TRACKING_BORDER_ID = 136430
local TRACKING_BORDER_NAME = "minimap%-trackingborder"
-- Durchmesser des Bronzerings in dieser Textur, bezogen auf ihre Breite.
local TRACKING_BORDER_DIAMETER = 0.5
local EVENT_BUTTON_DIAMETER = 32
-- Andere Addons legen ihre Knoepfe teils erst nach dem Login an.
local RESCAN_DELAY = 2

local rimFrame = nil ---@type Frame?
local mapRim = nil
local rimLoaded = false
-- Ringe der Knoepfe, Schluessel ist der Knopf.
local buttonRims = {}

local function IsEnabled()
  return CleanHudDB ~= nil and CleanHudDB.thinMinimapBorder == true
end

local function UpdateMapRimSize()
  if not rimFrame then
    return
  end
  local size = Minimap:GetWidth() * MAP_RIM_SCALE
  rimFrame:SetSize(size, size)
end

-- Zeigt den Ring der Karte oder den Blizzard-Rahmen.
local function ApplyMapRim()
  if not rimFrame or not mapRim then
    return
  end
  -- Die SVG ist weiss und wird in der gewaehlten Rahmenfarbe eingefaerbt.
  mapRim:SetVertexColor(CleanHud.GetBorderColor())
  -- Den Blizzard-Rahmen nur ausblenden, wenn der Ersatz wirklich geladen ist.
  local showRim = IsEnabled() and rimLoaded
  rimFrame:SetShown(showRim)
  -- Bei mitdrehender Minimap ist der Kreis der Underlay und die Compass-Textur nur
  -- der Nordzeiger; dieser bleibt dann sichtbar.
  local rotating = GetCVarBool("rotateMinimap")
  MinimapCompassTexture:SetAlpha(showRim and not rotating and 0 or 1)
  if MinimapCompassTextureUnderlay then
    MinimapCompassTextureUnderlay:SetAlpha(showRim and 0 or 1)
  end
end

local function CreateMapRim()
  rimFrame = CreateFrame("Frame", nil, Minimap)
  rimFrame:SetPoint("CENTER", Minimap, "CENTER")
  rimFrame:EnableMouse(false)
  -- Dieselbe Ebene wie der Blizzard-Rahmen, damit Minimap-Knoepfe darueber bleiben.
  local backdrop = MinimapBackdrop
  if backdrop then
    rimFrame:SetFrameLevel(backdrop:GetFrameLevel())
  end
  UpdateMapRimSize()
  Minimap:HookScript("OnSizeChanged", UpdateMapRimSize)
  local rim = CleanHud.ArcHud.CreateVectorLayer(rimFrame, 0)
  mapRim = rim
  rim:SetAllPoints(rimFrame)
  rim:Show()
  CleanHud.ArcHud.SetSVGTexture(rim, SVG_MEDIA .. "minimap_rim.svg", function(succeeded)
    rimLoaded = succeeded
    ApplyMapRim()
  end)
end

-- Zeigt den Ring eines Knopfes oder dessen Originalrahmen.
local function ApplyButtonRim(entry)
  local showRim = IsEnabled() and entry.loaded
  entry.rim:SetVertexColor(CleanHud.GetBorderColor())
  entry.rim:SetShown(showRim)
  entry.border:SetAlpha(showRim and 0 or entry.borderAlpha)
end

local function AddButtonRim(button, border, diameter)
  if buttonRims[button] or not border then
    return
  end
  local rim = CleanHud.ArcHud.CreateVectorLayer(button, 7)
  rim:SetPoint("CENTER", button, "CENTER")
  rim:SetSize(diameter * BUTTON_RIM_SCALE, diameter * BUTTON_RIM_SCALE)
  local entry = { rim = rim, border = border, borderAlpha = border:GetAlpha(), loaded = false }
  buttonRims[button] = entry
  CleanHud.ArcHud.SetSVGTexture(rim, SVG_MEDIA .. "minimap_button_rim.svg", function(succeeded)
    entry.loaded = succeeded
    ApplyButtonRim(entry)
  end)
end

-- Liefert die erste sichtbare Textur eines Frames, fuer die matches true ergibt.
local function FindTexture(frame, matches)
  for _, region in ipairs({ frame:GetRegions() }) do
    if region:IsObjectType("Texture") and region:IsShown() and matches(region) then
      return region
    end
  end
  return nil
end

local function IsTrackingBorder(texture)
  local file = texture:GetTexture()
  return file == TRACKING_BORDER_ID
    or type(file) == "string" and file:lower():find(TRACKING_BORDER_NAME) ~= nil
end

local function ScanButtons()
  -- Addon-Knoepfe werden an ihrer Rahmentextur erkannt; anders gestaltete bleiben unberuehrt.
  for _, child in ipairs({ Minimap:GetChildren() }) do
    if not buttonRims[child] and not child:IsForbidden() then
      local border = FindTexture(child, IsTrackingBorder)
      if border then
        AddButtonRim(child, border, border:GetWidth() * TRACKING_BORDER_DIAMETER)
      end
    end
  end
  -- Tag-/Nachtsymbol von Blizzard; sein Rahmen hat keinen eigenen Namen.
  local diel = MinimapCluster and MinimapCluster.DielFrame
  if diel and diel.Background and not buttonRims[diel] then
    local border = FindTexture(diel, function(texture)
      return texture ~= diel.Background and texture:GetDrawLayer() == "OVERLAY"
    end)
    AddButtonRim(diel, border, diel.Background:GetWidth())
  end
  local backdrop = MinimapBackdrop
  local eventButton = backdrop and backdrop.ExternalEventURLButton
  if eventButton then
    AddButtonRim(eventButton, eventButton.Border, EVENT_BUTTON_DIAMETER)
  end
end

---Zeigt je nach Option die schmalen Ringe oder die Originalrahmen.
function module.Apply()
  if not CleanHudDB or not Minimap then
    return
  end
  if IsEnabled() then
    if not rimFrame and MinimapCompassTexture then
      CreateMapRim()
    end
    ScanButtons()
  end
  ApplyMapRim()
  for _, entry in pairs(buttonRims) do
    ApplyButtonRim(entry)
  end
end

function module.OnLogin()
  module.Apply()
  -- Blizzard tauscht die Rahmentexturen beim Umschalten der Kartendrehung.
  if MinimapCluster and MinimapCluster.UpdateMinimapConfig then
    hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", ApplyMapRim)
  end
  C_Timer.After(RESCAN_DELAY, function()
    module.Apply()
    -- Spaeter angelegte Knoepfe meldet LibDBIcon, sofern ein Addon es mitbringt.
    local libStub = _G.LibStub
    local iconLib = libStub and libStub("LibDBIcon-1.0", true)
    if iconLib and iconLib.RegisterCallback then
      iconLib.RegisterCallback(module, "LibDBIcon_IconCreated", function()
        module.Apply()
      end)
    end
  end)
end

CleanHud.MinimapBorder = module
CleanHud.RegisterModule(module)
