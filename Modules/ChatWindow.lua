-- ChatWindow: schmaler Rahmen fuer das Chat-Eingabefeld sowie eine frei waehlbare
-- Fenstergroesse ueber die 800 x 800 Punkte von Blizzard hinaus.
-- Lage und Verankerung des Hauptfensters bleiben immer beim Bearbeitungsmodus.

local module = {}
local L = CleanHud.L

local LINE_WIDTH = 1.5
local EDIT_BOX_PARTS = { "Left", "Mid", "Right" }
-- Das Eingabefeld ist 32 hoch, sichtbar ist nur die Mitte. Links und rechts schliesst
-- der Rahmen mit dem Hintergrund des Chatfensters ab.
local EDIT_BOX_INSETS = { 3, 6, 1, 6 }
local EDIT_BOX_FILL_ALPHA = 0.6
local GRIP_SIZE = 16
-- Grenzen aus Blizzards FloatingChatFrameTemplate.
local MIN_WIDTH, MIN_HEIGHT = 250, 120

-- Schluessel ist das Eingabefeld bzw. das Chatfenster.
local borders = {}
local grips = {}
-- Groessengrenzen vor der Aenderung; nur diese Fenster werden wieder zurueckgesetzt.
local originalBounds = {}
local hooksInstalled = false
local dragging = nil
-- Groesse des Hauptfensters laut Bearbeitungsmodus.
local blizzardWidth, blizzardHeight = nil, nil
local customSizeApplied = false
local editModeActive = false

local function IsBorderEnabled()
  return CleanHudDB ~= nil and CleanHudDB.thinChatBorder == true
end

local function IsResizeEnabled()
  return CleanHudDB ~= nil and CleanHudDB.resizableChat == true
end

-- Ruft callback fuer jedes vorhandene Chatfenster auf, auch fuer Fluesterfenster.
local function ForEachChat(callback)
  for _, name in ipairs(CHAT_FRAMES or {}) do
    local chat = _G[name]
    if chat and chat.Background then
      callback(chat)
    end
  end
end

-- Vier Linien statt einer SVG: das Eingabefeld hat kein festes Seitenverhaeltnis,
-- eine gestreckte SVG haette ungleich dicke Linien.
local function CreateLines(parent, insets)
  local left, top, right, bottom = insets[1], insets[2], insets[3], insets[4]
  local lines = {}
  for index = 1, 4 do
    lines[index] = parent:CreateTexture(nil, "BORDER")
    lines[index]:SetTexture("Interface\\Buttons\\WHITE8X8")
  end
  lines[1]:SetPoint("TOPLEFT", parent, "TOPLEFT", left, -top)
  lines[1]:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -right, -top)
  lines[2]:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", left, bottom)
  lines[2]:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -right, bottom)
  lines[3]:SetPoint("TOPLEFT", lines[1], "BOTTOMLEFT")
  lines[3]:SetPoint("BOTTOMLEFT", lines[2], "TOPLEFT")
  lines[4]:SetPoint("TOPRIGHT", lines[1], "BOTTOMRIGHT")
  lines[4]:SetPoint("BOTTOMRIGHT", lines[2], "TOPRIGHT")
  return lines
end

local function ApplyLines(lines, shown)
  local red, green, blue = CleanHud.GetBorderColor()
  for index, line in ipairs(lines) do
    -- Auf ganze Bildschirmpunkte runden, sonst wirken die Seiten verschieden dick.
    if index <= 2 then
      PixelUtil.SetHeight(line, LINE_WIDTH, 1)
    else
      PixelUtil.SetWidth(line, LINE_WIDTH, 1)
    end
    line:SetVertexColor(red, green, blue)
    line:SetShown(shown)
  end
end

local function SetPartsShown(prefix, parts, shown)
  for _, part in ipairs(parts) do
    local texture = _G[prefix .. part]
    if texture then
      texture:SetShown(shown)
    end
  end
end

local function AddBorder(editBox)
  local lines = CreateLines(editBox, EDIT_BOX_INSETS)
  -- Blizzards Rahmentexturen enthalten auch den dunklen Hintergrund.
  local fill = editBox:CreateTexture(nil, "BACKGROUND")
  fill:SetColorTexture(0, 0, 0, EDIT_BOX_FILL_ALPHA)
  fill:SetPoint("TOPLEFT", lines[1], "TOPLEFT")
  fill:SetPoint("BOTTOMRIGHT", lines[2], "BOTTOMRIGHT")
  borders[editBox] = { lines = lines, fill = fill }
  if editBox.SetFocusRegionsShown then
    -- Blizzard zeigt den Fokusrahmen bei jedem Aktivieren neu an.
    hooksecurefunc(editBox, "SetFocusRegionsShown", function(owner)
      if IsBorderEnabled() then
        SetPartsShown(owner:GetName() .. "Focus", EDIT_BOX_PARTS, false)
      end
    end)
  end
end

local function ApplyBorder(chat)
  local editBox = chat.editBox
  local enabled = IsBorderEnabled()
  if not editBox or not enabled and not borders[editBox] then
    return
  end
  if not borders[editBox] then
    AddBorder(editBox)
  end
  local entry = borders[editBox]
  local name = editBox:GetName()
  SetPartsShown(name, EDIT_BOX_PARTS, not enabled)
  SetPartsShown(name .. "Focus", EDIT_BOX_PARTS, not enabled and editBox:HasFocus())
  ApplyLines(entry.lines, enabled)
  entry.fill:SetShown(enabled)
end

local function PrimaryChat()
  return GENERAL_CHAT_DOCK and GENERAL_CHAT_DOCK.primary
end

-- Zieht die Groessengrenze auf Bildschirmgroesse. Im Bearbeitungsmodus gilt fuer das
-- Hauptfenster Blizzards Grenze, weil dessen Regler nur bis 800 reichen.
local function ApplyResizeBounds(chat)
  local bounds = originalBounds[chat]
  if not IsResizeEnabled() or editModeActive and chat == PrimaryChat() then
    if bounds then
      originalBounds[chat] = nil
      chat:SetResizeBounds(bounds.minWidth, bounds.minHeight, bounds.maxWidth, bounds.maxHeight)
    end
    return
  end
  if not bounds then
    local minWidth, minHeight, maxWidth, maxHeight = chat:GetResizeBounds()
    bounds = { minWidth = minWidth, minHeight = minHeight, maxWidth = maxWidth, maxHeight = maxHeight }
    originalBounds[chat] = bounds
  end
  chat:SetResizeBounds(bounds.minWidth, bounds.minHeight,
    math.max(bounds.maxWidth or 0, UIParent:GetWidth()), math.max(bounds.maxHeight or 0, UIParent:GetHeight()))
end

-- Setzt die eigene Groesse des Hauptfensters oder stellt die des Bearbeitungsmodus her.
-- Angedockte Fenster folgen dem Hauptfenster von selbst.
local function ApplySize()
  local chat = PrimaryChat()
  if not chat or editModeActive then
    return
  end
  local saved = IsResizeEnabled() and CleanHudDB.chatSize
  if saved then
    customSizeApplied = true
    chat:SetSize(
      math.max(MIN_WIDTH, math.min(UIParent:GetWidth(), saved.width)),
      math.max(MIN_HEIGHT, math.min(UIParent:GetHeight(), saved.height)))
  elseif customSizeApplied then
    customSizeApplied = false
    chat:SetSize(blizzardWidth, blizzardHeight)
  end
end

-- Wachstumsrichtung je Achse aus dem Ankerpunkt: 1 nach rechts/oben, -1 nach links/unten.
-- Mittig verankerte Achsen wachsen nach beiden Seiten, daher doppelter Faktor.
local function GrowDirection(chat)
  local point = chat:GetPoint(1) or "BOTTOMLEFT"
  local directionX = point:find("RIGHT") and -1 or 1
  local directionY = point:find("TOP") and -1 or 1
  local factorX = (point:find("LEFT") or point:find("RIGHT")) and 1 or 2
  local factorY = (point:find("TOP") or point:find("BOTTOM")) and 1 or 2
  return directionX, directionY, factorX, factorY
end

-- Der Griff sitzt an der Ecke gegenueber dem Anker; nur sie bewegt sich mit der Maus.
local function PlaceGrip(grip, chat)
  local directionX, directionY = GrowDirection(PrimaryChat())
  local corner = (directionY > 0 and "TOP" or "BOTTOM") .. (directionX > 0 and "RIGHT" or "LEFT")
  grip:ClearAllPoints()
  grip:SetPoint(corner, chat, corner)
  -- Blizzards Symbol zeigt nach rechts unten und wird passend gespiegelt.
  local left, right = 0, 1
  local top, bottom = 0, 1
  if directionX < 0 then left, right = 1, 0 end
  if directionY > 0 then top, bottom = 1, 0 end
  for _, texture in ipairs({ grip:GetNormalTexture(), grip:GetHighlightTexture(), grip:GetPushedTexture() }) do
    texture:SetTexCoord(left, right, top, bottom)
  end
end

-- Abgedockte Fenster haben Blizzards eigenen Griff.
local function CanShowGrip(chat)
  return IsResizeEnabled() and not editModeActive and chat.isDocked and not chat.isUninteractable
end

local function StopDragging(grip)
  if dragging ~= grip then
    return
  end
  dragging = nil
  grip:SetScript("OnUpdate", nil)
  -- hasBeenFaded: Blizzards Merker fuer das bei Mauskontakt aufgehellte Fenster.
  if not grip.chat.hasBeenFaded then
    grip:Hide()
  end
end

local function StartDragging(grip)
  local chat = PrimaryChat()
  local startX, startY = GetCursorPosition()
  local startWidth, startHeight = chat:GetSize()
  local scale = chat:GetEffectiveScale()
  local directionX, directionY, factorX, factorY = GrowDirection(chat)
  dragging = grip
  grip:SetScript("OnUpdate", function()
    local x, y = GetCursorPosition()
    -- Schon hier begrenzen, damit keine unerreichbaren Werte gespeichert werden.
    local width = startWidth + (x - startX) / scale * directionX * factorX
    local height = startHeight + (y - startY) / scale * directionY * factorY
    CleanHudDB.chatSize = {
      width = math.floor(math.max(MIN_WIDTH, math.min(UIParent:GetWidth(), width))),
      height = math.floor(math.max(MIN_HEIGHT, math.min(UIParent:GetHeight(), height))),
    }
    ApplySize()
  end)
end

local function AddGrip(chat)
  local grip = CreateFrame("Button", nil, chat)
  grip.chat = chat
  grip:SetSize(GRIP_SIZE, GRIP_SIZE)
  grip:SetFrameLevel(chat:GetFrameLevel() + 10)
  grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
  grip:SetScript("OnMouseDown", function(self, mouseButton)
    if mouseButton == "LeftButton" then
      GameTooltip:Hide()
      StartDragging(self)
    end
  end)
  grip:SetScript("OnMouseUp", function(self, mouseButton)
    if mouseButton == "LeftButton" then
      StopDragging(self)
    elseif mouseButton == "RightButton" and not dragging then
      CleanHudDB.chatSize = nil
      ApplySize()
    end
  end)
  grip:SetScript("OnHide", StopDragging)
  grip:SetScript("OnEnter", function(self)
    if dragging then
      return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:AddLine(L("chat_resize_drag"), 1, 1, 1)
    GameTooltip:AddLine(L("chat_resize_reset"), 1, 1, 1)
    GameTooltip:Show()
  end)
  grip:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)
  grip:Hide()
  grips[chat] = grip
  return grip
end

local function UpdateGrip(chat, shown)
  local grip = grips[chat]
  if shown and CanShowGrip(chat) then
    grip = grip or AddGrip(chat)
    PlaceGrip(grip, chat)
    grip:Show()
  elseif grip and dragging ~= grip then
    grip:Hide()
  end
end

-- Meldet eine vom Bearbeitungsmodus gesetzte Breite oder Hoehe.
local function OnBlizzardSize(width, height)
  -- Mit Toleranz, weil GetWidth und GetHeight Fliesskommareste liefern koennen.
  local changed = math.abs(width - blizzardWidth) > 0.5 or math.abs(height - blizzardHeight) > 0.5
  blizzardWidth, blizzardHeight = width, height
  if editModeActive then
    -- Eine Aenderung im Bearbeitungsmodus ersetzt die eigene Groesse.
    if changed then
      CleanHudDB.chatSize = nil
    end
    return
  end
  ApplySize()
end

local function InstallHooks()
  local chat = PrimaryChat()
  if hooksInstalled or not chat then
    return
  end
  hooksInstalled = true
  blizzardWidth, blizzardHeight = chat:GetSize()
  if chat.UpdateSystemSettingWidth and chat.OnEditModeEnter then
    -- Jede Methode setzt nur eine Achse; die andere kann noch die eigene Groesse haben.
    hooksecurefunc(chat, "UpdateSystemSettingWidth", function(owner)
      OnBlizzardSize(owner:GetWidth(), blizzardHeight)
    end)
    hooksecurefunc(chat, "UpdateSystemSettingHeight", function(owner)
      OnBlizzardSize(blizzardWidth, owner:GetHeight())
    end)
    hooksecurefunc(chat, "OnEditModeEnter", function(owner)
      editModeActive = true
      if customSizeApplied then
        customSizeApplied = false
        owner:SetSize(blizzardWidth, blizzardHeight)
      end
      ApplyResizeBounds(owner)
      ForEachChat(function(other) UpdateGrip(other, false) end)
    end)
    hooksecurefunc(chat, "OnEditModeExit", function(owner)
      editModeActive = false
      ApplyResizeBounds(owner)
      ApplySize()
    end)
  end
  -- Der Griff erscheint und verschwindet zusammen mit Blizzards Bedienelementen.
  hooksecurefunc("FCF_FadeInChatFrame", function(owner) UpdateGrip(owner, true) end)
  hooksecurefunc("FCF_FadeOutChatFrame", function(owner) UpdateGrip(owner, false) end)
  -- Fluesterfenster entstehen erst bei Bedarf.
  hooksecurefunc("FCF_OpenTemporaryWindow", function() module.Apply() end)
end

---Faerbt die Rahmen der Eingabefelder neu oder stellt die Originalrahmen wieder her.
function module.ApplyBorders()
  ForEachChat(ApplyBorder)
end

---Wendet Rahmen und Fenstergroesse nach den Optionen an.
function module.Apply()
  if not CleanHudDB then
    return
  end
  InstallHooks()
  module.ApplyBorders()
  ForEachChat(function(chat)
    ApplyResizeBounds(chat)
    if not IsResizeEnabled() then
      UpdateGrip(chat, false)
    end
  end)
  ApplySize()
end

function module.OnLogin()
  module.Apply()
  -- Eine kleinere Bildschirmflaeche begrenzt auch die gespeicherte Groesse.
  local events = CreateFrame("Frame")
  events:RegisterEvent("DISPLAY_SIZE_CHANGED")
  events:RegisterEvent("UI_SCALE_CHANGED")
  events:SetScript("OnEvent", module.Apply)
end

CleanHud.ChatWindow = module
CleanHud.RegisterModule(module)
