-- CleanHud Core: Namespace, DB-Defaults, Events, Slash-Kommandos, Modul-Initialisierung.

CleanHud = {}
local addonName = "CleanHud"

-- Defaults für die SavedVariables; hier später Optionen pro HUD-Element ablegen.
local defaults = {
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

---Schaltet die eigene Farbe der schmalen Rahmen ab und setzt sie auf das Standard-Grau.
function CleanHud.ResetBorderColor()
  local color = defaults.borderColor
  CleanHudDB.useBorderColor = defaults.useBorderColor
  CleanHudDB.borderColor = { r = color.r, g = color.g, b = color.b }
end

-- Deckkraft vor dem Ausblenden, Schluessel ist das Element.
local originalAlpha = {}

---Blendet ein Blizzard-Element ueber die Deckkraft aus oder wieder ein. Wieder eingeblendet
---wird nur, was CleanHud ausgeblendet hat; Aenderungen anderer Addons bleiben so erhalten.
---@param region table|nil Textur oder Frame; nil wird ignoriert.
---@param hidden boolean|nil true blendet aus.
---@param shownAlpha number|nil Deckkraft beim Einblenden; ohne Angabe der vorherige Wert.
function CleanHud.SetRegionHidden(region, hidden, shownAlpha)
  if not region then return end
  if hidden then
    if originalAlpha[region] == nil then
      originalAlpha[region] = region:GetAlpha()
    end
    region:SetAlpha(0)
  elseif originalAlpha[region] ~= nil then
    region:SetAlpha(shownAlpha or originalAlpha[region])
    originalAlpha[region] = nil
  end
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

-- Alle Module in Meldereihenfolge; der Name entspricht dem Feld in CleanHud und der Datei in
-- Modules/. Neue Module hier und unter startup_area_* in Localization.lua eintragen.
local MODULE_NAMES = {
  "ArcHud", "Visibility", "Options", "MinimapButton", "MinimapBorder",
  "MinimapHeader", "BarBorders", "ActionBarBorders", "ChatWindow",
}
-- Hilfsdateien ohne eigenen Start; fehlt eine, startet das HUD nicht.
local HUD_FILES = { "Svg", "ArcHudDefaults" }

---Beim Start aufgetretene Fehler: { name, phase, message, stack }.
CleanHud.StartupFailures = {}
local startedModules = {}
local failedModules = {}

---Prueft, ob ein Modul vollstaendig gestartet ist.
---@param module table|nil Modul; nil, wenn dessen Datei nicht geladen wurde.
---@return boolean started
function CleanHud.IsStarted(module)
  return module ~= nil and startedModules[module] == true
end

local function ModuleName(module)
  for _, name in ipairs(MODULE_NAMES) do
    if CleanHud[name] == module then return name end
  end
  return "Unknown"
end

local function AddStartupFailure(name, phase, message, stack)
  CleanHud.StartupFailures[#CleanHud.StartupFailures + 1] = {
    name = name, phase = phase, message = message, stack = stack or "",
  }
end

-- Fuehrt einen Startschritt aus. Ein Fehler wird gemerkt und zusaetzlich an die
-- Fehlerbehandlung von WoW gereicht, damit Addons wie BugSack ihn weiterhin erfassen.
local function RunProtected(name, phase, callback)
  local succeeded = xpcall(callback, function(message)
    AddStartupFailure(name, phase, tostring(message), debugstack(2))
    geterrorhandler()(message)
  end)
  return succeeded
end

-- Ein fehlgeschlagenes Modul bekommt keine weiteren Startschritte und raeumt Reste auf.
local function RunModuleStep(module, phase)
  if failedModules[module] then return end
  if not module[phase] or RunProtected(ModuleName(module), phase, module[phase]) then return end
  failedModules[module] = true
  if module.OnStartFailed then
    xpcall(module.OnStartFailed, geterrorhandler())
  end
end

---Liefert die Namen der vom Startfehler betroffenen Bereiche, durch Komma getrennt.
---@return string areas
function CleanHud.GetFailedAreas()
  local areas, seen = {}, {}
  for _, failure in ipairs(CleanHud.StartupFailures) do
    if not seen[failure.name] then
      seen[failure.name] = true
      areas[#areas + 1] = CleanHud.L("startup_area_" .. failure.name)
    end
  end
  return table.concat(areas, ", ")
end

---Liefert den Fehlerbericht zum Kopieren, einschliesslich Addon- und Client-Version.
---@return string report
function CleanHud.GetStartupReport()
  local version = C_AddOns.GetAddOnMetadata(addonName, "Version") or "?"
  local clientVersion, build, _, interface = GetBuildInfo()
  local parts = { string.format("CleanHud %s | WoW %s (%s, %s) | %s",
    version, tostring(clientVersion), tostring(build), tostring(interface), GetLocale()) }
  for _, failure in ipairs(CleanHud.StartupFailures) do
    parts[#parts + 1] = string.format("[%s / %s]\n%s\n%s",
      failure.name, failure.phase, failure.message, failure.stack)
  end
  return table.concat(parts, "\n\n")
end

-- Meldet Startfehler gesammelt: erst die Chatzeile, damit sie auch erscheint, wenn das
-- Hinweisfenster selbst nicht geladen oder erzeugt werden kann.
local function ReportStartupFailures()
  if #CleanHud.StartupFailures == 0 then return end
  print("|cffff4040" .. string.format(CleanHud.L("startup_chat"), CleanHud.GetFailedAreas()) .. "|r")
  if CleanHud.ShowStartupReport then
    xpcall(CleanHud.ShowStartupReport, geterrorhandler())
  end
end

-- Legt fehlende DB-Schlüssel beim ersten Start an.
local function InitializeSavedVariables()
  CleanHudDB = CleanHudDB or {}
  CleanHudDB.hiddenFrames = nil -- Nie genutzte Einstellung frueherer Versionen.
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
local settingsReady = false

local function OnEvent(_, event, ...)
  if event == "ADDON_LOADED" and ... == addonName then
    eventFrame:RegisterEvent("PLAYER_LOGIN")
    settingsReady = RunProtected("Core", "SavedVariables", InitializeSavedVariables)
    -- Ohne Grundeinstellungen kann kein Modul arbeiten; gemeldet wird beim Login.
    if not settingsReady then return end
    for _, module in ipairs(CleanHud.Modules) do
      RunModuleStep(module, "OnInitialize")
    end
  elseif event == "PLAYER_LOGIN" then
    if settingsReady then
      for _, module in ipairs(CleanHud.Modules) do
        RunModuleStep(module, "OnLogin")
        startedModules[module] = not failedModules[module]
      end
      -- Dateien mit Ladefehler haben ihr Modul nie angemeldet. Den eigentlichen Fehler
      -- hat WoW schon beim Laden gemeldet, hier ist nur noch das Fehlen feststellbar.
      local function CheckLoaded(name, area)
        if not CleanHud[name] then
          AddStartupFailure(area, "Load", string.format(CleanHud.L("startup_file_failed"),
            "Modules\\" .. name .. ".lua"))
        end
      end
      for _, name in ipairs(HUD_FILES) do CheckLoaded(name, "ArcHud") end
      for _, name in ipairs(MODULE_NAMES) do CheckLoaded(name, name) end
    end
    ReportStartupFailures()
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

  -- Ohne gestartetes HUD bleibt nur das Einstellungsfenster bedienbar.
  if not CleanHud.IsStarted(CleanHud.ArcHud) then
    if strtrim(msg) == "options" and CleanHud.Options then
      CleanHud.Options.Toggle()
    else
      print(CleanHud.L("startup_hud_unavailable"))
    end
    return
  end

  for _, module in ipairs(CleanHud.Modules) do
    if module.HandleCommand then
      module.HandleCommand(msg)
    end
  end
end
