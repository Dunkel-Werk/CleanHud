-- ActionBarBorders: schmale Rahmen fuer Aktions-, Begleiter- und Haltungsleisten sowie
-- fuer die Erfahrungs- und Rufleiste statt der Blizzard-Rahmen.
-- Veraendert nur Deckkraft und eigene Texturen, nie Lage, Attribute oder Sichtbarkeit
-- der geschuetzten Knoepfe; das ist auch im Kampf erlaubt.

local module = {}
local SVG_MEDIA = "Interface/AddOns/CleanHud/media/"

local ACTION_BARS = {
  "MainActionBar",
  "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarRight", "MultiBarLeft",
  "MultiBar5", "MultiBar6", "MultiBar7",
  "PetActionBar", "StanceBar", "PossessActionBar",
}
-- Normale Knoepfe sind 45 breit, die der Begleiter- und Haltungsleiste 30.
local SMALL_BUTTON_WIDTH = 40
-- Trennstriche der Statusleiste: so breit wie die Rahmenlinie, Hoehe bis an deren Innenkante.
local DIVIDER_WIDTH, DIVIDER_HEIGHT = 1.5, 11.5

-- Schluessel ist der Knopf bzw. der Container der Statusleiste.
local buttons = {}
local containers = {}
-- Eigene Striche, Schluessel ist der Blizzard-Trennstrich aus dem Pool.
local dividerLines = {}
local mainBarHooked = false

local function IsActionBarsEnabled()
  return CleanHudDB ~= nil and CleanHudDB.thinActionBarBorders == true
end

local function IsStatusBarsEnabled()
  return CleanHudDB ~= nil and CleanHudDB.thinStatusBarBorders == true
end

local function ApplyButton(entry)
  -- Den Blizzard-Rahmen nur ausblenden, wenn der Ersatz wirklich geladen ist.
  local showRim = IsActionBarsEnabled() and entry.loaded
  entry.rim:SetVertexColor(CleanHud.GetBorderColor())
  entry.rim:SetShown(showRim)
  -- Gedrueckt-, Hover- und Aktiv-Markierung bleiben von Blizzard.
  entry.button.NormalTexture:SetAlpha(showRim and 0 or 1)
end

-- Aussenrahmen und Trennstriche der Hauptleiste.
local function ApplyMainBar()
  local bar = _G.MainActionBar
  if not bar then
    return
  end
  -- Erst ausblenden, wenn alle Knoepfe der Leiste ihren Ersatzrahmen haben.
  local ready = IsActionBarsEnabled()
  for _, button in ipairs(bar.actionButtons or {}) do
    local entry = buttons[button]
    if not entry or not entry.loaded then
      ready = false
    end
  end
  local alpha = ready and 0 or 1
  if bar.BorderArt then
    bar.BorderArt:SetAlpha(alpha)
  end
  for _, pool in pairs({ bar.HorizontalDividersPool, bar.VerticalDividersPool }) do
    for divider in pool:EnumerateActive() do
      divider:SetAlpha(alpha)
    end
  end
end

local function AddButton(button)
  if buttons[button] or not button.NormalTexture then
    return
  end
  -- Unterste OVERLAY-Ebene: ueber dem Symbol, aber unter Texten und Markierungen.
  local rim = CleanHud.ArcHud.CreateVectorLayer(button, -8)
  rim:SetAllPoints(button)
  local entry = { button = button, rim = rim, loaded = false }
  buttons[button] = entry
  if button.UpdateButtonArt then
    -- Blizzard setzt den Rahmen beim Umschalten der Leistengrafik neu.
    hooksecurefunc(button, "UpdateButtonArt", function()
      ApplyButton(entry)
    end)
  end
  local file = button:GetWidth() < SMALL_BUTTON_WIDTH and "action_rim_small.svg" or "action_rim.svg"
  CleanHud.ArcHud.SetSVGTexture(rim, SVG_MEDIA .. file, function(succeeded)
    entry.loaded = succeeded
    ApplyButton(entry)
    ApplyMainBar()
  end)
end

local function AddActionBars()
  for _, name in ipairs(ACTION_BARS) do
    local bar = _G[name]
    for _, button in ipairs(bar and bar.actionButtons or {}) do
      AddButton(button)
    end
  end
  local mainBar = _G.MainActionBar
  if not mainBarHooked and mainBar and mainBar.UpdateDividers then
    mainBarHooked = true
    -- Die Trennstriche werden bei jeder Neuanordnung neu vergeben.
    hooksecurefunc(mainBar, "UpdateDividers", ApplyMainBar)
  end
end

local function ApplyDividers(container, showRim)
  local pool = container.HorizontalDividersPool
  if not pool then
    return
  end
  local red, green, blue = CleanHud.GetBorderColor()
  for divider in pool:EnumerateActive() do
    local line = dividerLines[divider]
    if not line and showRim then
      line = divider:CreateTexture(nil, "OVERLAY")
      line:SetTexture("Interface\\Buttons\\WHITE8X8")
      line:SetSize(DIVIDER_WIDTH, DIVIDER_HEIGHT)
      line:SetPoint("CENTER")
      dividerLines[divider] = line
    end
    if line then
      line:SetVertexColor(red, green, blue)
      line:SetShown(showRim)
    end
    if divider.BarDividerTexture then
      divider.BarDividerTexture:SetAlpha(showRim and 0 or 1)
    end
  end
end

local function ApplyContainer(entry)
  local container = entry.container
  local showRim = IsStatusBarsEnabled() and entry.loaded
  entry.rim:SetVertexColor(CleanHud.GetBorderColor())
  entry.rim:SetShown(showRim)
  container.BarFrameTexture:SetAlpha(showRim and 0 or 1)
  ApplyDividers(container, showRim)
end

-- Beide Container zeigen je nach Lage Erfahrung, Ruf oder Ehre; der Rahmen gehoert
-- zum Container und gilt daher fuer jede dieser Leisten.
local function AddStatusBars()
  local manager = _G.StatusTrackingBarManager
  for _, container in ipairs(manager and manager.barContainers or {}) do
    if not containers[container] and container.BarFrameTexture then
      local rim = CleanHud.ArcHud.CreateVectorLayer(container, 0)
      rim:SetAllPoints(container)
      local entry = { container = container, rim = rim, loaded = false }
      containers[container] = entry
      if container.UpdateDividers then
        hooksecurefunc(container, "UpdateDividers", function()
          ApplyContainer(entry)
        end)
      end
      CleanHud.ArcHud.SetSVGTexture(rim, SVG_MEDIA .. "status_rim.svg", function(succeeded)
        entry.loaded = succeeded
        ApplyContainer(entry)
      end)
    end
  end
end

---Zeigt je nach Option die schmalen Rahmen oder die Originalrahmen.
function module.Apply()
  if not CleanHudDB then
    return
  end
  if IsActionBarsEnabled() then
    AddActionBars()
  end
  if IsStatusBarsEnabled() then
    AddStatusBars()
  end
  for _, entry in pairs(buttons) do
    ApplyButton(entry)
  end
  ApplyMainBar()
  for _, entry in pairs(containers) do
    ApplyContainer(entry)
  end
end

function module.OnLogin()
  module.Apply()
end

CleanHud.ActionBarBorders = module
CleanHud.RegisterModule(module)
