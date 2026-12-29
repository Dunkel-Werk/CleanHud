-- BarBorders: schmale Rahmen fuer Taschenleiste und Menueband statt der Blizzard-Rahmen.
-- Veraendert nur Deckkraft und eigene Texturen, nie Lage oder Sichtbarkeit der Knoepfe.

local module = {}
local SVG_MEDIA = "Interface/AddOns/CleanHud/media/"
-- Die SVGs sind weiss und werden eingefaerbt: gewaehlte Rahmenfarbe bzw. Gold,
-- wenn der Knopf ueberfahren wird oder sein Fenster offen ist.
local ACTIVE_COLOR = { 0.98, 0.74, 0.16 }
local FILL_COLOR = { 0.098, 0.086, 0.078 }
local HIGHLIGHT_ALPHA = 0.4 -- Wert aus Blizzards UpdateTextures.

local BAG_BUTTONS = {
  "MainMenuBarBackpackButton",
  "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot",
  "CharacterReagentBag0Slot",
  "KeyRingButton",
}

-- Lage der Rahmenlinie im Knopf: links, oben, rechts, unten (Abstand zum Rand).
-- Muss zu den SVG-Dateien passen; die Flaeche dahinter richtet sich danach.
local SHAPES = {
  bag = { file = "bag_rim.svg", insets = { 2.4, 2.2, 3.8, 5 } },
  bagTall = { file = "bag_rim_tall.svg", insets = { 1, 2.2, 2, 5 } },
  bagWide = { file = "bag_rim_wide.svg", insets = { 2.4, 1, 4, 3 } },
  menu = { file = "menu_rim.svg", insets = { 3.5, 3.25, 3.5, 3.25 } },
}

-- Schluessel ist der Knopf.
local entries = {}
local barsHooked = false
local ApplyBars

local function IsEnabled()
  return CleanHudDB ~= nil and CleanHudDB.thinBarBorders == true
end

local function SetRegionAlpha(region, alpha)
  if region then
    region:SetAlpha(alpha)
  end
end

local function IsActive(entry)
  if entry.isBag then
    local openHighlight = entry.button.SlotHighlightTexture
    return entry.hovered or openHighlight ~= nil and openHighlight:IsShown()
  end
  return entry.button.PushedBackground:IsShown()
end

local function ApplyEntry(entry)
  local button = entry.button
  -- Die Blizzard-Rahmen nur ausblenden, wenn der Ersatz wirklich geladen ist.
  local showRim = IsEnabled() and entry.loaded
  local originalAlpha = showRim and 0 or 1
  entry.rim:SetShown(showRim)
  entry.fill:SetShown(showRim)
  local red, green, blue = CleanHud.GetBorderColor()
  if IsActive(entry) then
    red, green, blue = ACTIVE_COLOR[1], ACTIVE_COLOR[2], ACTIVE_COLOR[3]
  end
  entry.rim:SetVertexColor(red, green, blue, 1)
  if entry.isBag then
    SetRegionAlpha(button:GetNormalTexture(), originalAlpha)
    SetRegionAlpha(button:GetPushedTexture(), originalAlpha)
    SetRegionAlpha(button:GetHighlightTexture(), showRim and 0 or HIGHLIGHT_ALPHA)
    SetRegionAlpha(button.SlotHighlightTexture, originalAlpha)
  else
    SetRegionAlpha(button.Background, originalAlpha)
    SetRegionAlpha(button.PushedBackground, originalAlpha)
  end
end

-- Der Schluesselbund ist schmaler und dreht sich mit der Ausrichtung der Leiste.
local function ShapeFor(entry)
  if not entry.isBag then
    return SHAPES.menu
  end
  local width, height = entry.button:GetSize()
  if width < height - 1 then
    return SHAPES.bagTall
  elseif height < width - 1 then
    return SHAPES.bagWide
  end
  return SHAPES.bag
end

local function UpdateShape(entry)
  local shape = ShapeFor(entry)
  if entry.shape == shape then
    return
  end
  entry.shape = shape
  entry.loaded = false
  -- Einen Punkt innerhalb der Linie bleiben, damit keine Ecke uebersteht.
  local insets = shape.insets
  entry.fill:ClearAllPoints()
  entry.fill:SetPoint("TOPLEFT", entry.button, "TOPLEFT", insets[1] + 1, -insets[2] - 1)
  entry.fill:SetPoint("BOTTOMRIGHT", entry.button, "BOTTOMRIGHT", -insets[3] - 1, insets[4] + 1)
  CleanHud.ArcHud.SetSVGTexture(entry.rim, SVG_MEDIA .. shape.file, function(succeeded)
    entry.loaded = succeeded
    ApplyEntry(entry)
    ApplyBars()
  end)
end

local function HookMethod(object, method, callback)
  if object and object[method] then
    hooksecurefunc(object, method, callback)
  end
end

local function AddButton(button, isBag)
  if entries[button] then
    return
  end
  local fill = button:CreateTexture(nil, "BACKGROUND", nil, -8)
  fill:SetTexture("Interface\\Buttons\\WHITE8X8")
  fill:SetVertexColor(FILL_COLOR[1], FILL_COLOR[2], FILL_COLOR[3], 0.9)
  -- Unterste OVERLAY-Ebene: ueber dem Symbol, aber unter den Zahlen.
  local rim = CleanHud.ArcHud.CreateVectorLayer(button, -8)
  rim:SetAllPoints(button)
  local entry = { button = button, isBag = isBag, fill = fill, rim = rim, loaded = false, hovered = false }
  entries[button] = entry
  local function Refresh()
    ApplyEntry(entry)
  end
  if isBag then
    button:HookScript("OnEnter", function()
      entry.hovered = true
      Refresh()
    end)
    button:HookScript("OnLeave", function()
      entry.hovered = false
      Refresh()
    end)
    -- Blizzard setzt hier Texturen und Deckkraft neu.
    HookMethod(button, "UpdateTextures", Refresh)
    HookMethod(button, "UpdateOrientation", function()
      UpdateShape(entry)
    end)
    HookMethod(button.SlotHighlightTexture, "SetShown", Refresh)
  else
    HookMethod(button, "SetPushed", Refresh)
    HookMethod(button, "SetNormal", Refresh)
  end
  UpdateShape(entry)
end

-- Aussenrahmen, Hintergrund und Trennstriche der Leisten.
ApplyBars = function()
  -- Erst ausblenden, wenn alle Knoepfe der Leiste ihren Ersatzrahmen haben.
  local bagsReady, menuReady = IsEnabled(), IsEnabled()
  for _, entry in pairs(entries) do
    if not entry.loaded then
      if entry.isBag then
        bagsReady = false
      else
        menuReady = false
      end
    end
  end
  local bagsBar, microMenu = _G.BagsBar, _G.MicroMenu
  if bagsBar then
    local alpha = bagsReady and 0 or 1
    SetRegionAlpha(bagsBar.BorderArt, alpha)
    for _, pool in pairs({ bagsBar.HorizontalDividersPool, bagsBar.VerticalDividersPool }) do
      for divider in pool:EnumerateActive() do
        divider:SetAlpha(alpha)
      end
    end
  end
  if microMenu then
    local alpha = menuReady and 0 or 1
    SetRegionAlpha(microMenu.BorderArt, alpha)
    SetRegionAlpha(microMenu.BackgroundArt, alpha)
  end
end

local function AddButtons()
  for _, name in ipairs(BAG_BUTTONS) do
    local button = _G[name]
    if button then
      AddButton(button, true)
    end
  end
  local microMenu = _G.MicroMenu
  if microMenu then
    for _, child in ipairs({ microMenu:GetChildren() }) do
      if child.layoutIndex and child.Background and child.PushedBackground then
        AddButton(child, false)
      end
    end
  end
  if not barsHooked then
    barsHooked = true
    -- Die Trennstriche werden bei jeder Neuanordnung neu vergeben.
    HookMethod(_G.BagsBar, "UpdateDividers", ApplyBars)
  end
end

---Zeigt je nach Option die schmalen Rahmen oder die Originalrahmen.
function module.Apply()
  if not CleanHudDB then
    return
  end
  if IsEnabled() then
    AddButtons()
  end
  for _, entry in pairs(entries) do
    ApplyEntry(entry)
  end
  ApplyBars()
end

function module.OnLogin()
  module.Apply()
end

CleanHud.BarBorders = module
CleanHud.RegisterModule(module)
