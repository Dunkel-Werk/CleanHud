-- CleanHud: Grundeinstellungen des HUDs (CleanHudDB.arcs): Standardwerte, Standardlayouts je
-- Form und Migration gespeicherter Einstellungen. Wird vor ArcHud.lua geladen.

local module = {}

local defaults = {
  dbVersion = 14,
  enabled = true,
  scale = 1.5,
  size = 150,
  -- Individuelle Verschiebungen der Arc-Gruppen (relativ zum Hauptframe,
  -- justierbar per Slidern im Optionen-Bereich "Position der Gruppen").
  playerOffsetX = -75,
  playerOffsetY = 0,
  playerValuesOffsetX = 0,
  playerValuesOffsetY = 0,
  playerHealthValuesOffsetX = 0,
  playerHealthValuesOffsetY = 0,
  playerPowerValuesOffsetX = 0,
  playerPowerValuesOffsetY = 0,
  playerPortraitOffsetX = 0,
  playerPortraitOffsetY = 0,
  petOffsetX = -175,
  petOffsetY = 0,
  petValuesOffsetX = 0,
  petValuesOffsetY = 0,
  petHealthValuesOffsetX = 0,
  petHealthValuesOffsetY = 0,
  petPowerValuesOffsetX = 0,
  petPowerValuesOffsetY = 0,
  petPortraitOffsetX = 0,
  petPortraitOffsetY = 0,
  targetOffsetX = 75,
  targetOffsetY = 0,
  targetValuesOffsetX = 0,
  targetValuesOffsetY = 0,
  targetHealthValuesOffsetX = 0,
  targetHealthValuesOffsetY = 0,
  targetPowerValuesOffsetX = 0,
  targetPowerValuesOffsetY = 0,
  targetPortraitOffsetX = 0,
  targetPortraitOffsetY = 0,
  targetThreatOffsetX = 0,
  targetThreatOffsetY = 0,
  totOffsetX = 175,
  totOffsetY = 0,
  totValuesOffsetX = 0,
  totValuesOffsetY = 0,
  totHealthValuesOffsetX = 0,
  totHealthValuesOffsetY = 0,
  totPowerValuesOffsetX = 0,
  totPowerValuesOffsetY = 0,
  totPortraitOffsetX = 0,
  totPortraitOffsetY = 0,
  -- Ueber dem Ziel des Ziels; weiter rechts, damit die Auren des Ziels frei bleiben.
  focusOffsetX = 215,
  focusOffsetY = 120,
  focusValuesOffsetX = 0,
  focusValuesOffsetY = 0,
  focusHealthValuesOffsetX = 0,
  focusHealthValuesOffsetY = 0,
  focusPowerValuesOffsetX = 0,
  focusPowerValuesOffsetY = 0,
  focusPortraitOffsetX = 0,
  focusPortraitOffsetY = 0,
  alphaCombat = 1,
  alphaTarget = 1,
  alphaRest = 1,
  useHealthColor = false,
  healthColor = { r = 0.36, g = 0.79, b = 0.43 },
  usePowerColor = false,
  powerColor = { r = 0.24, g = 0.52, b = 1 },
  useFrameColor = false,
  frameColor = { r = 0.502, g = 0.490, b = 0.439 },
  showPlayerPortrait = true,
  showPlayerLevel = true,
  showPlayerDebuffs = true,
  fadeAtRest = false,
  idleAlpha = 0.45,
  textPlayerHealth = "percent",
  textPlayerPower = "value",
  textPetHealth = "percent",
  textPetPower = "value",
  textTargetHealth = "percent",
  textTargetPower = "value",
  showPet = true,
  showPetPortrait = true,
  showPetLevel = true,
  showTarget = true,
  showTargetPortrait = true,
  showTargetLevel = true,
  showTargetDebuffs = true,
  showTargetTarget = true,
  showTargetTargetPortrait = true,
  showTargetTargetLevel = true,
  textTotHealth = "none",
  textTotPower = "none",
  showFocus = true,
  showFocusPortrait = true,
  showFocusLevel = true,
  showFocusDebuffs = true,
  textFocusHealth = "none",
  textFocusPower = "none",
  -- Textausrichtung der Werte: "auto", "left" oder "right"; wird je Form gespeichert.
  playerHealthAlign = "auto",
  playerPowerAlign = "auto",
  petHealthAlign = "auto",
  petPowerAlign = "auto",
  targetHealthAlign = "auto",
  targetPowerAlign = "auto",
  totHealthAlign = "auto",
  totPowerAlign = "auto",
  focusHealthAlign = "auto",
  focusPowerAlign = "auto",
  fillMode = "vertical",
  fillFeather = 0,
  -- Kalibrierung passend zur Geometrie der Bogen-SVGs (Union Track+Fill plus eps):
  -- so fuellt 100 % den Rillenkanal bis in beide Enden. Zu viel Fenstergroesse
  -- ist unkritisch, die Texturtransparenz maskiert den Ueberschuss.
  calibration = {
    left = { start = 0.0783, finish = 0.6565, reverse = false },
    right = { start = 0.9217, finish = 0.6565, reverse = true },
  },
  -- Gemerkte Layouts der gerade nicht aktiven Formen, Schluessel ist der Fuellmodus.
  layouts = {},
}

-- Abweichungen vom Standardlayout (Groesse und Versaetze aus defaults) je Form.
local SHAPE_LAYOUTS = {
  vertical = {},
  sphere = {},
  -- Bei Boegen rueckt ApplySettings Ziel des Ziels und Fokus bereits neben die Zielboegen
  -- (totX); die allgemeinen Versaetze kaemen sonst noch einmal hinzu.
  radial = { totOffsetX = 50, focusOffsetX = 90 },
}

---Liefert die gespeicherten HUD-Einstellungen.
---@return table db
function module.GetDB()
  return CleanHudDB.arcs
end
local GetDB = module.GetDB

-- Standardlayout einer Form: Groesse, alle Positionsversaetze und Textausrichtungen.
local function DefaultLayout(mode)
  local overrides = SHAPE_LAYOUTS[mode] or {}
  local layout = {}
  for key, value in pairs(defaults) do
    if key == "size" or key:find("Offset[XY]$") or key:find("Align$") then
      layout[key] = overrides[key] or value
    end
  end
  return layout
end

---Wechselt die Form. Das Layout der bisherigen Form wird gemerkt; die neue Form
---erhaelt ihr gemerktes Layout oder beim ersten Mal ihr Standardlayout.
---@param mode string "vertical", "sphere" oder "radial"
function module.SetFillMode(mode)
  local db = GetDB()
  local oldMode = db.fillMode == "linear" and "vertical" or db.fillMode
  db.fillMode = mode
  if oldMode ~= mode then
    local saved = db.layouts[mode] or {}
    local previous = {}
    for key, value in pairs(DefaultLayout(mode)) do
      previous[key] = db[key]
      db[key] = saved[key] or value
    end
    db.layouts[oldMode] = previous
    -- Das aktive Layout steht nur direkt in der DB, nicht doppelt.
    db.layouts[mode] = nil
  end
end

---Setzt das Layout der aktiven Form auf deren Standard zurueck.
---@param unitPrefix string|nil "player", "pet", "target", "tot" oder "focus": nur Positionen und
---Textausrichtung dieser Einheit; nil: alle Einheiten und die gemeinsame Groesse.
function module.ResetLayout(unitPrefix)
  local db = GetDB()
  local mode = db.fillMode == "linear" and "vertical" or db.fillMode
  for key, value in pairs(DefaultLayout(mode)) do
    -- Nach dem Praefix folgt immer ein Grossbuchstabe, z. B. petOffsetX.
    if not unitPrefix or key:find("^" .. unitPrefix .. "%u") then
      db[key] = value
    end
  end
end

---Verschiebt alle Gruppen der aktiven Form gemeinsam. Am Rand des Wertebereichs wird der
---Schritt fuer alle gleich gekuerzt, damit die Anordnung zueinander erhalten bleibt.
---@param deltaX number positiv: nach rechts
---@param deltaY number positiv: nach oben
function module.MoveAll(deltaX, deltaY)
  local db = GetDB()
  local function Move(suffix, delta)
    local prefixes = { "player", "pet", "target", "tot", "focus" }
    for _, prefix in ipairs(prefixes) do
      local value = db[prefix .. suffix]
      -- Dieselben Grenzen wie die Eingabefelder; Ziehgriffe koennen sie ueberschreiten.
      if delta > 0 then
        delta = math.min(delta, math.max(0, 1000 - value))
      else
        delta = math.max(delta, math.min(0, -1000 - value))
      end
    end
    for _, prefix in ipairs(prefixes) do
      db[prefix .. suffix] = db[prefix .. suffix] + delta
    end
  end
  Move("OffsetX", deltaX)
  Move("OffsetY", deltaY)
end

---Schaltet die eigenen Farben fuer Leben, Ressourcen und HUD-Rahmen ab und setzt sie zurueck.
function module.ResetColors()
  local db = GetDB()
  -- Kopien, damit spaetere Farbaenderungen die Standardwerte nicht veraendern.
  local function Copy(color)
    return { r = color.r, g = color.g, b = color.b }
  end
  db.useHealthColor, db.healthColor = defaults.useHealthColor, Copy(defaults.healthColor)
  db.usePowerColor, db.powerColor = defaults.usePowerColor, Copy(defaults.powerColor)
  db.useFrameColor, db.frameColor = defaults.useFrameColor, Copy(defaults.frameColor)
end

---Ergaenzt fehlende Standardwerte in CleanHudDB.arcs und migriert alte Speicherstaende.
function module.EnsureDefaults()
  -- Neue Datenbank (Erststart oder Reset): Migrationen ueberspringen, sie wuerden
  -- sonst alte Standardwerte eintragen, bevor die aktuellen ergaenzt werden.
  CleanHudDB.arcs = CleanHudDB.arcs or { dbVersion = defaults.dbVersion }
  local db = CleanHudDB.arcs
  local oldVersion = db.dbVersion or 1
  db.arcOrder = nil -- Nie einstellbare Bogenreihenfolge frueherer Versionen.
  if db.fillMode == "triangle" then
    db.fillMode = "vertical"
  end
  -- Migration: eigenes Spieler-Portrait ist seit DB-Version 2 Standard an.
  -- Muss VOR dem Merge laufen, sonst deckt der neue Default-Key die Migration.
  if oldVersion < 2 then
    db.showPlayerPortrait = true
  end
  -- Migration: globale Verschiebungen in die vier unabhaengigen Gruppen uebernehmen.
  -- Der globale Bogenabstand wird entfernt; gespeicherte Layouts behalten ihre Position.
  if oldVersion < 3 then
    local offsetX = tonumber(db.offsetX) or 0
    local offsetY = tonumber(db.offsetY) or 0
    for _, prefix in ipairs({ "player", "pet", "target", "tot" }) do
      local xKey, yKey = prefix .. "OffsetX", prefix .. "OffsetY"
      db[xKey] = (tonumber(db[xKey]) or 0) + offsetX
      db[yKey] = (tonumber(db[yKey]) or 0) + offsetY
    end
    db.offsetX, db.offsetY, db.arcGap = nil, nil, nil
  end
  -- Groessere Grunddarstellung: gespeicherte Groesse und Skalierung jeweils verdreifachen.
  if oldVersion < 4 then
    db.size = (tonumber(db.size) or 300) * 3
    db.scale = (tonumber(db.scale) or 1) * 3
  end
  if oldVersion < 7 then
    local savedSize = tonumber(db.size) or 250
    local savedScale = tonumber(db.scale) or 1
    if savedSize == 900 and savedScale == 3 then
      savedSize, savedScale = 250, 1
    end
    db.size = math.max(100, math.min(500, savedSize))
    db.scale = math.max(1, math.min(5, savedScale))
  end
  if oldVersion < 8 then
    for key, value in pairs({
      playerOffsetX = -100,
      petOffsetX = -150,
      targetOffsetX = 50,
      totOffsetX = 150,
    }) do
      if tonumber(db[key]) == 0 then db[key] = value end
    end
  end
  if oldVersion < 9 then
    if tonumber(db.playerOffsetX) == -100 then db.playerOffsetX = -75 end
    if tonumber(db.targetOffsetX) == 50 then db.targetOffsetX = 75 end
  end
  if oldVersion < 10 then
    if tonumber(db.petOffsetX) == -150 then db.petOffsetX = -175 end
    if tonumber(db.totOffsetX) == 150 then db.totOffsetX = 175 end
  end
  if oldVersion < 11 and tonumber(db.totOffsetX) == 175 then
    db.totOffsetX = 275
  end
  if oldVersion < 12 and tonumber(db.totOffsetX) == 275 then
    db.totOffsetX = 175
  end
  -- Boegen: alten Standardabstand des Ziels des Ziels ersetzen, eigene Werte behalten.
  if oldVersion < 13 then
    local radialLayout = db.fillMode == "radial" and db or db.layouts and db.layouts.radial
    if radialLayout and tonumber(radialLayout.totOffsetX) == 175 then
      radialLayout.totOffsetX = SHAPE_LAYOUTS.radial.totOffsetX
    end
  end
  -- Neuer Fokus: in vorhandenen Layouts ueber das evtl. verschobene Ziel des Ziels setzen.
  if oldVersion < 14 then
    local function PlaceFocus(layout)
      local size = tonumber(layout.size) or defaults.size
      layout.focusOffsetX = (tonumber(layout.totOffsetX) or defaults.totOffsetX) + 40
      -- Hoehe von Anzeige (55 % Groesse) und Portrait; ergibt bei Standardgroesse den
      -- Standardversatz 120. Feste Zahlen, damit die Migration unveraendert bleibt.
      layout.focusOffsetY = (tonumber(layout.totOffsetY) or defaults.totOffsetY)
        + math.floor(size * 0.62 * 0.55 + 69)
    end
    PlaceFocus(db)
    for _, layout in pairs(db.layouts or {}) do
      PlaceFocus(layout)
    end
  end
  local function Merge(target, defs)
    for key, value in pairs(defs) do
      if type(value) == "table" then
        if type(target[key]) ~= "table" then
          target[key] = {}
        end
        Merge(target[key], value)
      elseif target[key] == nil then
        target[key] = value
      end
    end
  end
  Merge(CleanHudDB.arcs, defaults)
  -- Migration: gespeicherte Altkalibrierung (0.09/0.68 bzw. 0.91/0.68) durch die
  -- aus den Texturen gemessenen Werte ersetzen, damit 100 % den Kanal voll fuellen.
  local cal = CleanHudDB.arcs.calibration
  local left, right = cal.left, cal.right
  if type(left) == "table" and left.start == 0.09 and left.finish == 0.68 and left.reverse == false then
    left.start, left.finish = 0.0783, 0.6565
  end
  if type(right) == "table" and right.start == 0.91 and right.finish == 0.68 and right.reverse == true then
    right.start, right.finish = 0.9217, 0.6565
  end
  -- Ungueltige Werte aus frueheren Slash-Befehlen auf den Standard zuruecksetzen.
  for side, sideDefaults in pairs(defaults.calibration) do
    for _, key in ipairs({ "start", "finish" }) do
      local value = cal[side][key]
      if type(value) ~= "number" or not (value >= 0 and value <= 1) then
        cal[side][key] = sideDefaults[key]
      end
    end
    if type(cal[side].reverse) ~= "boolean" then
      cal[side].reverse = sideDefaults.reverse
    end
  end
  db.dbVersion = defaults.dbVersion
end

module.Values = defaults
CleanHud.ArcHudDefaults = module
