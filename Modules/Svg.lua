-- CleanHud: SVG-Hilfen fuer das HUD und die schmalen Rahmen. Wird vor allen Modulen geladen,
-- die Grafiken anzeigen.

local module = {}

local SVG_RETRY_DELAYS = { 0.15, 0.5, 1.25 }

local function LoadSVGTexture(texture, path)
  local svgSetMethod = texture and texture.SetSVG
  if not svgSetMethod then
    return false
  end
  local ok, success = pcall(svgSetMethod, texture, path)
  return ok and success == true
end

---Laedt eine SVG in eine Textur und wiederholt den Versuch bei einem Fehlschlag.
---@param texture table Textur oder Vektorebene
---@param path string Pfad der SVG-Datei
---@param onComplete function|nil Rueckruf mit true bei Erfolg, sonst false
---@return boolean succeeded Ergebnis des ersten Versuchs
function module.SetSVGTexture(texture, path, onComplete)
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
---@param statusBar table StatusBar, die den Ausschnitt erhaelt
---@param arc table Rahmen, der die volle Groesse der SVG vorgibt
function module.CreateBarClip(statusBar, arc)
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
---@param statusBar table StatusBar mit Ausschnitt aus CreateBarClip
---@param path string Pfad der SVG-Datei
function module.SetStatusBarSVG(statusBar, path)
  local clip = statusBar.clip
  statusBar.svgTexture = nil
  statusBar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  statusBar:SetOrientation("VERTICAL")
  local fill = statusBar:GetStatusBarTexture()
  fill:SetAlpha(0)
  clip:ClearAllPoints()
  clip:SetPoint("BOTTOMLEFT", statusBar, "BOTTOMLEFT")
  clip:SetPoint("TOPRIGHT", fill, "TOPRIGHT")
  module.SetSVGTexture(clip.texture, path)
  statusBar.clippedTexture = clip.texture
  clip:Show()
end

---Faerbt die sichtbare SVG-Fuellung einer StatusBar; die Farbwerte duerfen geschuetzt sein.
---@return boolean succeeded false, wenn noch keine SVG gesetzt ist
function module.SetStatusBarVertexColor(statusBar, red, green, blue, alpha)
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
---@param parent table Elternrahmen
---@param subLevel number Zeichenreihenfolge innerhalb der Ebene OVERLAY
---@return table layer anfangs ausgeblendet
function module.CreateVectorLayer(parent, subLevel)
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

CleanHud.Svg = module
