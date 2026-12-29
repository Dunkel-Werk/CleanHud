-- MinimapHeader: entfernt die Rahmen der Elemente ueber der Minimap
-- (Lupe, Zonenname mit Uhr, Kalender, Addon-Zaehler).

local module = {}

-- Bei Lupe und Kalender steckt der Rahmen im Symbol. Sichtbar bleibt nur das Innere;
-- Abstaende links, oben, rechts, unten, gemessen an den Symbolen mit 23 x 23 Punkten.
local TRACKING_INSETS = { 5, 5, 5, 5 }
local CALENDAR_INSETS = { 3.75, 4, 4.25, 4.75 }

-- Schluessel ist der Knopf.
local masks = {}
local hooked = {}

local function IsEnabled()
  return CleanHudDB ~= nil and CleanHudDB.hideMinimapHeaderBorders == true
end

-- Schneidet den Rand des Symbols ab. Die Maske bleibt auch wirksam, wenn Blizzard
-- die Textur bei Mauskontakt neu setzt.
local function ApplyIconMask(button, insets)
  if not button or not button.StateTexture then
    return
  end
  local entry = masks[button]
  if not entry then
    if not IsEnabled() then
      return
    end
    local mask = button:CreateMaskTexture()
    mask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetPoint("TOPLEFT", button.StateTexture, "TOPLEFT", insets[1], -insets[2])
    mask:SetPoint("BOTTOMRIGHT", button.StateTexture, "BOTTOMRIGHT", -insets[3], insets[4])
    entry = { mask = mask, applied = false }
    masks[button] = entry
  end
  if entry.applied == IsEnabled() then
    return
  end
  entry.applied = IsEnabled()
  for _, texture in pairs({ button.StateTexture, button.AddTexture }) do
    if entry.applied then
      texture:AddMaskTexture(entry.mask)
    else
      texture:RemoveMaskTexture(entry.mask)
    end
  end
end

-- Zonenleiste und Addon-Zaehler: die Textur besteht nur aus Rahmen und Hintergrund.
local ApplyBackground
ApplyBackground = function(button)
  if not button or not button.StateTexture then
    return
  end
  local enabled = IsEnabled()
  button.StateTexture:SetAlpha(enabled and 0 or 1)
  if enabled and button.AddTexture then
    button.AddTexture:SetAlpha(0)
  end
  if enabled and not hooked[button] and button.OnButtonStateChanged then
    hooked[button] = true
    -- Blizzard hellt den Rahmen bei Mauskontakt auf und setzt dabei die Deckkraft neu.
    hooksecurefunc(button, "OnButtonStateChanged", function()
      if IsEnabled() then
        ApplyBackground(button)
      end
    end)
  end
end

---Blendet die Rahmen je nach Option aus oder stellt sie wieder her.
function module.Apply()
  local cluster = _G.MinimapCluster
  if not CleanHudDB or not cluster then
    return
  end
  ApplyBackground(cluster.ZoneTextButton)
  ApplyBackground(_G.AddonCompartmentFrame)
  ApplyIconMask(_G.GameTimeFrame, CALENDAR_INSETS)
  local tracking = cluster.Tracking
  if tracking then
    if tracking.Background then
      tracking.Background:SetAlpha(IsEnabled() and 0 or 1)
    end
    ApplyIconMask(tracking.Button, TRACKING_INSETS)
  end
end

function module.OnLogin()
  module.Apply()
end

CleanHud.MinimapHeader = module
CleanHud.RegisterModule(module)
