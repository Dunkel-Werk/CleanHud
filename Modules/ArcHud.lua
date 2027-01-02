-- CleanHud: ArcHud-Modul.
-- Zeigt Lebens- und Ressourcenanzeigen der Einheiten als Balken, Kugeln oder Boegen:
-- Spieler und Begleiter links, Ziel, Ziel des Ziels und Fokus rechts.
-- Lizenzhinweise: THIRD_PARTY_LICENSES.txt.
--
-- Hinweise zur Laufzeit:
-- - Lebens- und Ressourcendaten koennen geschuetzt sein: Werte werden nie
--   arithmetisch verarbeitet, sondern direkt an StatusBar:SetValue/SetMinMaxValues,
--   an Kurven (Curves) und an FontString:SetFormattedText
--   weitergegeben.
-- - Bogenfuellung: SVG-Texturen mit Radialfuellung und Kalibrierung pro Seite.
--   Feather bleibt auf 0, da ein positiver Wert sichtbare Luecken an den
--   Bogenenden erzeugt.
-- - Kalibrierung live justierbar: /cleanhud calib left|right start|finish|reverse <wert>.
-- - Texturen liegen in CleanHud\media; alle HUD-Elemente sind SVG-Dateien.
-- - Ziel des Ziels: kleines Bogenpaar (55 %) und Mini-Portrait rechts neben den Zielboegen.
-- - Fokus: gleiche Groesse und Seite wie Ziel des Ziels, im Standard rechts darueber.

local module = {}
local L = CleanHud.L

local SVG_MEDIA = "Interface/AddOns/CleanHud/media/"
local PORTRAIT_RING_SVG = SVG_MEDIA .. "portrait_ring.svg"
local TEXTURE_SIZE = 256
local RING_RADIUS = { outer = 124 / TEXTURE_SIZE, inner = 110 / TEXTURE_SIZE }
local BAR_WIDTH = 22
local BAR_WIDTH_SCALE = 300
local BAR_PAIR_GAP = 2
local ARC_END = 0.41
local PET_SCALE = 0.8
local TOT_SCALE = 0.55
local TOT_MARGIN = 10
local TEXT_LABEL_WIDTH, TEXT_LABEL_GAP, TEXT_SCREEN_MARGIN = 68, 5, 6
local BAR_TEXT_GAP = 3
-- Goldene Rahmen beim Positionieren: Abstand zum Element und angenommene Breite der Werte.
-- Um diese Breite wird auch der Ankerpunkt bei abweichender Textausrichtung versetzt.
local OUTLINE_PADDING, OUTLINE_VALUE_WIDTH = 3, 36
local TEXT_STACK_LINE_HEIGHT, TEXT_STACK_GAP = 11, 3
local AURA_ICON_SIZE, AURA_ICON_GAP, AURA_ICON_LIMIT = 18, 1, 6
local MENU_BUTTON_SIZE = 14

local POWER_COLORS = {
  MANA = { 0.24, 0.52, 1.00 },
  RAGE = { 0.86, 0.22, 0.20 },
  ENERGY = { 1.00, 0.80, 0.26 },
  FOCUS = { 1.00, 0.56, 0.26 },
  RUNIC_POWER = { 0.22, 0.80, 1.00 },
}
local DEFAULT_POWER_COLOR = { 0.75, 0.75, 0.80 }

local RING_COLORS = {
  -- Dieselben Metalle faerben Ring und Lorbeerkranz um das Portrait.
  -- Selten: Silber, Elite/Worldboss: Gold, seltene Elitegegner: Roségold.
  rare = { 0.78, 0.84, 0.92 },
  elite = { 1.00, 0.72, 0.24 },
  worldboss = { 1.00, 0.72, 0.24 },
  rareelite = { 0.92, 0.52, 0.40 },
}
local DEFAULT_RING_COLOR = { 0.55, 0.55, 0.60 }
-- Skalenmarken ohne eigene Rahmenfarbe.
local MARKS_COLOR = { r = 1, g = 0.988, b = 0.882 }
local MARKS_ALPHA = 0.45

local EMPTY_AT_REST = { RAGE = true, RUNIC_POWER = true }

-- Vier Bogenpositionen (links aussen/innen, rechts innen/aussen), Reihenfolge konfigurierbar.
local ARC_SLOTS = { { "left", "outer" }, { "left", "inner" }, { "right", "inner" }, { "right", "outer" } }
local ARC_KEYS = { "myPower", "myHealth", "targetHealth", "targetPower" }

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
  arcOrder = table.concat(ARC_KEYS, ","),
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

-- UI-Referenzen bleiben lokal und werden nicht global sichtbar.
local frame = nil
local groups = {}
local portraits = {}
local portraitLayouts = {}
local ringSVGStatusReported = false
local clicks = {}
local menuButtons = {}
local clickPending = false
local petShown = false
local editMode = false
-- Dauerhafte Vorschau, solange der Positions-Tab offen ist.
local previewMode = false
local dragEntries = {}
local issecretvalue = issecretvalue or function()
  return false
end

---Liefert den Modul-DB-Zweig.
local function GetDB()
  return CleanHudDB.arcs
end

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
function module:SetFillMode(mode)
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

---Setzt Groesse und Positionen der aktiven Form auf deren Standard zurueck.
function module:ResetLayout()
  local db = GetDB()
  local mode = db.fillMode == "linear" and "vertical" or db.fillMode
  for key, value in pairs(DefaultLayout(mode)) do
    db[key] = value
  end
end

-- Ergaenzt fehlende Standardwerte in CleanHudDB.arcs.
local function EnsureDefaults()
  -- Neue Datenbank (Erststart oder Reset): Migrationen ueberspringen, sie wuerden
  -- sonst alte Standardwerte eintragen, bevor die aktuellen ergaenzt werden.
  CleanHudDB.arcs = CleanHudDB.arcs or { dbVersion = defaults.dbVersion }
  local db = CleanHudDB.arcs
  local oldVersion = db.dbVersion or 1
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
      -- Hoehe von Anzeige und Portrait; ergibt bei Standardgroesse den Standardversatz 120.
      layout.focusOffsetY = (tonumber(layout.totOffsetY) or defaults.totOffsetY)
        + math.floor(size * 0.62 * TOT_SCALE + 69)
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

local curves = {}

local function ColorCurve(points, curveType)
  local curve = C_CurveUtil.CreateColorCurve()
  curve:SetType(curveType or Enum.LuaCurveType.Linear)
  for _, p in ipairs(points) do
    curve:AddPoint(p[1], CreateColor(p[2], p[3], p[4], p[5] or 1))
  end
  return curve
end

---Baut/aktualisiert die Farb- und Alpha-Kurven (Idle-Fade haengt an idleAlpha).
function module:BuildCurves()
  local db = GetDB()
  local idle = db.idleAlpha
  local healthColor = db.healthColor
  curves.healthColor = ColorCurve({
    { 0.00, 0.85, 0.20, 0.18 },
    { 0.35, 0.95, 0.62, 0.20 },
    { 0.70, 0.46, 0.80, 0.36 },
    { 1.00, 0.36, 0.79, 0.43 },
  })
  curves.customHealthColor = ColorCurve({
    { 0.00, healthColor.r, healthColor.g, healthColor.b },
    { 1.00, healthColor.r, healthColor.g, healthColor.b },
  }, Enum.LuaCurveType.Step)
  curves.fadeFull = ColorCurve({ { 0, 1, 1, 1, 1 }, { 0.995, 1, 1, 1, idle } }, Enum.LuaCurveType.Step)
  curves.fadeEmpty = ColorCurve({ { 0, 1, 1, 1, idle }, { 0.005, 1, 1, 1, 1 } }, Enum.LuaCurveType.Step)
end

local function Alpha(colorResult)
  local _, _, _, a = colorResult:GetRGBA()
  return a
end

local SVG_RETRY_DELAYS = { 0.15, 0.5, 1.25 }

local function LoadSVGTexture(texture, path)
  local svgSetMethod = texture and texture.SetSVG
  if not svgSetMethod then
    return false
  end
  local ok, success = pcall(svgSetMethod, texture, path)
  return ok and success == true
end

local function SetSVGTexture(texture, path, onComplete)
  if not texture or not texture.SetSVG then
    CleanHud.DebugAsset("SVG", path, false)
    if onComplete then onComplete(false) end
    return false
  end
  local generation = (texture.svgLoadGeneration or 0) + 1
  texture.svgLoadGeneration = generation
  local retries = 0
  local succeeded = LoadSVGTexture(texture, path)
  CleanHud.DebugAsset("SVG", path, succeeded)
  if succeeded then
    if onComplete then onComplete(true) end
    return true
  end

  local function Retry()
    if texture.svgLoadGeneration ~= generation then
      return
    end
    local retrySucceeded = LoadSVGTexture(texture, path)
    CleanHud.DebugAsset("SVG", path, retrySucceeded)
    if retrySucceeded then
      if onComplete then onComplete(true) end
      return
    end
    retries = retries + 1
    local delay = SVG_RETRY_DELAYS[retries]
    if delay and C_Timer and C_Timer.After then
      C_Timer.After(delay, Retry)
    elseif onComplete then
      onComplete(false)
    end
  end

  if C_Timer and C_Timer.After then
    retries = 1
    C_Timer.After(SVG_RETRY_DELAYS[retries], Retry)
  elseif onComplete then
    onComplete(false)
  end
  return succeeded
end

-- Ausschnittrahmen fuer Balken und Kugeln: die SVG behaelt immer ihre volle Groesse,
-- sichtbar ist nur der Teil bis zum Fuellstand der StatusBar.
local function CreateBarClip(statusBar, arc)
  local clip = CreateFrame("Frame", nil, statusBar)
  clip:SetClipsChildren(true)
  clip:EnableMouse(false)
  clip:Hide()
  clip.texture = clip:CreateTexture(nil, "ARTWORK")
  clip.texture:SetAllPoints(arc)
  statusBar.clip = clip
end

-- Setzt die SVG-Fuellung einer StatusBar (Balken und Kugeln). Die StatusBar verarbeitet
-- die (evtl. geschuetzten) Werte selbst; ihre unsichtbare Fuelltextur gibt nur
-- die Oberkante des Ausschnitts vor, in Lua wird nichts berechnet.
local function SetStatusBarSVG(statusBar, path)
  local clip = statusBar.clip
  statusBar.svgTexture = nil
  statusBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  statusBar:SetOrientation("VERTICAL")
  local fill = statusBar:GetStatusBarTexture()
  fill:SetAlpha(0)
  clip:ClearAllPoints()
  clip:SetPoint("BOTTOMLEFT", statusBar, "BOTTOMLEFT")
  clip:SetPoint("TOPRIGHT", fill, "TOPRIGHT")
  SetSVGTexture(clip.texture, path)
  statusBar.clippedTexture = clip.texture
  clip:Show()
end

local function SetStatusBarVertexColor(statusBar, red, green, blue, alpha)
  local texture = statusBar.svgTexture or statusBar.clippedTexture
  if not texture then
    return false
  end
  texture:SetVertexColor(red, green, blue, alpha)
  return true
end

-- Vektorebene fuer Rahmen, Marken, Glanz und Lorbeerkranz. VectorGraphics zeichnet
-- direkt in Bildschirmaufloesung, kann aber nicht radial fuellen; deshalb liegt der
-- Rahmen darin und verdeckt die groeberen Kanten von Hintergrund und Fuellung.
-- Fehlt die API, dient eine normale Textur als Ersatz.
local function CreateVectorLayer(parent, subLevel)
  local layer
  if parent.CreateVectorGraphics then
    local ok, result = pcall(parent.CreateVectorGraphics, parent, nil, "OVERLAY", nil, subLevel)
    if ok and result and result.SetVertexColor then
      layer = result
    end
  end
  layer = layer or parent:CreateTexture(nil, "OVERLAY", nil, subLevel)
  layer:Hide()
  return layer
end

-- Auch vom Minimap-Rahmen genutzt.
module.SetSVGTexture = SetSVGTexture
module.CreateVectorLayer = CreateVectorLayer

-- Ein Arc: Bogen-SVGs fuellen radial, Balken- und Kugel-SVGs ueber einen
-- Ausschnittrahmen.
-- Der SVG-Parser des Clients kennt den Pfadbefehl "A" (elliptischer Bogen) nicht.
-- Rundungen in den SVG-Dateien muessen daher aus Bezierkurven ("C") bestehen.
local function CreateArc(parent, name)
  local arc = CreateFrame("Frame", "CleanHudArc" .. name, parent)
  arc:SetAllPoints()
  arc:EnableMouse(false)
  local track = arc:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  local prediction = CreateFrame("StatusBar", nil, arc)
  prediction:SetAllPoints()
  prediction:SetMinMaxValues(0, 1)
  prediction:SetValue(0)
  local bar = CreateFrame("StatusBar", nil, arc)
  bar:SetAllPoints()
  bar:SetMinMaxValues(0, 1)
  bar:SetValue(0)
  prediction:SetFrameLevel(arc:GetFrameLevel() + 1)
  bar:SetFrameLevel(prediction:GetFrameLevel() + 1)
  CreateBarClip(prediction, arc)
  CreateBarClip(bar, arc)
  -- Der aktuelle Wert liegt immer ueber der Heilvorschau.
  prediction.clip:SetFrameLevel(prediction:GetFrameLevel())
  bar.clip:SetFrameLevel(bar:GetFrameLevel() + 1)
  arc.track = track
  arc.prediction = prediction
  arc.bar = bar
  arc.svgPrediction = arc:CreateTexture(nil, "ARTWORK", nil, 1)
  arc.svgPrediction:SetAllPoints(arc)
  arc.svgPrediction:Hide()
  arc.svgBar = arc:CreateTexture(nil, "ARTWORK", nil, 2)
  arc.svgBar:SetAllPoints(arc)
  arc.svgBar:Hide()
  -- Rahmen und Glanz liegen ueber den Fuellungen beider Arcs einer Gruppe.
  local overlay = CreateFrame("Frame", nil, arc)
  overlay:SetAllPoints(arc)
  overlay:EnableMouse(false)
  overlay:SetFrameLevel(bar.clip:GetFrameLevel() + 1)
  arc.rim = CreateVectorLayer(overlay, 0)
  arc.rim:SetAllPoints(arc)
  -- Skalenmarken liegen getrennt, weil sie im Standard eine andere Farbe als der Rahmen haben.
  arc.marks = CreateVectorLayer(overlay, 1)
  arc.marks:SetAllPoints(arc)
  arc.gloss = CreateVectorLayer(overlay, 2)
  bar.predictionBar = prediction
  arc.isHealth = false
  return arc
end

-- Setzt den Kugelglanz auf den Stand von Sonne oder Mond. Der Himmel ist fuer
-- Addons nicht auslesbar; Grundlage ist die Serverzeit mit Sonnenaufgang um 6
-- und Sonnenuntergang um 18 Uhr. Beide ziehen von links ueber oben nach rechts.
local function PlaceGloss(arc)
  local hour, minute = GetGameTime()
  local time = (hour or 12) + (minute or 0) / 60
  local isDay = time >= 6 and time < 18
  local angle = ((time - (isDay and 6 or 18)) % 24) / 12 * math.pi
  local height = math.sin(angle)
  local dimension = arc:GetWidth()
  arc.gloss:ClearAllPoints()
  arc.gloss:SetSize(dimension * 0.52, dimension * 0.52)
  arc.gloss:SetPoint("CENTER", arc, "CENTER",
    -math.cos(angle) * dimension * 0.24, (0.05 + height * 0.19) * dimension)
  if isDay then
    -- Morgens und abends orange, mittags fast weiss.
    arc.gloss:SetVertexColor(1, 0.72 + 0.25 * height, 0.42 + 0.48 * height)
  else
    arc.gloss:SetVertexColor(0.74, 0.84, 1)
  end
  -- Am Horizont ausblenden, damit der Wechsel zwischen Sonne und Mond nicht springt.
  arc.gloss:SetAlpha(math.min(1, height / 0.25) * (isDay and 1 or 0.65))
end

-- Faerbt Rahmen und Skalenmarken (beide weiss) in der eigenen Farbe. Ohne eigene Farbe
-- ist der Rahmen grau, die Marken sind hell und durchscheinend.
local function ApplyRimColor(arc)
  local db = GetDB()
  local custom = db.useFrameColor and db.frameColor
  local rimColor = custom or defaults.frameColor
  local marksColor = custom or MARKS_COLOR
  arc.rim:SetVertexColor(rimColor.r, rimColor.g, rimColor.b, 1)
  arc.marks:SetVertexColor(marksColor.r, marksColor.g, marksColor.b, 1)
  -- Eigene Farben decken voll, sonst waeren dunkle Toene kaum zu sehen.
  arc.marks:SetAlpha(custom and 1 or MARKS_ALPHA)
end

---Faerbt Rahmen und Skalenmarken aller Lebens- und Ressourcenanzeigen neu, ohne das Layout aufzubauen.
function module.ApplyFrameColor()
  for _, group in pairs(groups) do
    ApplyRimColor(group.health)
    ApplyRimColor(group.power)
  end
end

-- Legt einen Arc auf Seite/Ring und verschiebt ihn horizontal um x (px).
local function PlaceArc(arc, side, ring, x, size)
  local mode = GetDB().fillMode
  if mode == "linear" then mode = "vertical" end -- alter Speicherstand
  arc.side, arc.ring = side, ring
  ApplyRimColor(arc)
  -- Balken: Rahmen und Marken sind wie der Hintergrund breiter als der Arc.
  local outline = mode == "vertical" and arc.track or arc
  arc.rim:ClearAllPoints()
  arc.rim:SetAllPoints(outline)
  arc.marks:ClearAllPoints()
  arc.marks:SetAllPoints(outline)
  if mode == "sphere" or mode == "vertical" then
    arc.prediction:Show()
    arc.bar:Show()
    arc.svgPrediction:Hide()
    arc.svgBar:Hide()
    arc.rim:Hide()
    arc.marks:Hide()
    if mode == "sphere" then
      -- Beide Haelften teilen sich Hintergrund und Rahmen (Leben) sowie Glanz (Ressource).
      local half = arc.isHealth and "left" or "right"
      SetStatusBarSVG(arc.prediction, SVG_MEDIA .. "orb_fill_" .. half .. ".svg")
      SetStatusBarSVG(arc.bar, SVG_MEDIA .. "orb_fill_" .. half .. ".svg")
      arc.track:SetShown(arc.isHealth)
      if arc.isHealth then
        SetSVGTexture(arc.track, SVG_MEDIA .. "orb_track.svg")
        SetSVGTexture(arc.rim, SVG_MEDIA .. "orb_rim.svg")
        SetSVGTexture(arc.marks, SVG_MEDIA .. "orb_marks.svg")
        arc.rim:Show()
        arc.marks:Show()
        arc.gloss:Hide()
      else
        SetSVGTexture(arc.gloss, SVG_MEDIA .. "orb_gloss.svg")
        arc.gloss:Show()
      end
    else
      arc.track:Show()
      SetSVGTexture(arc.track, SVG_MEDIA .. "bar_track.svg")
      SetSVGTexture(arc.rim, SVG_MEDIA .. "bar_rim.svg")
      SetSVGTexture(arc.marks, SVG_MEDIA .. "bar_marks.svg")
      arc.rim:Show()
      arc.marks:Show()
      SetStatusBarSVG(arc.prediction, SVG_MEDIA .. "bar_fill.svg")
      SetStatusBarSVG(arc.bar, SVG_MEDIA .. "bar_fill.svg")
      arc.gloss:Hide()
    end
  else
    arc.track:Show()
    arc.track:SetAllPoints(arc)
    local suffix = side .. "_" .. ring .. ".svg"
    SetSVGTexture(arc.track, SVG_MEDIA .. "arc_track_" .. suffix)
    SetSVGTexture(arc.svgPrediction, SVG_MEDIA .. "arc_fill_" .. suffix)
    SetSVGTexture(arc.svgBar, SVG_MEDIA .. "arc_fill_" .. suffix)
    SetSVGTexture(arc.rim, SVG_MEDIA .. "arc_rim_" .. suffix)
    SetSVGTexture(arc.marks, SVG_MEDIA .. "arc_marks_" .. suffix)
    arc.marks:Show()
    arc.svgPrediction:SetRadialProgressBarPercent(0)
    arc.svgBar:SetRadialProgressBarPercent(0)
    arc.prediction.svgTexture = arc.svgPrediction
    arc.bar.svgTexture = arc.svgBar
    arc.prediction.clippedTexture = nil
    arc.bar.clippedTexture = nil
    arc.prediction:Hide()
    arc.bar:Hide()
    arc.svgPrediction:Show()
    arc.svgBar:Show()
    arc.rim:Show()
    arc.gloss:Hide()
  end
  arc:ClearAllPoints()
  if mode == "vertical" then
    local sign = side == "left" and -1 or 1
    local width, height = BAR_WIDTH * size / BAR_WIDTH_SCALE, size * 0.62
    local centerDistance = width + BAR_PAIR_GAP
    local offset = (ring == "outer" and centerDistance or -centerDistance) / 2
    local centerX = sign * offset
    arc:SetSize(width, height)
    arc.track:ClearAllPoints()
    arc.track:SetSize(width * (26 / 22), height)
    arc.track:SetPoint("CENTER", arc, "CENTER")
    arc.x = centerX
    arc:SetPoint("CENTER", arc:GetParent(), "CENTER", centerX, 0)
  elseif mode == "sphere" then
    local dimension = math.max(24, size * 0.56)
    local centerX = 0
    arc:SetSize(dimension, dimension)
    arc.track:SetAllPoints(arc)
    arc.x = centerX
    arc:SetPoint("CENTER", arc:GetParent(), "CENTER", centerX, 0)
    if not arc.isHealth then PlaceGloss(arc) end
  else
    arc:SetSize(size, size)
    arc.x = x
    arc:SetPoint("CENTER", arc:GetParent(), "CENTER", x, 0)
  end
end

local function CreateText(parent)
  local text = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  text:SetJustifyH("CENTER")
  text:SetJustifyV("MIDDLE")
  text:SetShadowOffset(1, -1)
  text:SetShadowColor(0, 0, 0, 0.9)
  return text
end

-- Punkt auf einem Arc-Ende (f = Rundungsfraktion), bezogen auf das Zentrum.
local function EndPoint(side, ring, f, size)
  local t = f * 2 * math.pi
  local r = RING_RADIUS[ring] * size
  local x, y = r * math.sin(t), -r * math.cos(t)
  return side == "left" and -x or x, y
end

---Wendet den Fuell-Modus an: radial mit Kalibrierung, sonst linear.
---Feather kommt aus der DB (Default 0) — siehe Dateikopf.
function module.ApplyBarFill(bar, side)
  local db = GetDB()
  local function Apply(barToApply)
    local mode = db.fillMode == "linear" and "vertical" or db.fillMode
    local radialTexture = mode == "radial" and barToApply.svgTexture
    if radialTexture then
      local cal = db.calibration[side]
      radialTexture:SetRadialProgressBarStartOffset(cal.start)
      radialTexture:SetRadialProgressBarEndOffset(cal.finish)
      radialTexture:SetRadialProgressBarReverse(cal.reverse)
      radialTexture:SetRadialProgressBarFeather(db.fillFeather)
    else
      local texture = barToApply:GetStatusBarTexture()
      if barToApply.SetRenderMode and Enum.StatusBarRenderMode then
        barToApply:SetRenderMode(Enum.StatusBarRenderMode.Linear)
      end
      if texture and texture.ClearRadialProgressBar then
        texture:ClearRadialProgressBar()
      end
      barToApply:SetOrientation("VERTICAL")
    end
  end
  Apply(bar)
  if bar.predictionBar then
    Apply(bar.predictionBar)
  end
end

-- Eine Seite: zwei Arcs (Leben innen, Kraft aussen) plus zwei Zahlen.
local function CreateSide(parent, prefix)
  local group = CreateFrame("Frame", "CleanHudSide" .. prefix, parent)
  group:SetAllPoints()
  group:EnableMouse(false)
  group.prefix = prefix
  group.health = CreateArc(group, prefix .. "Health")
  group.power = CreateArc(group, prefix .. "Power")
  group.health.isHealth = true
  group.healthText = CreateText(group.health)
  group.powerText = CreateText(group.power)
  return group
end

-- Leben und Kraft teilen sich eine Spalte und werden vertikal gestapelt.
local function PlaceTextPair(firstText, firstArc, secondText, secondArc, preferLeft,
    offsetX, offsetY, firstOffsetX, firstOffsetY, secondOffsetX, secondOffsetY)
  local firstCenterX = firstArc:GetCenter()
  local secondCenterX = secondArc:GetCenter()
  if not firstCenterX or not secondCenterX then
    return
  end
  local pairCenterX = (firstCenterX + secondCenterX) / 2
  local arcScale = firstArc:GetEffectiveScale()
  local uiScale = UIParent:GetEffectiveScale()
  local scaleRatio = arcScale / uiScale
  local textWidth = TEXT_LABEL_WIDTH * firstText:GetEffectiveScale() / uiScale
  local screenPairCenterX = pairCenterX * scaleRatio
  local mode = GetDB().fillMode
  local isSphere = mode == "sphere"
  local isVertical = mode == "vertical" or mode == "linear"
  local sphereTextOffset = firstArc:GetWidth() * 0.47 + 4
  local pairHalfWidth = math.max(
    math.abs(firstCenterX - pairCenterX) + firstArc:GetWidth() / 2,
    math.abs(secondCenterX - pairCenterX) + secondArc:GetWidth() / 2)
  local textGap = isVertical and (pairHalfWidth + TEXT_LABEL_GAP)
    or (isSphere and sphereTextOffset or TEXT_LABEL_GAP)
  local leftRightEdge = screenPairCenterX - textGap * scaleRatio
  local rightLeftEdge = screenPairCenterX + textGap * scaleRatio
  local screenWidth = UIParent:GetWidth()
  local leftFits = leftRightEdge - textWidth >= TEXT_SCREEN_MARGIN
  local rightFits = rightLeftEdge + textWidth <= screenWidth - TEXT_SCREEN_MARGIN
  local useLeft
  if isSphere and firstArc.side == "left" and leftFits then
    useLeft = true
  elseif isSphere and firstArc.side == "right" and rightFits then
    useLeft = false
  elseif preferLeft and leftFits then
    useLeft = true
  elseif not preferLeft and rightFits then
    useLeft = false
  elseif leftFits then
    useLeft = true
  elseif rightFits then
    useLeft = false
  else
    local leftSpace = leftRightEdge - textWidth - TEXT_SCREEN_MARGIN
    local rightSpace = screenWidth - TEXT_SCREEN_MARGIN - rightLeftEdge - textWidth
    useLeft = leftSpace > rightSpace or (leftSpace == rightSpace and preferLeft)
  end

  local db = GetDB()
  local firstMode = db["text" .. firstArc:GetParent().prefix .. "Health"]
  local secondMode = db["text" .. secondArc:GetParent().prefix .. "Power"]
  local function LineCount(textMode)
    if textMode == "both" then return 2 end
    if textMode == "none" then return 0 end
    return 1
  end
  local lineCount = LineCount(firstMode) + LineCount(secondMode)
  if lineCount == 0 then
    -- Beide Werte aus: Die Ziehgriffe bleiben sichtbar, daher je eine Zeile freihalten.
    lineCount = 2
  end
  local stackOffset = TEXT_STACK_LINE_HEIGHT * lineCount / 4 + TEXT_STACK_GAP / 2
  -- Eigene Ausrichtung je Wert. Weicht sie von der automatischen ab, wechselt der Anker
  -- auf die andere Textseite; der Versatz haelt den Textblock dabei etwa an seiner Stelle.
  local function ApplyAlignment(text, key)
    local alignment = db[string.lower(firstArc:GetParent().prefix) .. key]
    local alignRight = useLeft
    if alignment == "left" then
      alignRight = false
    elseif alignment == "right" then
      alignRight = true
    end
    text.growLeft = alignRight
    text:SetJustifyH(alignRight and "RIGHT" or "LEFT")
    local shift = 0
    if alignRight ~= useLeft then
      shift = useLeft and -OUTLINE_VALUE_WIDTH or OUTLINE_VALUE_WIDTH
    end
    return alignRight and "RIGHT" or "LEFT", shift
  end
  local firstAnchor, firstShift = ApplyAlignment(firstText, "HealthAlign")
  local secondAnchor, secondShift = ApplyAlignment(secondText, "PowerAlign")
  local firstX = offsetX + firstOffsetX + firstShift
  local secondX = offsetX + secondOffsetX + secondShift
  local proximity
  if isVertical then
    proximity = 0
  elseif isSphere then
    proximity = sphereTextOffset
  else
    proximity = math.max(
      RING_RADIUS[firstArc.ring] * firstArc:GetWidth(),
      RING_RADIUS[secondArc.ring] * secondArc:GetWidth()) * 0.70
  end
  local barDirection = firstArc.side == "right" and 1 or -1
  local desiredAnchorX
  if isVertical then
    local leftEdge = math.min(
      firstCenterX - firstArc:GetWidth() / 2,
      secondCenterX - secondArc:GetWidth() / 2)
    local rightEdge = math.max(
      firstCenterX + firstArc:GetWidth() / 2,
      secondCenterX + secondArc:GetWidth() / 2)
    desiredAnchorX = useLeft and (leftEdge - TEXT_LABEL_GAP) or (rightEdge + TEXT_LABEL_GAP)
  elseif isSphere then
    desiredAnchorX = pairCenterX + (useLeft and -proximity or proximity)
  else
    desiredAnchorX = pairCenterX + (useLeft and -TEXT_LABEL_GAP or TEXT_LABEL_GAP)
      + barDirection * proximity
  end
  firstText:SetWidth(TEXT_LABEL_WIDTH)
  secondText:SetWidth(TEXT_LABEL_WIDTH)
  firstText:ClearAllPoints()
  secondText:ClearAllPoints()
  if isVertical then
    local edgeArc
    local edgePoint
    local xOffset
    if useLeft then
      edgeArc = firstCenterX < secondCenterX and firstArc or secondArc
      edgePoint = "LEFT"
      xOffset = -BAR_TEXT_GAP
    else
      edgeArc = firstCenterX > secondCenterX and firstArc or secondArc
      edgePoint = "RIGHT"
      xOffset = BAR_TEXT_GAP
    end
    firstText:SetPoint(firstAnchor, edgeArc, edgePoint,
      xOffset + firstX, stackOffset + offsetY + firstOffsetY)
    secondText:SetPoint(secondAnchor, edgeArc, edgePoint,
      xOffset + secondX, -stackOffset + offsetY + secondOffsetY)
    local edgeX = edgeArc.x + (useLeft and -1 or 1) * edgeArc:GetWidth() / 2 + xOffset
    firstText.edgeX, secondText.edgeX = edgeX + firstX, edgeX + secondX
  else
    firstText:SetPoint(firstAnchor, firstArc, "CENTER",
      desiredAnchorX - firstCenterX + firstX, stackOffset + offsetY + firstOffsetY)
    secondText:SetPoint(secondAnchor, secondArc, "CENTER",
      desiredAnchorX - secondCenterX + secondX, -stackOffset + offsetY + secondOffsetY)
    firstText.edgeX = firstArc.x + desiredAnchorX - firstCenterX + firstX
    secondText.edgeX = secondArc.x + desiredAnchorX - secondCenterX + secondX
  end
  -- Lage relativ zur Gruppenmitte fuer die Positionsrahmen merken. Textmasse sind bei
  -- geschuetzten Werten nicht auslesbar, deshalb zaehlt nur die Zeilenzahl.
  firstText.centerY = stackOffset + offsetY + firstOffsetY
  secondText.centerY = -stackOffset + offsetY + secondOffsetY
  firstText.lineCount, secondText.lineCount = LineCount(firstMode), LineCount(secondMode)
end

local function LoadPortraitRing(ring)
  SetSVGTexture(ring, PORTRAIT_RING_SVG, function(succeeded)
    if ringSVGStatusReported then
      return
    end
    ringSVGStatusReported = true
    local statusKey = succeeded and "portrait_ring_svg_file_loaded" or "portrait_ring_svg_file_failed"
    CleanHud.Debug(statusKey)
  end)
end

-- Rundes Portrait mit Rahmen und Stufenanzeige; die Groesse ist frei waehlbar.
local function CreatePortrait(parent, prefix, holderSize)
  local holder = CreateFrame("Frame", "CleanHud" .. prefix .. "Portrait", parent)
  holder:SetSize(holderSize, holderSize)
  holder:EnableMouse(false)
  local portrait = holder:CreateTexture(nil, "ARTWORK")
  portrait:SetPoint("CENTER")
  portrait:SetSize(holderSize - 6, holderSize - 6)
  local ring = holder:CreateTexture(nil, "OVERLAY")
  -- Der Ring umschliesst das Portrait: innerer SVG-Radius 475 von 512.
  -- 1 % Ueberlappung verdeckt die Portraitkante und vermeidet einen Spalt.
  local ringSize = (holderSize - 6) * 512 / 475 * 0.99
  ring:SetPoint("CENTER", portrait, "CENTER")
  ring:SetSize(ringSize, ringSize)
  LoadPortraitRing(ring)
  local laurel = CreateVectorLayer(holder, 7)
  -- Der Zweig (Radius 368 von 1024) liegt auf der Ringmitte (Radius 490 von
  -- 1024); die inneren Blaetter ragen dadurch ueber das Portrait.
  local laurelSize = ringSize * 490 / 368
  laurel:SetPoint("CENTER", ring, "CENTER")
  laurel:SetSize(laurelSize, laurelSize)
  SetSVGTexture(laurel, SVG_MEDIA .. "portrait_laurel.svg")
  local level = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  level:SetSize(holderSize, 14)
  level:SetJustifyH("CENTER")
  level:SetJustifyV("MIDDLE")
  -- Unter dem Portrait zentrieren und etwas Luft zum Ring lassen.
  level:SetPoint("TOP", holder, "BOTTOM", 0, -6)
  level:SetShadowOffset(1, -1)
  level:SetShadowColor(0, 0, 0, 1)
  holder.portrait = portrait
  holder.ring = ring
  holder.laurel = laurel
  holder.level = level
  holder.auras = {}
  return holder
end

local function ApplyPortraitClassification(holder, unit)
  local classification = UnitClassification(unit)
  local color = RING_COLORS[classification]
  if color then
    holder.ring:SetVertexColor(color[1], color[2], color[3], 1)
    holder.ring:Show()
    holder.laurel:SetVertexColor(color[1], color[2], color[3], 1)
    holder.laurel:Show()
  else
    holder.laurel:Hide()
    local red, green, blue, alpha = UnitSelectionColor(unit)
    if red and green and blue then
      holder.ring:SetVertexColor(red, green, blue, alpha or 1)
    else
      holder.ring:SetVertexColor(DEFAULT_RING_COLOR[1], DEFAULT_RING_COLOR[2], DEFAULT_RING_COLOR[3], 1)
    end
    holder.ring:Show()
  end
end

local function UpdatePlayerCombatRing()
  local holder = portraits.player
  if not holder then return end
  local inCombat = InCombatLockdown() or UnitAffectingCombat("player")
  if inCombat then
    holder.ring:SetVertexColor(1, 0.08, 0.08, 1)
    if holder.combatPulse and not holder.combatPulse:IsPlaying() then
      holder.combatPulse:Play()
    end
  else
    if holder.combatPulse and holder.combatPulse:IsPlaying() then
      holder.combatPulse:Stop()
    end
    holder.ring:SetAlpha(1)
    ApplyPortraitClassification(holder, "player")
  end
end

local function UpdateTargetThreat()
  local text = portraits.target and portraits.target.threat
  if not text then return end
  if previewMode then
    -- Fester Wert, damit die Anzeige auch ohne Ziel positionierbar ist.
    text:SetFormattedText("%d %%", 50)
    text:SetTextColor(0.5, 0.5, 0)
    text:SetShown(GetDB().showTarget)
    return
  end
  -- Der skalierte Wert beruecksichtigt die Entfernung zum Gegner: Erst bei 100
  -- wechselt er das Ziel. Der Rohwert bezieht sich nur auf die Bedrohung des
  -- aktuellen Ziels und erreicht 100 daher schon vor dem Wechsel.
  local ok, _, _, scaledPercentage = pcall(UnitDetailedThreatSituation, "player", "target")
  if not ok or issecretvalue(scaledPercentage) then
    text:Hide()
    return
  end
  -- Ohne Eintrag in der Bedrohungsliste liefert die API nil. Status 0 heisst
  -- dagegen nur "weniger als das aktuelle Ziel" und hat einen gueltigen Wert.
  if not scaledPercentage then
    if UnitExists("target") and UnitCanAttack("player", "target") then
      text:SetFormattedText("%d %%", 0)
      text:SetTextColor(0, 1, 0)
      text:Show()
    else
      text:Hide()
    end
    return
  end
  -- Abrunden, damit 100 % nicht vor dem tatsaechlichen Zielwechsel erscheint.
  local percentage = math.floor(scaledPercentage)
  percentage = math.max(0, math.min(100, percentage))
  text:SetFormattedText("%d %%", percentage)
  text:SetTextColor(percentage / 100, 1 - percentage / 100, 0)
  text:Show()
end

local function PlaceTargetThreat()
  local text = portraits.target and portraits.target.threat
  if not text then return end
  local db = GetDB()
  text:ClearAllPoints()
  text:SetPoint("TOP", portraits.target, "BOTTOM", db.targetThreatOffsetX or 0,
    -26 + (db.targetThreatOffsetY or 0))
  UpdateTargetThreat()
end

-- Kleine Aura-Icons neben den Portraits. Ziel: hilfreiche und schaedliche
-- Auren; Spieler: ausschliesslich schaedliche Auren.
-- parent: abweichender Elternrahmen, damit Auren bei ausgeblendetem Portrait sichtbar bleiben.
local function CreateAuraContainer(holder, unit, filter, key, y, parent)
  if C_AddOns and C_AddOns.LoadAddOn then
    pcall(C_AddOns.LoadAddOn, "Blizzard_AuraContainer")
  end
  if not CreateFrame or not AuraContainerSortMethod or not AuraContainerSortDirection then
    return nil
  end
  local ok, container = pcall(CreateFrame, "AuraContainer", nil, parent or holder, "CustomAuraContainerTemplate")
  if not ok or not container then
    return nil
  end
  container:SetFrameLevel(holder:GetFrameLevel() + 1)
  container:SetSize(1, 1)
  if container.SetFlowLayoutAnchorPoint then
    container:SetFlowLayoutAnchorPoint("BOTTOMLEFT")
  end
  if container.SetFlowLayoutGrowthDirection then
    container:SetFlowLayoutGrowthDirection(1, 1)
  end
  if container.SetFlowLayoutAxis and AnchorUtil and AnchorUtil.FlowLayoutAxis then
    container:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal)
  end
  if container.SetFlowLayoutPadding then
    container:SetFlowLayoutPadding(0, 0, 0, 0)
  end
  container:ClearAllPoints()
  container:SetPoint("BOTTOM", holder, "TOP", 0, y)
  container:AddAuraGroup(key, filter, {
    maxFrameCount = AURA_ICON_LIMIT,
    sortMethod = AuraContainerSortMethod.Default,
    sortDirection = AuraContainerSortDirection.Normal,
    layout = {
      elementWidth = AURA_ICON_SIZE,
      elementHeight = AURA_ICON_SIZE,
      elementSpacing = AURA_ICON_GAP,
      lineSpacing = AURA_ICON_GAP,
    },
    initializeFrame = function(button)
      button:SetSize(AURA_ICON_SIZE, AURA_ICON_SIZE)
      local icon = button:CreateTexture(nil, "ARTWORK")
      icon:SetAllPoints(button)
      button:SetIcon(icon)
      local count = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
      count:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 1, -1)
      count:SetShadowOffset(1, -1)
      button:SetApplicationCount(count)
      -- Restzeit fuer Debuffs an Spieler und Ziel, nicht fuer Buffs.
      if key == "debuffs" and button.SetDurationText then
        if button.Cooldown and button.Cooldown.SetHideCountdownNumbers then
          button.Cooldown:SetHideCountdownNumbers(true)
        end
        local duration = button:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
        duration:SetPoint("CENTER", button, "CENTER", 0, 0)
        duration:SetShadowOffset(1, -1)
        local durationOptions
        if C_StringUtil and C_StringUtil.CreateNumericRuleFormatter
          and Enum and Enum.NumericRuleFormatRounding then
          local formatterOK, formatter = pcall(function()
            local numericFormatter = C_StringUtil.CreateNumericRuleFormatter()
            numericFormatter:SetBreakpoints({
              { threshold = 0, step = 1, rounding = Enum.NumericRuleFormatRounding.Up, format = "%ds" },
              {
                threshold = 100,
                format = "%dm",
                components = {
                  {
                    div = 60,
                    step = 1,
                    rounding = Enum.NumericRuleFormatRounding.Up,
                  },
                },
              },
            })
            return numericFormatter
          end)
          if formatterOK and formatter then
            durationOptions = { textFormatter = formatter }
          end
        end
        -- Manche Forever-Versionen unterstuetzen die neueren Optionen der
        -- Dauertext-API nicht. Ein Fehler soll die Initialisierung des Aura-
        -- Buttons und die HUD-Aktualisierung nicht unterbrechen.
        pcall(button.SetDurationText, button, duration, durationOptions)
      end
    end,
  })
  container:SetUnit(unit)
  holder.auras[key] = container
  return container
end

local function UpdateAuras()
  local db = GetDB()
  local playerDebuffs = portraits.player and portraits.player.auras.debuffs
  local targetBuffs = portraits.target and portraits.target.auras.buffs
  local targetDebuffs = portraits.target and portraits.target.auras.debuffs
  if playerDebuffs then
    playerDebuffs:SetShown(db.enabled and db.showPlayerDebuffs and UnitExists("player"))
  end
  local okTarget, hasTarget = pcall(UnitExists, "target")
  local showTarget = db.enabled and db.showTarget
    and okTarget and not issecretvalue(hasTarget) and hasTarget
  -- Buffs gehoeren zum Portrait, Debuffs bleiben auch ohne Portrait sichtbar.
  if targetBuffs then targetBuffs:SetAlpha(showTarget and db.showTargetPortrait and 1 or 0) end
  if targetDebuffs then targetDebuffs:SetAlpha(showTarget and db.showTargetDebuffs and 1 or 0) end
  local focusDebuffs = portraits.focus and portraits.focus.auras.debuffs
  if focusDebuffs then
    local okFocus, hasFocus = pcall(UnitExists, "focus")
    local showFocus = db.enabled and db.showFocus and db.showFocusDebuffs
      and okFocus and not issecretvalue(hasFocus) and hasFocus
    focusDebuffs:SetAlpha(showFocus and 1 or 0)
  end
end

module.UpdateAuras = UpdateAuras

-- Debuffs ueber dem Portrait oder, wenn es ausgeblendet ist, ueber dem Menueknopf; dieser
-- sitzt dann in der Portraitmitte (siehe PlaceMenuButton). Der Fokus hat keinen Menueknopf,
-- seine Debuffs ruecken ohne Portrait an dessen Stelle.
local function PlaceDebuffs(holder, portraitVisible, hasMenuButton)
  local container = holder and holder.auras.debuffs
  if not container then
    return
  end
  container:ClearAllPoints()
  if portraitVisible then
    container:SetPoint("BOTTOM", holder, "TOP", 0, 0)
  else
    container:SetPoint("BOTTOM", holder, "CENTER", 0,
      hasMenuButton and MENU_BUTTON_SIZE / 2 + 2 or -AURA_ICON_SIZE / 2)
  end
end

-- Buffs des Ziels ueber der Debuff-Reihe; ohne Debuffs ruecken sie direkt ans Portrait.
local function PlaceTargetBuffs()
  local holder = portraits.target
  local container = holder and holder.auras.buffs
  if not container then
    return
  end
  container:ClearAllPoints()
  container:SetPoint("BOTTOM", holder, "TOP", 0,
    GetDB().showTargetDebuffs and AURA_ICON_SIZE + AURA_ICON_GAP or 0)
end

-- Liest die Auren nach einem Wechsel von Ziel oder Fokus neu ein.
local function RefreshAuras(holder)
  if not holder then
    return
  end
  for _, key in ipairs({ "buffs", "debuffs" }) do
    local container = holder.auras[key]
    if container and container.UpdateAllAuras then
      pcall(container.UpdateAllAuras, container)
    end
  end
end

-- Liefert Portrait-Offset fuer HUD und Secure-Klickflaeche.
local function PortraitOffset(holder, side, size, xBase)
  local mode = GetDB().fillMode
  if mode == "linear" then mode = "vertical" end
  if mode == "sphere" then
    local dimension = math.max(24, size * 0.56)
    return 0, dimension / 2 + holder:GetHeight() / 2 + 26
  end
  if mode == "vertical" then
    local levelHeight, levelGap = 14, 3
    local barHeight = size * 0.62
    local portraitY = barHeight / 2 + levelHeight + 2 * levelGap + holder:GetHeight() / 2 + 6
    local group = holder:GetParent()
    local healthX = group.health and group.health.x or 0
    local powerX = group.power and group.power.x or 0
    return (healthX + powerX) / 2, portraitY
  end
  local x, y = EndPoint(side, "outer", ARC_END, size)
  local towardCenter = side == "left" and 1 or -1
  return xBase + x + towardCenter * (holder:GetWidth() / 2 + 12), y + 8
end

-- Portrait bei Kugeln ueber dem Orb, bei anderen Formen neben dem Gefaess oder Arc.
local function PlacePortrait(holder, side, size, xBase)
  local x, y = PortraitOffset(holder, side, size, xBase)
  local prefix = holder:GetParent().prefix
  local keyPrefix = prefix == "Tot" and "tot" or string.lower(prefix)
  local db = GetDB()
  x = x + (tonumber(db[keyPrefix .. "PortraitOffsetX"]) or 0)
  y = y + (tonumber(db[keyPrefix .. "PortraitOffsetY"]) or 0)
  holder:ClearAllPoints()
  holder:SetPoint("CENTER", holder:GetParent(), "CENTER", x, y)
  holder.level:ClearAllPoints()
  -- Ziel des Ziels und Fokus haben keinen Menueknopf; die Stufe rueckt dort ans Portrait.
  local hasMenuButton = prefix ~= "Tot" and prefix ~= "Focus"
  holder.level:SetPoint("TOP", holder, "BOTTOM", 0, hasMenuButton and -(MENU_BUTTON_SIZE - 4) or 0)
  holder.level:SetJustifyH("CENTER")
end

-- Secure-Klick-Button fuer ein Unit-Portrait (Select/Menu/Tooltip).
local function UnitPopupType(unit)
  if UnitIsUnit(unit, "player") then return "SELF" end
  if UnitIsUnit(unit, "vehicle") then return "VEHICLE" end
  if UnitIsUnit(unit, "pet") then return "PET" end
  if UnitIsOtherPlayersBattlePet and UnitIsOtherPlayersBattlePet(unit) then return "OTHERBATTLEPET" end
  if UnitIsBattlePet and UnitIsBattlePet(unit) then return "BATTLEPET" end
  if UnitIsOtherPlayersPet and UnitIsOtherPlayersPet(unit) then return "OTHERPET" end
  if UnitIsPlayer(unit) then
    if UnitInRaid(unit) then return "RAID_PLAYER" end
    if UnitInParty(unit) then return "PARTY" end
    return "PLAYER"
  end
  return "TARGET"
end

local function CreateUnitPopup(button, unit)
  if not ToggleDropDownMenu then
    return nil
  end
  if not (CreateFrame and UIDropDownMenu_Initialize and UnitPopup_ShowMenu) then
    return nil
  end
  local dropdownName = button:GetName() .. "DropDown"
  local dropdown = CreateFrame("Frame", dropdownName, UIParent, "UIDropDownMenuTemplate")
  UIDropDownMenu_Initialize(dropdown, function(menu)
    UnitPopup_ShowMenu(menu, UnitPopupType(unit), unit)
  end, "MENU")
  if UnitPopupFrames then
    local registered = false
    for _, name in ipairs(UnitPopupFrames) do
      if name == dropdownName then registered = true; break end
    end
    if not registered then
      UnitPopupFrames[#UnitPopupFrames + 1] = dropdownName
    end
  end
  return function()
    ToggleDropDownMenu(1, nil, dropdown, button:GetName(), 0, 0)
  end
end

local function CreateUnitClick(unit)
  if clicks[unit] or not rawget(_G, "RegisterUnitWatch") then
    return clicks[unit]
  end
  local button = CreateFrame("Button", "CleanHudPortraitClick" .. unit, UIParent, "SecureUnitButtonTemplate")
  local portrait = unit == "player" and portraits.player
    or unit == "pet" and portraits.pet
    or unit == "target" and portraits.target
    or unit == "focus" and portraits.focus
    or portraits.tot
  button:SetSize(portrait:GetWidth(), portrait:GetHeight())
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(UIParent:GetFrameLevel() + 10)
  button:EnableMouse(true)
  button:RegisterForClicks("LeftButtonUp")
  button:SetAttribute("unit", unit)
  -- Bind the left click directly to the secure target action for this unit
  -- token (including pet and targettarget).
  button:SetAttribute("type1", "target")
  button:SetScript("OnEnter", function(owner)
    GameTooltip_SetDefaultAnchor(GameTooltip, owner)
    GameTooltip:SetUnit(unit)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() GameTooltip:Hide() end)
  clicks[unit] = button
  return button
end

local function CreateMenuButton(unit)
  if menuButtons[unit] or not rawget(_G, "RegisterUnitWatch") then
    return menuButtons[unit]
  end
  local button = CreateFrame("Button", "CleanHudMenuButton" .. unit, UIParent, "SecureUnitButtonTemplate")
  button:SetSize(MENU_BUTTON_SIZE, MENU_BUTTON_SIZE)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(UIParent:GetFrameLevel() + 20)
  button:EnableMouse(true)
  local plus = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  plus:SetPoint("CENTER", button, "CENTER", 0, 0)
  plus:SetFont(GameFontNormalSmall:GetFont(), 12, "THICKOUTLINE")
  plus:SetText("+")
  plus:SetTextColor(1, 0.82, 0.12)
  plus:SetShadowOffset(0, 0)
  local showMenu = CreateUnitPopup(button, unit)
  if showMenu and SecureUnitButton_OnLoad then
    SecureUnitButton_OnLoad(button, unit, showMenu)
    button:SetAttribute("*type1", "menu")
  else
    button:RegisterForClicks("AnyUp")
    button:SetAttribute("unit", unit)
    button:SetAttribute("*type1", showMenu and "menu" or "togglemenu")
    if showMenu then
      button:SetAttribute("*type2", "menu")
      button:SetAttribute("menu-function", showMenu)
    else
      button:SetAttribute("*type2", "togglemenu")
    end
  end
  button:SetScript("OnEnter", function(owner)
    plus:SetTextColor(1, 1, 0.75)
    GameTooltip_SetDefaultAnchor(GameTooltip, owner)
    GameTooltip:SetUnit(unit)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function()
    plus:SetTextColor(1, 0.82, 0.12)
    GameTooltip:Hide()
  end)
  menuButtons[unit] = button
  return button
end

-- Zahl neben dem Bogen; Wert und Prozent koennen geschuetzt sein und werden nur weitergereicht.
local function WriteText(fontString, mode, value, percent)
  if mode == "percent" then
    fontString:SetFormattedText("%.0f%%", percent())
  elseif mode == "value" then
    fontString:SetFormattedText("%s", AbbreviateNumbers(value()))
  elseif mode == "both" then
    fontString:SetFormattedText("%s\n%.0f%%", AbbreviateNumbers(value()), percent())
  else
    fontString:SetText("")
  end
end

-- Einheiten ohne Ressource (z. B. viele NPCs) zeigen keinen Ressourcenbogen.
local function HasPower(token)
  return token ~= nil and token ~= "NONE" and token ~= ""
end

-- Fuellt die beiden Boegen einer Seite mit Einheitsdaten und liefert den Ressourcentoken.
local function Fill(group, unit)
  local db = GetDB()
  local smooth = Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.ExponentialEaseOut or 1
  local health = group.health.bar
  local healthColor = db.useHealthColor
    and UnitHealthPercent(unit, false, curves.customHealthColor)
    or UnitHealthPercent(unit, false, curves.healthColor)
  ---@cast healthColor -number
  local healthR, healthG, healthB, healthA = healthColor:GetRGBA()
  SetStatusBarVertexColor(health, healthR, healthG, healthB, healthA)
  local prediction = group.health.prediction
  SetStatusBarVertexColor(prediction, healthR, healthG, healthB, 0.42)
  group.healthText:SetTextColor(healthR, healthG, healthB, healthA)
  if health.svgTexture then
    health.svgTexture:SetRadialProgressBarPercent(
      UnitHealthPercent(unit, false, CurveConstants.ZeroToOne))
  end
  if prediction.svgTexture then
    prediction.svgTexture:SetRadialProgressBarPercent(
      UnitHealthPercent(unit, true, CurveConstants.ZeroToOne))
  end

  local maxHealth = UnitHealthMax(unit)
  health:SetMinMaxValues(0, maxHealth, smooth)
  health:SetValue(UnitHealth(unit, false), smooth)
  prediction:SetMinMaxValues(0, maxHealth, smooth)
  prediction:SetValue(UnitHealth(unit, true), smooth)
  local powerType, token = UnitPowerType(unit)
  group.power:SetAlpha(HasPower(token) and 1 or 0)
  local color = POWER_COLORS[token] or DEFAULT_POWER_COLOR
  if db.usePowerColor then
    local custom = db.powerColor
    color = { custom.r, custom.g, custom.b }
  end
  local power = group.power.bar
  SetStatusBarVertexColor(power, color[1], color[2], color[3], 1)
  if power.svgTexture then
    power.svgTexture:SetRadialProgressBarPercent(
      UnitPowerPercent(unit, powerType, false, CurveConstants.ZeroToOne))
  end
  power:SetMinMaxValues(0, UnitPowerMax(unit, powerType), smooth)
  power:SetValue(UnitPower(unit, powerType), smooth)
  WriteText(group.healthText, db["text" .. group.prefix .. "Health"], function()
    return UnitHealth(unit, false)
  end, function()
    return UnitHealthPercent(unit, false, CurveConstants.ScaleTo100)
  end)
  WriteText(group.powerText, db["text" .. group.prefix .. "Power"], function()
    return UnitPower(unit, powerType)
  end, function()
    return UnitPowerPercent(unit, powerType, false, CurveConstants.ScaleTo100)
  end)
  group.powerText:SetTextColor(color[1], color[2], color[3])
  return powerType, token
end

-- Im Kampf koennen Teile der Anzeigedaten feindlicher Einheiten geschuetzt sein.
-- Falls die Farb- oder Textaufbereitung fehlschlaegt, werden die unveraenderten
-- Gesundheitswerte direkt an die Statusleisten-APIs weitergereicht.
local function FillTargetSafe(group, unit)
  local ok, powerType, token = pcall(Fill, group, unit)
  if ok then
    return powerType, token
  end

  local health = group.health.bar
  pcall(function()
    SetStatusBarVertexColor(health, 0.36, 0.79, 0.43, 1)
    health:SetMinMaxValues(0, UnitHealthMax(unit))
    health:SetValue(UnitHealth(unit, false))
    group.health:SetAlpha(1)
    group.healthText:SetText("")
    group.power:SetAlpha(0)
    group.powerText:SetText("")
  end)
  -- Getrennt absichern, damit ein Fehler hier die Statusleisten nicht betrifft.
  pcall(function()
    local prediction = group.health.prediction
    prediction:SetValue(0)
    if health.svgTexture then
      prediction.svgTexture:SetRadialProgressBarPercent(0)
      health.svgTexture:SetRadialProgressBarPercent(
        UnitHealthPercent(unit, false, CurveConstants.ZeroToOne))
    end
  end)
end

-- true, wenn gekaempft wird oder ein lebender Angreifer als Ziel dient.
local function Engaged()
  if InCombatLockdown() or UnitAffectingCombat("player") then
    return true
  end
  return UnitExists("target") and UnitCanAttack("player", "target") and not UnitIsDeadOrGhost("target")
end

-- Idle-Fade der Arcs einer Seite (nur wenn Option aktiv und nicht im Kampf).
local function ApplyFade(group, unit, powerType, token)
  if not GetDB().fadeAtRest or Engaged() then
    group.health:SetAlpha(1)
    group.power:SetAlpha(HasPower(token) and 1 or 0)
    return
  end
  group.health:SetAlpha(Alpha(UnitHealthPercent(unit, false, curves.fadeFull)))
  if not HasPower(token) then
    group.power:SetAlpha(0)
    return
  end
  local fade = EMPTY_AT_REST[token] and curves.fadeEmpty or curves.fadeFull
  group.power:SetAlpha(Alpha(UnitPowerPercent(unit, powerType, false, fade)))
end

-- Liefert eine sichere Deckkraft fuer den Lebenszustand einer Einheit.
-- Ist der Todeszustand geschuetzt, gilt die Einheit fuer die Anzeige als lebend,
-- damit die Zielanzeige weiter aktualisiert werden kann.
local function UnitDisplayAlpha(unit)
  local ok, isDead = pcall(UnitIsDeadOrGhost, unit)
  if ok and not issecretvalue(isDead) and isDead then
    return 0.45
  end
  return 1
end

local function UnitExistsForDisplay(unit, assumeExistsWhenProtected)
  local ok, exists = pcall(UnitExists, unit)
  if ok and not issecretvalue(exists) then
    return exists == true
  end
  return assumeExistsWhenProtected == true
end

function module:UpdatePlayer()
  if not frame or not frame:IsShown() then
    return
  end
  local db = GetDB()
  local holder = portraits.player
  UpdatePlayerCombatRing()
  if previewMode then
    return
  end
  holder.level:SetShown(db.showPlayerPortrait and db.showPlayerLevel)
  local group = groups.player
  if UnitIsDeadOrGhost("player") then
    if not editMode then
      group:SetAlpha(0)
      return
    end
    group:SetAlpha(0.55)
  else
    group:SetAlpha(1)
  end
  local powerType, token = Fill(group, "player")
  local show = db.showPlayerPortrait
  holder:SetShown(show)
  if show then
    SetPortraitTexture(holder.portrait, "player")
    ApplyPortraitClassification(holder, "player")
    UpdatePlayerCombatRing()
    holder.level:SetText(tostring(UnitLevel("player")))
    holder.level:SetTextColor(1, 0.82, 0)
  end
  ApplyFade(group, "player", powerType, token)
end

function module:UpdateTarget()
  if previewMode or not frame or not frame:IsShown() then
    return
  end
  local group = groups.target
  local db = GetDB()
  if not db.showTarget then
    if portraits.target.threat then portraits.target.threat:Hide() end
    group:SetAlpha(0)
    portraits.target:SetAlpha(0)
    return
  end
  if not UnitExistsForDisplay("target", InCombatLockdown()) then
    if portraits.target.threat then portraits.target.threat:Hide() end
    group:SetAlpha(editMode and 0.55 or 0)
    portraits.target:SetAlpha(0)
    return
  end
  group:SetAlpha(UnitDisplayAlpha("target"))
  FillTargetSafe(group, "target")
  UpdateTargetThreat()
  local holder = portraits.target
  local show = db.showTargetPortrait
  holder:Show()
  holder.level:Show()
  holder:SetAlpha(show and 1 or 0)
  holder.level:SetAlpha(show and db.showTargetLevel and 1 or 0)
  if not show then
    return
  end
  SetPortraitTexture(holder.portrait, "target")
  ApplyPortraitClassification(holder, "target")
  local level = UnitLevel("target")
  if level and level > 0 then
    local difficulty = GetCreatureDifficultyColor(level)
    holder.level:SetText(tostring(level))
    holder.level:SetTextColor(difficulty.r, difficulty.g, difficulty.b)
  else
    holder.level:SetText("??")
    holder.level:SetTextColor(1, 0.2, 0.2)
  end
end

-- Mini-Arcs + Mini-Portrait fuer Ziel des Ziels und Fokus. showKey ist der
-- DB-Schalter der Anzeige; die Schalter fuer Portrait und Stufe leiten sich davon ab.
local function UpdateMiniUnit(unit, name, showKey)
  if previewMode or not frame or not frame:IsShown() then
    return
  end
  local group, holder = groups[name], portraits[name]
  local db = GetDB()
  local show = db[showKey] and UnitExistsForDisplay(unit, InCombatLockdown())
  if not show then
    group:SetAlpha(editMode and db[showKey] and 0.55 or 0)
    holder:SetAlpha(0)
    return
  end
  group:SetAlpha(UnitDisplayAlpha(unit))
  FillTargetSafe(group, unit)
  local holderShow = db[showKey .. "Portrait"]
  holder:Show()
  holder.level:Show()
  holder:SetAlpha(holderShow and 1 or 0)
  holder.level:SetAlpha(holderShow and db[showKey .. "Level"] and 1 or 0)
  if not holderShow then
    return
  end
  SetPortraitTexture(holder.portrait, unit)
  ApplyPortraitClassification(holder, unit)
  local level = UnitLevel(unit)
  if level and level > 0 then
    local difficulty = GetCreatureDifficultyColor(level)
    holder.level:SetText(tostring(level))
    holder.level:SetTextColor(difficulty.r, difficulty.g, difficulty.b)
  else
    holder.level:SetText("??")
    holder.level:SetTextColor(1, 0.2, 0.2)
  end
end

---Aktualisiert das Ziel des Ziels. Auch anzeigen, wenn es Spieler, Begleiter oder
---aktuelles Ziel ist; das ist bei NPC-Angriffen oft der Fall.
function module:UpdateTargetTarget()
  UpdateMiniUnit("targettarget", "tot", "showTargetTarget")
end

---Aktualisiert die Anzeige des Fokus-Ziels.
function module:UpdateFocus()
  UpdateMiniUnit("focus", "focus", "showFocus")
end

function module:UpdatePet()
  if previewMode or not frame or not frame:IsShown() then
    return
  end
  local db = GetDB()
  local hasPet = UnitExists("pet") and not UnitIsDeadOrGhost("pet") and not UnitIsDeadOrGhost("player")
  local show = db.showPet and (hasPet or editMode)
  if petShown ~= show then
    petShown = show
    groups.pet:SetShown(show)
    module:PlaceTexts()
  end
  if show then
    if hasPet then
      groups.pet:SetAlpha(1)
      local powerType, token = Fill(groups.pet, "pet")
      ApplyFade(groups.pet, "pet", powerType, token)
    else
      groups.pet:SetAlpha(0.55)
    end
  end
  local holder = portraits.pet
  if holder then
    local showPortrait = db.showPet and db.showPetPortrait and hasPet
    holder:SetShown(showPortrait)
    holder.level:SetShown(showPortrait and db.showPetLevel)
    if showPortrait then
      SetPortraitTexture(holder.portrait, "pet")
      ApplyPortraitClassification(holder, "pet")
      local level = UnitLevel("pet")
      holder.level:SetText(level and level > 0 and tostring(level) or "??")
      holder.level:SetTextColor(1, 0.82, 0)
    end
  end
end

local PlaceDragHandles
local UpdatePortraitCluster

local function UpdateDragPosition(entry, cursorX, cursorY)
  local drag = entry.drag
  if not drag or not frame then
    return
  end
  local scale = frame:GetEffectiveScale()
  drag.currentX = drag.offsetX + (cursorX - drag.cursorX) / scale
  drag.currentY = drag.offsetY + (cursorY - drag.cursorY) / scale
  local db = GetDB()
  db[entry.xKey] = drag.currentX
  db[entry.yKey] = drag.currentY
  if entry.isThreat then
    PlaceTargetThreat()
    PlaceDragHandles()
  elseif entry.isValues then
    module:PlaceTexts()
    PlaceDragHandles()
  elseif entry.isPortrait then
    UpdatePortraitCluster(entry.unit)
    PlaceDragHandles()
  else
    entry.group:ClearAllPoints()
    entry.group:SetPoint("CENTER", frame, "CENTER", drag.currentX, drag.currentY)
  end
  if CleanHud.Options and CleanHud.Options.RefreshPositionInputs then
    CleanHud.Options:RefreshPositionInputs()
  end
end

local function FinishDrag(entry, applySettings)
  if not entry.drag then
    return false
  end
  local cursorX, cursorY = GetCursorPosition()
  UpdateDragPosition(entry, cursorX, cursorY)
  local db = GetDB()
  db[entry.xKey] = entry.drag.currentX
  db[entry.yKey] = entry.drag.currentY
  entry.drag = nil
  entry.handle:SetScript("OnUpdate", nil)
  if applySettings then
    module:ApplySettings()
  end
  return true
end

-- Erweitert eine Box um ein Rechteck; alle Angaben relativ zur Gruppenmitte in HUD-Skalierung.
local function ExtendBox(box, left, right, bottom, top)
  box.left = math.min(box.left or left, left)
  box.right = math.max(box.right or right, right)
  box.bottom = math.min(box.bottom or bottom, bottom)
  box.top = math.max(box.top or top, top)
end

local function AddValueBox(box, text)
  if not text.edgeX then
    return
  end
  local halfHeight = TEXT_STACK_LINE_HEIGHT * math.max(1, text.lineCount) / 2
  local otherX = text.edgeX + (text.growLeft and -OUTLINE_VALUE_WIDTH or OUTLINE_VALUE_WIDTH)
  ExtendBox(box, math.min(text.edgeX, otherX), math.max(text.edgeX, otherX),
    text.centerY - halfHeight, text.centerY + halfHeight)
end

-- Mitte des Portraits relativ zur Gruppe.
local function PortraitPosition(layout)
  local db = GetDB()
  local x, y = PortraitOffset(layout.holder, layout.side, layout.size, layout.xBase)
  return x + (db[layout.portraitXKey] or 0), y + (db[layout.portraitYKey] or 0)
end

-- Portrait einschliesslich Stufe und Menueknopf.
local function AddPortraitBox(box, unit)
  local layout = portraitLayouts[unit]
  if not layout then
    return
  end
  local x, y = PortraitPosition(layout)
  local half = layout.holder:GetHeight() / 2
  local hasMenuButton = unit ~= "targettarget" and unit ~= "focus"
  local below = hasMenuButton and MENU_BUTTON_SIZE or 0
  if GetDB()[layout.showPortraitKey:gsub("Portrait$", "Level")] then
    below = (hasMenuButton and MENU_BUTTON_SIZE - 4 or 0) + 14
  end
  ExtendBox(box, x - half, x + half, y - half - below, y + half)
end

-- Bedrohung: Lage und Groesse wie in PlaceTargetThreat und OnLogin.
local function AddThreatBox(box)
  local layout = portraitLayouts.target
  if not layout then
    return
  end
  local db = GetDB()
  local x, y = PortraitPosition(layout)
  x = x + (db.targetThreatOffsetX or 0)
  local top = y - layout.holder:GetHeight() / 2 - 26 + (db.targetThreatOffsetY or 0)
  ExtendBox(box, x - 28, x + 28, top - 14, top)
end

local function AddArcBox(box, arc)
  if not arc.side then
    return
  end
  local width, height = arc:GetWidth(), arc:GetHeight()
  if GetDB().fillMode ~= "radial" then
    ExtendBox(box, arc.x - width / 2, arc.x + width / 2, -height / 2, height / 2)
    return
  end
  -- Nur der sichtbare Bogen: von den Bogenenden bis zum Scheitel, plus halbe Strichbreite.
  local stroke = 7 / TEXTURE_SIZE * width
  local endX, endY = EndPoint(arc.side, arc.ring, ARC_END, width)
  local sign = arc.side == "left" and -1 or 1
  local innerX = arc.x + endX - sign * stroke
  local outerX = arc.x + sign * (RING_RADIUS[arc.ring] * width + stroke)
  ExtendBox(box, math.min(innerX, outerX), math.max(innerX, outerX), -endY - stroke, endY + stroke)
end

-- Legt den goldenen Rahmen um das Element eines Ziehgriffs. Der Gruppenrahmen umfasst
-- alles, was mit der Gruppe wandert, ausser den Auren.
local function PlaceOutline(entry)
  local group, box = entry.group, {}
  if entry.isValues then
    AddValueBox(box, entry.valueType == "power" and group.powerText or group.healthText)
  elseif entry.isThreat then
    AddThreatBox(box)
  elseif entry.isPortrait then
    AddPortraitBox(box, entry.unit)
  else
    AddArcBox(box, group.health)
    AddArcBox(box, group.power)
    for _, text in ipairs({ group.healthText, group.powerText }) do
      if (text.lineCount or 0) > 0 then
        AddValueBox(box, text)
      end
    end
    for unit, layout in pairs(portraitLayouts) do
      if layout.holder:GetParent() == group and GetDB()[layout.showPortraitKey] then
        AddPortraitBox(box, unit)
      end
    end
    if group == groups.target then
      AddThreatBox(box)
    end
  end
  local outline = entry.outline
  outline:SetShown(box.left ~= nil)
  if not box.left then
    return
  end
  -- Der Griff ist unskaliert; mit der HUD-Skalierung gelten die Boxmasse unveraendert.
  local scale = GetDB().scale
  outline:SetScale(scale)
  outline:ClearAllPoints()
  outline:SetPoint("BOTTOMLEFT", group, "CENTER", box.left - OUTLINE_PADDING, box.bottom - OUTLINE_PADDING)
  outline:SetPoint("TOPRIGHT", group, "CENTER", box.right + OUTLINE_PADDING, box.top + OUTLINE_PADDING)
  -- Linienstaerke unabhaengig von der HUD-Skalierung.
  for index, line in ipairs(outline.lines) do
    if index <= 2 then
      line:SetHeight(1 / scale)
    else
      line:SetWidth(1 / scale)
    end
  end
end

local function CreateOutline(handle)
  local outline = CreateFrame("Frame", nil, handle)
  outline:EnableMouse(false)
  outline.lines = {}
  -- Reihenfolge: oben, unten, links, rechts.
  for index, points in ipairs({
    { "TOPLEFT", "TOPRIGHT" },
    { "BOTTOMLEFT", "BOTTOMRIGHT" },
    { "TOPLEFT", "BOTTOMLEFT" },
    { "TOPRIGHT", "BOTTOMRIGHT" },
  }) do
    local line = outline:CreateTexture(nil, "ARTWORK")
    line:SetTexture("Interface\\Buttons\\WHITE8X8")
    line:SetVertexColor(1, 0.82, 0.2, 1)
    line:SetPoint(points[1])
    line:SetPoint(points[2])
    outline.lines[index] = line
  end
  return outline
end

local function CreateDragHandle(label, group, xKey, yKey, visibleKey, isValues, isPortrait, unit, valueType, isThreat)
  local entry = {
    group = group,
    xKey = xKey,
    yKey = yKey,
    visibleKey = visibleKey,
    isValues = isValues,
    valueType = valueType,
    isPortrait = isPortrait,
    unit = unit,
    isThreat = isThreat,
  }
  local handle = CreateFrame("Button", nil, UIParent)
  local handleWidth = math.max(44, math.min(140, #label * 5 + 12))
  handle:SetSize(handleWidth, 18)
  handle:SetPoint("CENTER", group, "CENTER", 0, 0)
  -- Unter dem Einstellungsfenster (DIALOG) halten, damit die Griffe dessen
  -- Inhalt nicht überdecken; weiterhin über dem eigentlichen HUD anzeigen.
  handle:SetFrameStrata("HIGH")
  handle:SetClampedToScreen(true)
  local handleBackground = handle:CreateTexture(nil, "BACKGROUND")
  handleBackground:SetAllPoints(handle)
  handleBackground:SetTexture("Interface\\Buttons\\WHITE8X8")
  local text = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  text:SetPoint("CENTER")
  text:SetText(label)
  text:SetShadowOffset(1, -1)
  text:SetShadowColor(0, 0, 0, 0.9)
  local isGroup = not (isValues or isPortrait or isThreat)
  local boldText
  if isGroup then
    -- Gruppengriffe fett hervorheben. Der Client kennt keinen Fettdruck:
    -- Kontur plus zweite, um 1 px versetzte Kopie.
    local fontPath, fontSize = GameFontNormalSmall:GetFont()
    text:SetFont(fontPath, fontSize, "OUTLINE")
    boldText = handle:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    boldText:SetPoint("CENTER", text, "CENTER", 1, 0)
    boldText:SetFont(fontPath, fontSize, "")
    boldText:SetText(label)
    boldText:SetShadowOffset(0, 0)
  end
  entry.outline = CreateOutline(handle)
  -- Gruppenrahmen sind immer sichtbar, die Rahmen der Einzelelemente nur bei
  -- Mauskontakt und beim Ziehen; sonst wuerde das HUD unuebersichtlich.
  local function SetHandleVisual(active)
    handleBackground:SetVertexColor(0.05, 0.05, 0.05, active and 0.32 or 0.04)
    text:SetTextColor(1, 0.82, 0.2, active and 1 or 0.9)
    if boldText then
      boldText:SetTextColor(1, 0.82, 0.2, active and 1 or 0.9)
    end
    entry.outline:SetAlpha(active and 1 or isGroup and 0.5 or 0)
  end
  SetHandleVisual(false)
  -- Mauskontakt selbst merken: IsMouseOver liefert bei Griffen, die an geschuetzten
  -- Werte-Texten haengen, einen geschuetzten Wert, der nicht ausgewertet werden darf.
  local hovered = false
  handle:SetScript("OnEnter", function()
    hovered = true
    SetHandleVisual(true)
  end)
  handle:SetScript("OnLeave", function()
    hovered = false
    -- Beim schnellen Ziehen kann die Maus den Griff kurz verlassen.
    if not entry.drag then
      SetHandleVisual(false)
    end
  end)
  entry.handle = handle
  handle:SetScript("OnMouseDown", function(_, mouseButton)
    if not editMode or mouseButton ~= "LeftButton" then
      return
    end
    local cursorX, cursorY = GetCursorPosition()
    local db = GetDB()
    entry.drag = {
      cursorX = cursorX,
      cursorY = cursorY,
      offsetX = db[xKey],
      offsetY = db[yKey],
    }
    handle:SetScript("OnUpdate", function()
      local x, y = GetCursorPosition()
      UpdateDragPosition(entry, x, y)
    end)
  end)
  handle:SetScript("OnMouseUp", function(_, mouseButton)
    if mouseButton == "LeftButton" then
      FinishDrag(entry, true)
      SetHandleVisual(hovered)
    end
  end)
  handle:Hide()
  dragEntries[#dragEntries + 1] = entry
end

PlaceDragHandles = function()
  local mode = GetDB().fillMode
  if mode == "linear" then mode = "vertical" end
  for _, entry in ipairs(dragEntries) do
    local group = entry.group
    PlaceOutline(entry)
    if entry.isValues then
      entry.handle:ClearAllPoints()
      local text = entry.valueType == "power" and group.powerText or group.healthText
      if text.edgeX then
        -- Mitte des goldenen Rahmens, unabhaengig von der Ausrichtung des Textes.
        local scale = group:GetEffectiveScale() / UIParent:GetEffectiveScale()
        local halfWidth = (text.growLeft and -OUTLINE_VALUE_WIDTH or OUTLINE_VALUE_WIDTH) / 2
        entry.handle:SetPoint("CENTER", group, "CENTER", (text.edgeX + halfWidth) * scale, text.centerY * scale)
      else
        entry.handle:SetPoint("CENTER", text, "CENTER", 0, 0)
      end
    elseif entry.isThreat then
      entry.handle:ClearAllPoints()
      entry.handle:SetPoint("CENTER", portraits.target.threat, "CENTER", 0, 0)
    elseif entry.isPortrait then
      local holder = portraits[entry.unit == "targettarget" and "tot" or entry.unit]
      if holder then
        entry.handle:ClearAllPoints()
        entry.handle:SetPoint("CENTER", holder, "CENTER", 0, 0)
      end
    else
      local leftEdge, rightEdge
      for _, arc in ipairs({ group.health, group.power }) do
        if arc.ring and arc.side and arc:IsShown() then
          local radius
          local arcLeft, arcRight
          if mode == "vertical" or mode == "sphere" then
            radius = arc:GetWidth() / 2
            arcLeft, arcRight = (arc.x or 0) - radius, (arc.x or 0) + radius
          else
            radius = RING_RADIUS[arc.ring] * arc:GetWidth()
            if arc.side == "left" then
              arcLeft, arcRight = (arc.x or 0) - radius, (arc.x or 0)
            else
              arcLeft, arcRight = (arc.x or 0), (arc.x or 0) + radius
            end
          end
          leftEdge = leftEdge and math.min(leftEdge, arcLeft) or arcLeft
          rightEdge = rightEdge and math.max(rightEdge, arcRight) or arcRight
        end
      end
      if leftEdge and rightEdge then
        local scale = group:GetEffectiveScale() / UIParent:GetEffectiveScale()
        entry.handle:ClearAllPoints()
        entry.handle:SetPoint("CENTER", group, "CENTER", (leftEdge + rightEdge) * 0.5 * scale, 0)
      end
    end
  end
end

function module:SetEditMode(enabled)
  editMode = enabled == true
  for _, entry in ipairs(dragEntries) do
    if not editMode then
      FinishDrag(entry, false)
    end
    entry.handle:SetShown(editMode and (not entry.visibleKey or GetDB()[entry.visibleKey] == true))
  end
  if frame then
    self:ApplySettings()
  end
end

---Haelt die Vorschauwerte dauerhaft sichtbar oder kehrt zu den echten Werten zurueck.
---@param enabled boolean true, solange der Positions-Tab sichtbar ist.
function module:SetPreviewMode(enabled)
  enabled = enabled == true
  if previewMode == enabled then
    return
  end
  previewMode = enabled
  if frame then
    self:Update()
  end
end

---Situationsdeckkraft des gesamten HUDs (Kampf/Ziel/ausserhalb des Kampfes).
---@param inCombat boolean|nil Kampfzustand aus dem Kampf-Event; nil fragt ihn ab.
function module:ApplySituationAlpha(inCombat)
  if previewMode or not frame then
    return
  end
  if inCombat == nil then
    inCombat = InCombatLockdown() or UnitAffectingCombat("player")
  end
  local db = GetDB()
  local alpha = db.alphaRest
  if inCombat then
    alpha = db.alphaCombat
  elseif UnitExists("target") then
    alpha = db.alphaTarget
  end
  frame:SetAlpha(alpha)
end

function module:Update()
  if previewMode then
    self:Preview()
    UpdateAuras()
    return
  end
  self:ApplySituationAlpha()
  self:UpdatePlayer()
  self:UpdateTarget()
  self:UpdateTargetTarget()
  self:UpdateFocus()
  self:UpdatePet()
  UpdateAuras()
end

---Uebernimmt geaenderte Lebens- und Ressourcenfarben, ohne das Layout aufzubauen
---oder SVGs neu zu laden.
function module.ApplyColors()
  -- Die eigene Lebensfarbe steckt in einer Kurve und muss dort neu eingetragen werden.
  module:BuildCurves()
  module:Update()
end

-- Alle Zahlen neu positionieren (Pet-Scale verschiebt die innen-Texte).
function module:PlaceTexts()
  for _, name in ipairs({ "player", "target", "tot", "focus" }) do
    local group = groups[name]
    local preferLeft = name ~= "player"
    local db = GetDB()
    PlaceTextPair(group.healthText, group.health, group.powerText, group.power, preferLeft,
      db[name .. "ValuesOffsetX"], db[name .. "ValuesOffsetY"],
      db[name .. "HealthValuesOffsetX"], db[name .. "HealthValuesOffsetY"],
      db[name .. "PowerValuesOffsetX"], db[name .. "PowerValuesOffsetY"])
  end
  local db = GetDB()
  PlaceTextPair(groups.pet.healthText, groups.pet.health, groups.pet.powerText, groups.pet.power, false,
    db.petValuesOffsetX, db.petValuesOffsetY,
    db.petHealthValuesOffsetX, db.petHealthValuesOffsetY,
    db.petPowerValuesOffsetX, db.petPowerValuesOffsetY)
end

-- Portraitmitte relativ zur Bildschirmmitte, in HUD-Skalierung.
local function PortraitCenter(layout)
  local db = GetDB()
  local x, y = PortraitOffset(layout.holder, layout.side, layout.size, layout.xBase)
  return x + (db[layout.groupXKey] or 0) + (db[layout.portraitXKey] or 0),
    y + (db[layout.groupYKey] or 0) + (db[layout.portraitYKey] or 0)
end

-- Secure-Buttons nie am HUD verankern: Portrait, Gruppe und HUD-Rahmen wuerden
-- dadurch selbst geschuetzt und liessen sich im Kampf nicht mehr ein-/ausblenden.
-- SetPoint rechnet in der eigenen Skalierung des Buttons; nicht erneut skalieren.
local function PlaceSecureButton(button, x, y)
  button:SetScale(GetDB().scale)
  button:ClearAllPoints()
  button:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

-- Verdeckte Secure-Klickflaeche auf dem Portrait; links bleibt Anwaehlen moeglich.
local function PlacePortraitClick(unit)
  local button, layout = clicks[unit], portraitLayouts[unit]
  if not button or not layout then
    return
  end
  if InCombatLockdown() then
    clickPending = true
    return
  end
  button:SetSize(layout.holder:GetWidth(), layout.holder:GetHeight())
  PlaceSecureButton(button, PortraitCenter(layout))
end

-- Das Plus oeffnet das Einheitenmenue und bleibt vom Portrait-Schalter unabhaengig.
local function PlaceMenuButton(unit)
  local button, layout = menuButtons[unit], portraitLayouts[unit]
  if not button or not layout then
    return
  end
  if InCombatLockdown() then
    clickPending = true
    return
  end
  local x, y = PortraitCenter(layout)
  if GetDB()[layout.showPortraitKey] then
    -- Unter dem Portrait zentrieren; die Stufe wird darunter angeordnet.
    y = y - layout.holder:GetHeight() / 2 - 7
  end
  PlaceSecureButton(button, x, y)
end

UpdatePortraitCluster = function(unit)
  local layout = portraitLayouts[unit]
  if not layout then return end
  PlacePortrait(layout.holder, layout.side, layout.size, layout.xBase)
  PlacePortraitClick(unit)
  PlaceMenuButton(unit)
end

-- Vollstaendiges Layout aus der DB: Positionen, Skalierung, Fuellmodi, Portraits und Klickflaechen.
function module:ApplySettings()
  if not frame then
    return
  end
  local db = GetDB()
  local size = db.size
  for _, entry in ipairs(dragEntries) do
    entry.handle:SetShown(editMode and (not entry.visibleKey or db[entry.visibleKey] == true))
  end
  frame:SetShown(db.enabled or editMode)
  frame:SetSize(size, size)
  frame:SetScale(db.scale)
  frame:ClearAllPoints()
  frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
  -- Die Arc-Gruppen bekommen ihre individuelle Verschiebung; alle inneren
  -- Elemente (Arcs, Zahlen, Portraits) haengen an den Gruppen und folgen automatisch.
  local groupOffsets = {
    { group = groups.player, x = db.playerOffsetX, y = db.playerOffsetY },
    { group = groups.pet, x = db.petOffsetX, y = db.petOffsetY },
    { group = groups.target, x = db.targetOffsetX, y = db.targetOffsetY },
    { group = groups.tot, x = db.totOffsetX, y = db.totOffsetY },
    { group = groups.focus, x = db.focusOffsetX, y = db.focusOffsetY },
  }
  for _, entry in ipairs(groupOffsets) do
    entry.group:ClearAllPoints()
    entry.group:SetSize(size, size)
    entry.group:SetPoint("CENTER", frame, "CENTER", entry.x, entry.y)
  end
  local arcs = {
    myPower = groups.player.power,
    myHealth = groups.player.health,
    targetHealth = groups.target.health,
    targetPower = groups.target.power,
  }
  -- Gespeicherte Reihenfolge pruefen; bei Muell auf die Default-Reihenfolge zurueckfallen.
  local function ParseOrder(order)
    local keys, seen = {}, {}
    for key in tostring(order):gmatch("[^,]+") do
      if not arcs[key] or seen[key] then
        return ARC_KEYS
      end
      seen[key] = true
      keys[#keys + 1] = key
    end
    if #keys ~= #ARC_KEYS then
      return ARC_KEYS
    end
    for _, key in ipairs(ARC_KEYS) do
      if not seen[key] then return ARC_KEYS end
    end
    return keys
  end
  for index, key in ipairs(ParseOrder(db.arcOrder)) do
    local slot = ARC_SLOTS[index]
    PlaceArc(arcs[key], slot[1], slot[2], 0, size)
    module.ApplyBarFill(arcs[key].bar, slot[1])
  end
  -- Pet innen an der eigenen Seite.
  local petSide = groups.player.health.side
  local petX = 0
  local petSize = size * PET_SCALE
  PlaceArc(groups.pet.health, petSide, "inner", petX, petSize)
  PlaceArc(groups.pet.power, petSide, "outer", petX, petSize)
  module.ApplyBarFill(groups.pet.health.bar, petSide)
  module.ApplyBarFill(groups.pet.power.bar, petSide)
  -- Ziel des Ziels und Fokus: Mini-Seiten aussen neben den Ziel-Arcs.
  local totSide = groups.target.health.side
  local sign = totSide == "left" and -1 or 1
  local totSize = size * TOT_SCALE
  local totX = sign * (RING_RADIUS.outer * size + RING_RADIUS.outer * totSize + TOT_MARGIN)
  for _, group in ipairs({ groups.tot, groups.focus }) do
    PlaceArc(group.health, totSide, "inner", totX, totSize)
    PlaceArc(group.power, totSide, "outer", totX, totSize)
    module.ApplyBarFill(group.health.bar, totSide)
    module.ApplyBarFill(group.power.bar, totSide)
  end
  -- Portraits.
  portraitLayouts = {
    player = { holder = portraits.player, side = groups.player.health.side, size = size,
      xBase = 0, groupXKey = "playerOffsetX", groupYKey = "playerOffsetY",
      portraitXKey = "playerPortraitOffsetX", portraitYKey = "playerPortraitOffsetY",
      showPortraitKey = "showPlayerPortrait" },
    pet = { holder = portraits.pet, side = petSide, size = petSize,
      xBase = petX, groupXKey = "petOffsetX", groupYKey = "petOffsetY",
      portraitXKey = "petPortraitOffsetX", portraitYKey = "petPortraitOffsetY",
      showPortraitKey = "showPetPortrait" },
    target = { holder = portraits.target, side = groups.target.health.side, size = size,
      xBase = 0, groupXKey = "targetOffsetX", groupYKey = "targetOffsetY",
      portraitXKey = "targetPortraitOffsetX", portraitYKey = "targetPortraitOffsetY",
      showPortraitKey = "showTargetPortrait" },
    targettarget = { holder = portraits.tot, side = totSide, size = totSize,
      xBase = totX, groupXKey = "totOffsetX", groupYKey = "totOffsetY",
      portraitXKey = "totPortraitOffsetX", portraitYKey = "totPortraitOffsetY",
      showPortraitKey = "showTargetTargetPortrait" },
    focus = { holder = portraits.focus, side = totSide, size = totSize,
      xBase = totX, groupXKey = "focusOffsetX", groupYKey = "focusOffsetY",
      portraitXKey = "focusPortraitOffsetX", portraitYKey = "focusPortraitOffsetY",
      showPortraitKey = "showFocusPortrait" },
  }
  PlacePortrait(portraits.player, groups.player.health.side, size, 0)
  PlacePortrait(portraits.pet, petSide, petSize, petX)
  PlacePortrait(portraits.target, groups.target.health.side, size, 0)
  PlacePortrait(portraits.tot, totSide, totSize, totX)
  PlacePortrait(portraits.focus, totSide, totSize, totX)
  PlaceTargetThreat()
  -- Sichere Klickbuttons duerfen im Kampf-Lockdown weder erzeugt noch
  -- umregistriert/verschoben werden. Die komplette Secure-Aktualisierung wird
  -- nach PLAYER_REGEN_ENABLED nachgeholt.
  if InCombatLockdown() then
    clickPending = true
  else
    CreateUnitClick("player")
    CreateUnitClick("pet")
    CreateUnitClick("target")
    CreateUnitClick("targettarget")
    CreateUnitClick("focus")
    CreateMenuButton("player")
    CreateMenuButton("pet")
    CreateMenuButton("target")
    local function ConfigureUnitButton(button, visible)
      if not button then return end
      if visible then
        RegisterUnitWatch(button)
      else
        UnregisterUnitWatch(button)
        button:Hide()
      end
    end
    local function ConfigurePortrait(unit, portraitVisible)
      ConfigureUnitButton(clicks[unit], db.enabled and portraitVisible)
      PlacePortraitClick(unit)
    end
    local function ConfigureMenu(unit, groupVisible)
      ConfigureUnitButton(menuButtons[unit], db.enabled and groupVisible)
      PlaceMenuButton(unit)
    end
    ConfigurePortrait("player", db.showPlayerPortrait)
    ConfigureMenu("player", true)
    ConfigurePortrait("pet", db.showPet and db.showPetPortrait)
    ConfigureMenu("pet", db.showPet)
    ConfigurePortrait("target", db.showTarget and db.showTargetPortrait)
    ConfigureMenu("target", db.showTarget)
    ConfigurePortrait("targettarget", db.showTargetTarget and db.showTargetTargetPortrait)
    ConfigurePortrait("focus", db.showFocus and db.showFocusPortrait)
    PlaceDebuffs(portraits.player, db.showPlayerPortrait, true)
    PlaceDebuffs(portraits.target, db.showTargetPortrait, true)
    PlaceDebuffs(portraits.focus, db.showFocusPortrait, false)
    PlaceTargetBuffs()
  end
  self:BuildCurves()
  self:PlaceTexts()
  self:Update()
  PlaceDragHandles()
end

---Aendert nur die Skalierung, ohne das Layout neu aufzubauen (Vorschau beim Ziehen).
---Klickflaechen und Zahlenseiten folgen erst mit ApplySettings.
---@param value number Skalierung von 1 bis 5.
function module:SetScale(value)
  GetDB().scale = value
  if frame then
    frame:SetScale(value)
    if editMode then
      PlaceDragHandles()
    end
  end
end

---Zeigt feste Vorschauwerte (zum Einrichten ohne Ziel/Begleiter/Kampf).
---Ausgeblendete Einheiten, Portraits und Stufen bleiben ausgeblendet.
function module:Preview()
  if not frame then
    return
  end
  frame:SetAlpha(1)
  local db = GetDB()
  local color = db.useHealthColor and db.healthColor or defaults.healthColor
  -- predicted: Leben einschliesslich eingehender Heilung.
  local function Set(group, health, predicted, power, powerToken)
    group:Show()
    group:SetAlpha(1)
    group.power:Show()
    for _, arc in ipairs({ group.health, group.power }) do
      arc:SetAlpha(1)
      arc.bar:SetMinMaxValues(0, 100)
    end
    group.health.bar:SetValue(health)
    group.power.bar:SetValue(power)
    local prediction = group.health.prediction
    SetStatusBarVertexColor(group.health.bar, color.r, color.g, color.b, 1)
    SetStatusBarVertexColor(prediction, color.r, color.g, color.b, 0.42)
    prediction:SetMinMaxValues(0, 100)
    prediction:SetValue(predicted)
    local powerColor = POWER_COLORS[powerToken] or POWER_COLORS.MANA
    if db.usePowerColor then
      powerColor = { db.powerColor.r, db.powerColor.g, db.powerColor.b }
    end
    SetStatusBarVertexColor(group.power.bar, powerColor[1], powerColor[2], powerColor[3], 1)
    if group.health.bar.svgTexture then
      group.health.svgBar:SetRadialProgressBarPercent(health / 100)
      group.health.svgPrediction:SetRadialProgressBarPercent(predicted / 100)
    end
    if group.power.bar.svgTexture then
      group.power.svgBar:SetRadialProgressBarPercent(power / 100)
    end
    -- Texte wie bei echten Einheiten im eingestellten Format, mit angenommenen Hoechstwerten:
    -- Mana deutlich groesser als Wut, Energie usw., die bis 100 reichen.
    local maxHealth = 5000
    local maxPower = (powerToken == "MANA" or not POWER_COLORS[powerToken]) and 3000 or 100
    WriteText(group.healthText, db["text" .. group.prefix .. "Health"], function()
      return maxHealth * health / 100
    end, function()
      return health
    end)
    WriteText(group.powerText, db["text" .. group.prefix .. "Power"], function()
      return maxPower * power / 100
    end, function()
      return power
    end)
    group.healthText:SetTextColor(color.r, color.g, color.b)
    group.powerText:SetTextColor(powerColor[1], powerColor[2], powerColor[3])
  end
  -- Ohne passende Einheit dient das Spielerbild als Platzhalter.
  local function SetPortrait(holder, unit, showPortrait, showLevel)
    holder:SetShown(showPortrait)
    holder:SetAlpha(1)
    holder.level:SetShown(showPortrait and showLevel)
    holder.level:SetAlpha(1)
    holder.level:SetText("60")
    if showPortrait then
      local source = UnitExistsForDisplay(unit, false) and unit or "player"
      SetPortraitTexture(holder.portrait, source)
      ApplyPortraitClassification(holder, source)
    end
  end

  local _, playerToken = UnitPowerType("player")
  Set(groups.player, 70, 85, 40, playerToken)
  SetPortrait(portraits.player, "player", db.showPlayerPortrait, db.showPlayerLevel)
  UpdatePlayerCombatRing()
  if db.showTarget then
    Set(groups.target, 55, 70, 30)
    SetPortrait(portraits.target, "target", db.showTargetPortrait, db.showTargetLevel)
  else
    groups.target:SetAlpha(0)
  end
  UpdateTargetThreat()
  if db.showTargetTarget then
    Set(groups.tot, 55, 70, 30)
    SetPortrait(portraits.tot, "targettarget", db.showTargetTargetPortrait, db.showTargetTargetLevel)
  else
    groups.tot:SetAlpha(0)
  end
  if db.showFocus then
    Set(groups.focus, 65, 80, 50)
    SetPortrait(portraits.focus, "focus", db.showFocusPortrait, db.showFocusLevel)
  else
    groups.focus:SetAlpha(0)
  end
  petShown = db.showPet
  groups.pet:SetShown(db.showPet)
  if db.showPet then
    Set(groups.pet, 80, 95, 60)
    SetPortrait(portraits.pet, "pet", db.showPetPortrait, db.showPetLevel)
    self:PlaceTexts()
  end
end

module.OnInitialize = function()
  EnsureDefaults()
end

module.OnLogin = function()
  frame = CreateFrame("Frame", "CleanHudArcsFrame", UIParent)
  frame:SetFrameStrata("BACKGROUND")
  frame:EnableMouse(false)
  groups.player = CreateSide(frame, "Player")
  groups.target = CreateSide(frame, "Target")
  groups.pet = CreateSide(frame, "Pet")
  groups.pet:Hide()
  groups.tot = CreateSide(frame, "Tot")
  groups.focus = CreateSide(frame, "Focus")
  portraits.player = CreatePortrait(groups.player, "Player", 40)
  portraits.player.combatPulse = portraits.player.ring:CreateAnimationGroup()
  portraits.player.combatPulse:SetLooping("BOUNCE")
  local pulse = portraits.player.combatPulse:CreateAnimation("Alpha")
  pulse:SetFromAlpha(0.3)
  pulse:SetToAlpha(1)
  pulse:SetDuration(0.55)
  portraits.pet = CreatePortrait(groups.pet, "Pet", 32)
  portraits.target = CreatePortrait(groups.target, "Target", 40)
  portraits.target.threat = groups.target:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  portraits.target.threat:SetSize(56, 14)
  portraits.target.threat:SetJustifyH("CENTER")
  portraits.target.threat:SetShadowOffset(1, -1)
  portraits.target.threat:SetShadowColor(0, 0, 0, 1)
  portraits.target.threat:Hide()
  portraits.tot = CreatePortrait(groups.tot, "Tot", 30)
  portraits.focus = CreatePortrait(groups.focus, "Focus", 30)
  CreateAuraContainer(portraits.player, "player", "HARMFUL", "debuffs", 0, groups.player)
  CreateAuraContainer(portraits.target, "target", "HELPFUL", "buffs", AURA_ICON_SIZE + AURA_ICON_GAP)
  CreateAuraContainer(portraits.target, "target", "HARMFUL", "debuffs", 0, groups.target)
  CreateAuraContainer(portraits.focus, "focus", "HARMFUL", "debuffs", 0, groups.focus)
  CreateDragHandle(L("drag_player"), groups.player, "playerOffsetX", "playerOffsetY")
  CreateDragHandle(L("drag_player_health_values"), groups.player, "playerHealthValuesOffsetX", "playerHealthValuesOffsetY", nil, true, false, nil, "health")
  CreateDragHandle(L("drag_player_power_values"), groups.player, "playerPowerValuesOffsetX", "playerPowerValuesOffsetY", nil, true, false, nil, "power")
  CreateDragHandle(L("drag_player_portrait"), groups.player, "playerPortraitOffsetX", "playerPortraitOffsetY",
    nil, false, true, "player")
  CreateDragHandle(L("drag_pet"), groups.pet, "petOffsetX", "petOffsetY", "showPet")
  CreateDragHandle(L("drag_pet_health_values"), groups.pet, "petHealthValuesOffsetX", "petHealthValuesOffsetY", "showPet", true, false, nil, "health")
  CreateDragHandle(L("drag_pet_power_values"), groups.pet, "petPowerValuesOffsetX", "petPowerValuesOffsetY", "showPet", true, false, nil, "power")
  CreateDragHandle(L("drag_pet_portrait"), groups.pet, "petPortraitOffsetX", "petPortraitOffsetY",
    "showPet", false, true, "pet")
  CreateDragHandle(L("drag_target"), groups.target, "targetOffsetX", "targetOffsetY", "showTarget")
  CreateDragHandle(L("drag_target_health_values"), groups.target, "targetHealthValuesOffsetX", "targetHealthValuesOffsetY", "showTarget", true, false, nil, "health")
  CreateDragHandle(L("drag_target_power_values"), groups.target, "targetPowerValuesOffsetX", "targetPowerValuesOffsetY", "showTarget", true, false, nil, "power")
  CreateDragHandle(L("drag_target_portrait"), groups.target, "targetPortraitOffsetX", "targetPortraitOffsetY",
    "showTarget", false, true, "target")
  CreateDragHandle(L("drag_target_threat"), groups.target, "targetThreatOffsetX", "targetThreatOffsetY",
    "showTarget", false, false, nil, nil, true)
  CreateDragHandle(L("drag_target_of_target"), groups.tot, "totOffsetX", "totOffsetY", "showTargetTarget")
  CreateDragHandle(L("drag_tot_health_values"), groups.tot, "totHealthValuesOffsetX", "totHealthValuesOffsetY", "showTargetTarget", true, false, nil, "health")
  CreateDragHandle(L("drag_tot_power_values"), groups.tot, "totPowerValuesOffsetX", "totPowerValuesOffsetY", "showTargetTarget", true, false, nil, "power")
  CreateDragHandle(L("drag_tot_portrait"), groups.tot, "totPortraitOffsetX", "totPortraitOffsetY",
    "showTargetTarget", false, true, "targettarget")
  CreateDragHandle(L("drag_focus"), groups.focus, "focusOffsetX", "focusOffsetY", "showFocus")
  CreateDragHandle(L("drag_focus_health_values"), groups.focus, "focusHealthValuesOffsetX", "focusHealthValuesOffsetY", "showFocus", true, false, nil, "health")
  CreateDragHandle(L("drag_focus_power_values"), groups.focus, "focusPowerValuesOffsetX", "focusPowerValuesOffsetY", "showFocus", true, false, nil, "power")
  CreateDragHandle(L("drag_focus_portrait"), groups.focus, "focusPortraitOffsetX", "focusPortraitOffsetY",
    "showFocus", false, true, "focus")
  module:BuildCurves()

  local unitEvents = {
    "UNIT_HEALTH",
    "UNIT_MAXHEALTH",
    "UNIT_POWER_UPDATE",
    "UNIT_MAXPOWER",
    "UNIT_DISPLAYPOWER",
    "UNIT_HEAL_PREDICTION",
    "UNIT_HEAL_ABSORB_AMOUNT_CHANGED",
  }
  for _, event in ipairs(unitEvents) do
    frame:RegisterUnitEvent(event, "player", "target", "targettarget")
  end
  frame:RegisterUnitEvent("UNIT_LEVEL", "player", "target", "targettarget")
  frame:RegisterUnitEvent("UNIT_AURA", "player", "target")
  -- SITUATION meldet nur Statuswechsel, LIST auch reine Wertaenderungen.
  frame:RegisterEvent("UNIT_THREAT_SITUATION_UPDATE")
  frame:RegisterUnitEvent("UNIT_THREAT_LIST_UPDATE", "target")
  frame:RegisterUnitEvent("UNIT_PORTRAIT_UPDATE", "player", "target", "targettarget")
  frame:RegisterUnitEvent("UNIT_FACTION", "player", "target", "targettarget")
  frame:RegisterUnitEvent("UNIT_CLASSIFICATION_CHANGED", "target", "targettarget")
  frame:RegisterUnitEvent("UNIT_TARGET", "target")
  local petEvents = CreateFrame("Frame", nil, frame)
  petEvents:RegisterUnitEvent("UNIT_PET", "player")
  petEvents:RegisterUnitEvent("UNIT_LEVEL", "pet")
  petEvents:RegisterUnitEvent("UNIT_PORTRAIT_UPDATE", "pet")
  petEvents:RegisterUnitEvent("UNIT_FACTION", "pet")
  petEvents:RegisterUnitEvent("UNIT_CLASSIFICATION_CHANGED", "pet")
  for _, event in ipairs(unitEvents) do
    petEvents:RegisterUnitEvent(event, "pet")
  end
  petEvents:SetScript("OnEvent", function()
    module:UpdatePet()
  end)
  -- Eigener Rahmen wie beim Begleiter: Fokus-Ereignisse aktualisieren nur den Fokus.
  local focusEvents = CreateFrame("Frame", nil, frame)
  focusEvents:RegisterEvent("PLAYER_FOCUS_CHANGED")
  focusEvents:RegisterEvent("PLAYER_REGEN_DISABLED")
  focusEvents:RegisterEvent("PLAYER_REGEN_ENABLED")
  for _, event in ipairs({
    "UNIT_LEVEL",
    "UNIT_PORTRAIT_UPDATE",
    "UNIT_FACTION",
    "UNIT_CLASSIFICATION_CHANGED",
  }) do
    focusEvents:RegisterUnitEvent(event, "focus")
  end
  for _, event in ipairs(unitEvents) do
    focusEvents:RegisterUnitEvent(event, "focus")
  end
  focusEvents:SetScript("OnEvent", function(_, event)
    module:UpdateFocus()
    if event ~= "PLAYER_FOCUS_CHANGED" then
      return
    end
    UpdateAuras()
    RefreshAuras(portraits.focus)
    -- Wie beim Zielwechsel nachfassen, falls die Auren beim Ereignis noch nicht bereitstehen.
    if C_Timer and C_Timer.After then
      C_Timer.After(0.15, function()
        UpdateAuras()
        RefreshAuras(portraits.focus)
      end)
    end
  end)
  for _, event in ipairs({
    "PLAYER_ENTERING_WORLD",
    "PLAYER_REGEN_DISABLED",
    "PLAYER_REGEN_ENABLED",
    "PLAYER_TARGET_CHANGED",
    "PLAYER_DEAD",
    "PLAYER_ALIVE",
    "PLAYER_UNGHOST",
    "PLAYER_LEVEL_UP",
    "DISPLAY_SIZE_CHANGED",
    "UI_SCALE_CHANGED",
  }) do
    frame:RegisterEvent(event)
  end
  frame:SetScript("OnEvent", function(_, event, unit)
    if event == "UNIT_THREAT_SITUATION_UPDATE" or event == "UNIT_THREAT_LIST_UPDATE" then
      UpdateTargetThreat()
    elseif event == "UNIT_AURA" then
      UpdateAuras()
    elseif event == "PLAYER_TARGET_CHANGED" then
      module:Update()
      RefreshAuras(portraits.target)
      if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
          module:Update()
          RefreshAuras(portraits.target)
        end)
        C_Timer.After(0.15, function()
          module:Update()
          RefreshAuras(portraits.target)
        end)
      end
    elseif event == "PLAYER_REGEN_DISABLED" then
      module:ApplySituationAlpha(true)
      module:UpdatePlayer()
      module:UpdatePet()
      module:UpdateTarget()
      module:UpdateTargetTarget()
      UpdateAuras()
      if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
          module:UpdatePlayer()
          module:UpdatePet()
          module:UpdateTarget()
          module:UpdateTargetTarget()
          UpdateAuras()
        end)
        C_Timer.After(0.15, function()
          module:UpdateTarget()
          module:UpdateTargetTarget()
          UpdateAuras()
        end)
      end
    elseif event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then
      module:PlaceTexts()
      module:Update()
    elseif event == "UNIT_TARGET" then
      module:UpdateTargetTarget()
    elseif event == "PLAYER_REGEN_ENABLED" then
      if clickPending and not InCombatLockdown() then
        -- Im Kampf aufgeschobene Secure-Aenderungen jetzt nachholen.
        clickPending = false
        module:ApplySettings()
      else
        module:UpdatePlayer()
        module:UpdatePet()
        module:UpdateTarget()
        module:UpdateTargetTarget()
      end
      module:ApplySituationAlpha(false)
      -- UnitAffectingCombat kann beim Event noch den alten Zustand liefern.
      if C_Timer and C_Timer.After then
        C_Timer.After(0.15, function()
          module:UpdatePlayer()
          module:UpdatePet()
        end)
      end
    elseif unit == "target" then
      module:UpdateTarget()
      UpdateAuras()
    elseif unit == "targettarget" then
      module:UpdateTargetTarget()
    elseif unit == "player" then
      module:UpdatePlayer()
      UpdateAuras()
    else
      if clickPending and not InCombatLockdown() then
        clickPending = false
        module:ApplySettings()
      end
      module:Update()
    end
  end)
  module:ApplySettings()
  UpdateAuras()
  -- Sonnen- und Mondstand aendern sich langsam, einmal pro Minute genuegt.
  if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(60, function()
      if GetDB().fillMode ~= "sphere" then
        return
      end
      for _, group in pairs(groups) do
        PlaceGloss(group.power)
      end
    end)
  end
end

-- Blizzard-Fenster nur ausblenden, solange das HUD eingeschaltet ist.
local function ApplyBlizzardVisibility()
  if CleanHud.Visibility and CleanHud.Visibility.Apply then
    CleanHud.Visibility.Apply()
  end
end

-- Ein geoeffnetes Einstellungsfenster zeigt sonst die Werte vor dem Befehl.
local function RefreshOptions()
  if CleanHud.Options and CleanHud.Options.Refresh then
    CleanHud.Options.Refresh()
  end
end

-- Zentrale Befehlsverarbeitung für /cleanhud.
-- Befehle: toggle|preview|size <n>|calib ...|calib reset|reset|options
function module.HandleCommand(msg)
  local db = GetDB()
  local cmd, a1, a2, a3 = strsplit(" ", msg)
  if cmd == "toggle" then
    db.enabled = not db.enabled
    module:ApplySettings()
    ApplyBlizzardVisibility()
    RefreshOptions()
  elseif cmd == "preview" then
    module:Preview()
  elseif cmd == "size" then
    -- Dieselben Grenzen wie im Einstellungsfenster.
    db.size = math.max(100, math.min(500, tonumber(a1) or db.size))
    module:ApplySettings()
    RefreshOptions()
  elseif cmd == "calib" then
    if a1 == "reset" then
      db.calibration.left = { start = 0.0783, finish = 0.6565, reverse = false }
      db.calibration.right = { start = 0.9217, finish = 0.6565, reverse = true }
      db.fillFeather = 0
      module:ApplySettings()
      RefreshOptions()
    else
      -- Zwei Formen: "calib left start 0.1" und Kurzform "calib start 0.1" (links).
      local keys = { start = true, finish = true, reverse = true }
      local side, key, raw, value
      if a2 and keys[a2] then
        side, key, raw = a1, a2, a3
      elseif a1 and keys[a1] then
        side, key, raw = "left", a1, a2
      end
      if key == "reverse" then
        if raw == "true" then value = true elseif raw == "false" then value = false end
      elseif key then
        value = tonumber(raw or "")
        if value and (value < 0 or value > 1) then value = nil end
      end
      if (side == "left" or side == "right") and value ~= nil then
        db.calibration[side][key] = value
        module:ApplySettings()
        RefreshOptions()
      else
        print(L("command_calibration_help"))
      end
    end
  elseif cmd == "reset" then
    CleanHudDB.arcs = nil
    EnsureDefaults()
    module:ApplySettings()
    ApplyBlizzardVisibility()
    RefreshOptions()
  elseif cmd == "options" then
    if CleanHud.Options and CleanHud.Options.Toggle then
      CleanHud.Options:Toggle()
    end
  else
    print(L("command_help"))
  end
end

CleanHud.ArcHud = module
CleanHud.RegisterModule(module)
