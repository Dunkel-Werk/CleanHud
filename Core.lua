-- CleanHud Core: Namespace, DB-Defaults, Events, Slash-Kommandos, Modul-Initialisierung.

CleanHud = {}
local addonName = "CleanHud"

-- Defaults für die SavedVariables; hier später Optionen pro HUD-Element ablegen.
local defaults = {
  hiddenFrames = {}, -- Namen der Standard-Frames, die ausgeblendet werden sollen.
  hidePlayerFrame = false,
  hideTargetFrame = false,
  hideFocusFrame = false,
  hideDebuffFrame = true,
  fadeChat = true,
  fadeQuestTracker = true,
  thinMinimapBorder = true,
  hideMinimapHeaderBorders = true,
  thinBarBorders = true,
  thinActionBarBorders = true,
  thinStatusBarBorders = true,
  thinChatBorder = true,
  resizableChat = true,
  useBorderColor = false,
  borderColor = { r = 0.502, g = 0.490, b = 0.439 },
  debugMode = false,
}

---Liefert die Farbe der schmalen Rahmen: eigene Farbe oder das Grau des HUD-Rahmens.
---@return number red
---@return number green
---@return number blue
function CleanHud.GetBorderColor()
  local color = defaults.borderColor
  if CleanHudDB and CleanHudDB.useBorderColor == true and CleanHudDB.borderColor then
    color = CleanHudDB.borderColor
  end
  return color.r, color.g, color.b
end

local DEBUG_LOG_LIMIT = 500
CleanHud.DebugMessages = {}

local function WriteDebugMessage(message)
  if #CleanHud.DebugMessages >= DEBUG_LOG_LIMIT then
    table.remove(CleanHud.DebugMessages, 1)
  end
  CleanHud.DebugMessages[#CleanHud.DebugMessages + 1] = message
  print(message)
end

---Liefert die im aktuellen Login gesammelten Debugmeldungen.
function CleanHud.GetDebugLog()
  return table.concat(CleanHud.DebugMessages, "\n")
end

---Gibt eine lokalisierte Diagnosemeldung aus, wenn der Debug-Modus aktiv ist.
function CleanHud.Debug(messageKey)
  if not CleanHudDB or CleanHudDB.debugMode ~= true then
    return
  end
  WriteDebugMessage(CleanHud.L("debug_prefix") .. CleanHud.L(messageKey))
end

---Meldet den Ladeaufruf einer Textur im aktiven Debug-Modus.
function CleanHud.DebugAsset(assetType, path, succeeded)
  if not CleanHudDB or CleanHudDB.debugMode ~= true then
    return
  end
  local messageKey = succeeded and "debug_asset_loaded" or "debug_asset_failed"
  WriteDebugMessage(string.format(CleanHud.L(messageKey), assetType, path))
end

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

-- Slash-Kommando /cleanhud leitet an die gemeinsame Befehlslogik
-- des HUD-Moduls weiter (CleanHud.ArcHud).
SLASH_CLEANHUD1 = "/cleanhud"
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
