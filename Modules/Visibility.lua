-- Visibility: blendet die Blizzard-Standard-Fenster (Spieler- und Ziel-Frame)
-- einzeln aus, gesteuert ueber CleanHudDB.hidePlayerFrame / hideTargetFrame.
-- - Frames werden defensiv ueber _G gesucht (Namen koennen sich aendern).
-- - Waehrend Combat-Lockdown ist Hide/Show gesperrt: Apply wird dann gemerkt
--   und nach PLAYER_REGEN_ENABLED / PLAYER_ENTERING_WORLD nachgetragen.

local module = {}

-- Zuordnung Frame-Name -> DB-Option.
local FRAME_OPTIONS = {
  { frame = "PlayerFrame", option = "hidePlayerFrame" },
  { frame = "TargetFrame", option = "hideTargetFrame" },
}

local applyFrame = nil
local applyPending = false
local targetFrameHooked = nil

-- Blizzard kann das Zielfenster bei einer Zielauswahl erneut einblenden.
-- Der Hook wendet die gespeicherte Einstellung auch auf dieses Einblenden an.
local function HookTargetFrame()
  local targetFrame = _G.TargetFrame
  if not targetFrame or targetFrameHooked == targetFrame or not targetFrame.HookScript then
    return
  end

  targetFrameHooked = targetFrame
  targetFrame:HookScript("OnShow", function(frame)
    if not CleanHudDB or CleanHudDB.hideTargetFrame ~= true then
      return
    end
    if InCombatLockdown() then
      applyPending = true
      return
    end
    frame:Hide()
  end)
end

local function ApplyTargetFrameVisibility()
  if not CleanHudDB or CleanHudDB.hideTargetFrame ~= true then
    return
  end
  HookTargetFrame()
  if InCombatLockdown() then
    applyPending = true
    return
  end
  local targetFrame = _G.TargetFrame
  if targetFrame and targetFrame.Hide then
    targetFrame:Hide()
  end
end

---Wendet die Optionen auf alle Kandidaten-Frames an.
function module.Apply()
  if not CleanHudDB then
    return
  end
  HookTargetFrame()
  if InCombatLockdown() then
    applyPending = true
    return
  end
  applyPending = false
  for _, entry in ipairs(FRAME_OPTIONS) do
    local f = _G[entry.frame]
    if f and f.Show and f.Hide then
      if CleanHudDB[entry.option] == true then
        f:Hide()
      else
        f:Show()
      end
    end
  end
end

-- Migration: die frueher gemeinsame Option hideBlizzardFrames in die zwei
-- getrennten Optionen ueberfuehren (einmalig, bevor sonst etwas liest).
local function MigrateOldOption()
  if CleanHudDB.hidePlayerFrame == nil then
    local old = CleanHudDB.hideBlizzardFrames == true
    CleanHudDB.hidePlayerFrame = old
    CleanHudDB.hideTargetFrame = old
  end
end

function module.OnLogin()
  MigrateOldOption()
  module.Apply()
  if not applyFrame then
    applyFrame = CreateFrame("Frame")
    applyFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    applyFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    applyFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
    applyFrame:SetScript("OnEvent", function(_, event)
      if event == "PLAYER_TARGET_CHANGED" then
        ApplyTargetFrameVisibility()
        if not InCombatLockdown() and C_Timer and C_Timer.After then
          C_Timer.After(0, ApplyTargetFrameVisibility)
        end
      else
        module.Apply()
      end
    end)
  end
end

CleanHud.Visibility = module
CleanHud.RegisterModule(module)
