-- MinimapButton: oeffnet die Optionen und laesst sich am Minimap-Rand verschieben.

local module = {}
local L = CleanHud.L
local button = nil
local angle = 225

local function SetMediaTexture(texture, path)
  local ok, result = pcall(texture.SetTexture, texture, path)
  CleanHud.DebugAsset("PNG", path, ok and result ~= false)
end

local function ButtonDB()
  return CleanHudDB and CleanHudDB.minimapButton
end

local function PlaceButton()
  if not button or not Minimap then
    return
  end
  local radius = math.min(Minimap:GetWidth(), Minimap:GetHeight()) / 2 + 5
  local radians = math.rad(angle)
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(radians) * radius, math.sin(radians) * radius)
end

local function UpdateAngleFromCursor()
  if not Minimap then
    return
  end
  local cursorX, cursorY = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  cursorX, cursorY = cursorX / scale, cursorY / scale
  local centerX, centerY = Minimap:GetCenter()
  angle = math.deg(math.atan2(cursorY - centerY, cursorX - centerX))
  PlaceButton()
end

local function CreateButton()
  if button or not Minimap then
    return
  end

  local db = ButtonDB()
  angle = db.angle or angle
  button = CreateFrame("Button", "CleanHudMinimapButton", Minimap)
  button:SetSize(32, 32)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(Minimap:GetFrameLevel() + 10)
  button:RegisterForClicks("LeftButtonUp")

  local iconBackground = button:CreateTexture(nil, "ARTWORK")
  SetMediaTexture(iconBackground, "Interface\\AddOns\\CleanHud\\media\\minimap_backdrop.png")
  iconBackground:SetSize(26, 26)
  iconBackground:SetPoint("CENTER")

  local icon = button:CreateTexture(nil, "ARTWORK", nil, 1)
  SetMediaTexture(icon, "Interface\\AddOns\\CleanHud\\media\\logo_cleanhud.png")
  icon:SetSize(23, 23)
  icon:SetPoint("CENTER", button, "CENTER", 0, 0)

  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
  border:SetSize(54, 54)
  border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)

  local highlight = button:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
  highlight:SetAllPoints()
  highlight:SetBlendMode("ADD")

  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("CleanHud")
    GameTooltip:AddLine(L("minimap_click"), 1, 1, 1)
    GameTooltip:AddLine(L("minimap_drag"), 1, 1, 1)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)
  button:SetScript("OnMouseDown", function(self, mouseButton)
    if mouseButton ~= "LeftButton" then
      return
    end
    local cursorX, cursorY = GetCursorPosition()
    self.dragStartX, self.dragStartY = cursorX, cursorY
    self.dragged = false
    self:SetScript("OnUpdate", function(owner)
      local x, y = GetCursorPosition()
      local dx, dy = x - owner.dragStartX, y - owner.dragStartY
      if not owner.dragged and dx * dx + dy * dy >= 25 then
        owner.dragged = true
      end
      if owner.dragged then
        UpdateAngleFromCursor()
      end
    end)
  end)
  button:SetScript("OnMouseUp", function(self, mouseButton)
    if mouseButton ~= "LeftButton" then
      return
    end
    self:SetScript("OnUpdate", nil)
    if self.dragged then
      db.angle = angle
    elseif CleanHud.Options and CleanHud.Options.Toggle then
      CleanHud.Options:Toggle()
    end
    self.dragged = false
  end)

  PlaceButton()
  Minimap:HookScript("OnSizeChanged", PlaceButton)
end

function module.OnInitialize()
  CleanHudDB.minimapButton = CleanHudDB.minimapButton or {}
  if CleanHudDB.minimapButton.angle == nil then
    CleanHudDB.minimapButton.angle = angle
  end
end

function module.OnLogin()
  CreateButton()
end

CleanHud.MinimapButton = module
CleanHud.RegisterModule(module)
