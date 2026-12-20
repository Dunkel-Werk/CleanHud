-- CleanHud Core: Namespace, DB-Defaults, Events, Slash-Kommandos, Modul-Initialisierung.

CleanHud = {}
local addonName = "CleanHud"

-- Defaults für die SavedVariables; hier später Optionen pro HUD-Element ablegen.
local defaults = {
  hiddenFrames = {}, -- Namen der Standard-Frames, die ausgeblendet werden sollen.
  hidePlayerFrame = false,
  hideTargetFrame = false,
  hideDebuffFrame = true,
  fadeChat = true,
  fadeQuestTracker = true,
}

-- Modul-Registry: Module melden sich hier an und erhalten OnInitialize/OnLogin-Calls.
CleanHud.Modules = {}

---Registriert ein HUD-Modul.
---@param module table Modul mit optionalen OnInitialize/OnLogin-Funktionen
function CleanHud.RegisterModule(module)
  table.insert(CleanHud.Modules, module)
end

-- Legt fehlende DB-Schlüssel beim ersten Start an.
local function InitializeSavedVariables()
  CleanHudDB = CleanHudDB or {}
  -- Alte gemeinsame Option migrieren, bevor neue Einzel-Defaults gesetzt werden.
  if CleanHudDB.hidePlayerFrame == nil and CleanHudDB.hideBlizzardFrames ~= nil then
    local old = CleanHudDB.hideBlizzardFrames == true
    CleanHudDB.hidePlayerFrame = old
    CleanHudDB.hideTargetFrame = old
  end
  if CleanHudDB.fadeChatQuest ~= nil then
    if CleanHudDB.fadeChat == nil then CleanHudDB.fadeChat = CleanHudDB.fadeChatQuest end
    if CleanHudDB.fadeQuestTracker == nil then CleanHudDB.fadeQuestTracker = CleanHudDB.fadeChatQuest end
    CleanHudDB.fadeChatQuest = nil
  end
  for key, value in pairs(defaults) do
    if CleanHudDB[key] == nil then
      CleanHudDB[key] = value
    end
  end
end

-- Zentrale Event-Verteilung: nach ADDON_LOADED Defaults + Module initialisieren,
-- nach PLAYER_LOGIN die eigentliche HUD-Arbeit starten.
local eventFrame = CreateFrame("Frame")

local function OnEvent(self, event, ...)
  if event == "ADDON_LOADED" and ... == addonName then
    InitializeSavedVariables()
    for _, module in ipairs(CleanHud.Modules) do
      if module.OnInitialize then
        module.OnInitialize()
      end
    end
    eventFrame:RegisterEvent("PLAYER_LOGIN")
  elseif event == "PLAYER_LOGIN" then
    for _, module in ipairs(CleanHud.Modules) do
      if module.OnLogin then
        module.OnLogin()
      end
    end
  end
end

eventFrame:SetScript("OnEvent", OnEvent)
eventFrame:RegisterEvent("ADDON_LOADED")

-- Slash-Kommandos: /cleanhud (Alias /chud) ist der Haupteinstieg und leitet
-- an die gemeinsame Befehlslogik des ArcHud-Moduls weiter (CleanHud.ArcHud).
SLASH_CLEANHUD1 = "/cleanhud"
SLASH_CLEANHUD2 = "/chud"
SlashCmdList["CLEANHUD"] = function(msg)
  msg = msg or ""
  if strtrim(msg) == "" then
    print(CleanHud.L("slash_help"))
    return
  end

  for _, module in ipairs(CleanHud.Modules) do
    if module.HandleCommand then
      module.HandleCommand(msg)
    end
  end
end
