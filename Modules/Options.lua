-- CleanHud: vollstaendiges Optionsfenster.
-- Die Optionen schreiben direkt in CleanHudDB bzw. CleanHudDB.arcs und
-- rufen danach die passenden Apply-Funktionen der Module auf.

local module = {}
local L = CleanHud.L
local PANEL_WIDTH, PANEL_HEIGHT = 390, 540
local ROW_HEIGHT, SECTION_HEIGHT = 27, 30
local rows = {}
local positionRows = {}
local tabRows = {}
local tabs = {}
local panel, scrollChild, scrollFrame
local activeTab = "general"
local currentTab = "general"
local decimalComma = GetLocale and GetLocale() == "deDE"

local TEXT_MODES = { "none", "percent", "value", "both" }
local FILL_MODES = { "vertical", "sphere", "radial" }
local POSITION_KEYS = {
  playerOffsetX = true, playerOffsetY = true,
  petOffsetX = true, petOffsetY = true,
  targetOffsetX = true, targetOffsetY = true,
  totOffsetX = true, totOffsetY = true,
}

local function ChoiceLabel(value)
  local key = "choice_" .. tostring(value)
  local label = L(key)
  return label == key and tostring(value) or label
end

local function ArcDB()
  return CleanHudDB and CleanHudDB.arcs
end

local function CoreDB()
  return CleanHudDB
end

local function Apply()
  if CleanHud and CleanHud.ArcHud and CleanHud.ArcHud.ApplySettings then
    CleanHud.ArcHud:ApplySettings()
  end
  if CleanHud and CleanHud.Visibility and CleanHud.Visibility.Apply then
    CleanHud.Visibility.Apply()
  end
end

local function NewLabel(parent, value, font)
  local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormalSmall")
  fs:SetText(value)
  return fs
end

local function AddTooltip(frame, key)
  if not frame or not key then return end
  local text = L("tooltip_" .. key)
  if text == "tooltip_" .. key then return end
  frame:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(text)
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function NewRow(height)
  local row = CreateFrame("Frame", nil, scrollChild)
  row:SetSize(PANEL_WIDTH - 48, height or ROW_HEIGHT)
  row:EnableMouse(true)
  row.tab = currentTab
  rows[#rows + 1] = row
  tabRows[currentTab] = tabRows[currentTab] or {}
  tabRows[currentTab][#tabRows[currentTab] + 1] = row
  return row
end

local function FormatNumber(value, format)
  local result = format and string.format(format, value) or tostring(value)
  if decimalComma then result = result:gsub("%.", ",") end
  return result
end

local function ParseNumber(text)
  local normalized = strtrim(text or ""):gsub(",", ".")
  return tonumber(normalized)
end

local function LabelRow(label)
  local row = NewRow()
  local fs = NewLabel(row, label)
  fs:SetPoint("LEFT", row, "LEFT", 5, 0)
  return row
end

local function AddSection(label)
  local row = NewRow(SECTION_HEIGHT)
  local fs = NewLabel(row, label, "GameFontNormal")
  fs:SetPoint("LEFT", row, "LEFT", 5, -4)
  return row
end

local function AddCheck(label, key, isCore)
  local row = LabelRow(label)
  local db = isCore and CoreDB or ArcDB
  local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  cb:SetScript("OnClick", function(self)
    local target = db()
    if target then
      target[key] = self:GetChecked() and true or false
      Apply()
    end
  end)
  local function Refresh()
    local target = db()
    if target then cb:SetChecked(target[key] == true) end
  end
  row.Refresh = Refresh
  AddTooltip(row, key)
  AddTooltip(cb, key)
  return row
end

local function AddNumber(label, key, minValue, maxValue, format, isCore)
  local row = LabelRow(label)
  if POSITION_KEYS[key] then positionRows[#positionRows + 1] = row end
  local eb = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
  eb:SetSize(65, 20)
  eb:SetPoint("RIGHT", row, "RIGHT", -7, 0)
  eb:SetAutoFocus(false)
  eb:SetNumeric(false)
  eb:SetJustifyH("RIGHT")
  local function Refresh()
    local db = isCore and CoreDB() or ArcDB()
    if not db then return end
    local value = tonumber(db[key]) or 0
    eb:SetText(FormatNumber(value, format))
  end
  local function Commit()
    local db = isCore and CoreDB() or ArcDB()
    if not db then return end
    local value = ParseNumber(eb:GetText())
    if value then
      if minValue then value = math.max(minValue, value) end
      if maxValue then value = math.min(maxValue, value) end
      db[key] = value
      Apply()
    end
    Refresh()
    eb:ClearFocus()
  end
  eb:SetScript("OnEnterPressed", Commit)
  eb:SetScript("OnEditFocusLost", Commit)
  eb:SetScript("OnEscapePressed", function(self) Refresh(); self:ClearFocus() end)
  row.Refresh = Refresh
  AddTooltip(row, key)
  AddTooltip(eb, key)
  return row
end

local function AddCycle(label, key, choices, isCore)
  local row = LabelRow(label)
  local btn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  btn:SetSize(105, 22)
  btn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  local function Refresh()
    local db = isCore and CoreDB() or ArcDB()
    if not db then return end
    btn:SetText(ChoiceLabel(db[key] or choices[1]))
  end
  btn:SetScript("OnClick", function()
    local db = isCore and CoreDB() or ArcDB()
    if not db then return end
    local current = db[key]
    local index = 0
    for i, value in ipairs(choices) do
      if value == current then index = i; break end
    end
    db[key] = choices[(index % #choices) + 1]
    Refresh()
    Apply()
  end)
  row.Refresh = Refresh
  AddTooltip(row, key)
  AddTooltip(btn, key)
  return row
end

local function AddDropdown(label, key, choices)
  local row = LabelRow(label)
  local dropdown = CreateFrame("Frame", nil, row, "UIDropDownMenuTemplate")
  dropdown:SetPoint("RIGHT", row, "RIGHT", 8, 0)
  UIDropDownMenu_SetWidth(dropdown, 130)
  UIDropDownMenu_Initialize(dropdown, function(_, level)
    for _, value in ipairs(choices) do
      local selectedValue = value
      local info = UIDropDownMenu_CreateInfo()
      info.text = ChoiceLabel(selectedValue)
      info.value = selectedValue
      info.func = function()
        local db = ArcDB()
        if not db then return end
        db[key] = selectedValue
        UIDropDownMenu_SetSelectedValue(dropdown, selectedValue)
        UIDropDownMenu_SetText(dropdown, ChoiceLabel(selectedValue))
        Apply()
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  local function Refresh()
    local db = ArcDB()
    if not db then return end
    local value = db[key]
    -- Alte Versionen speicherten "linear" fuer vertikale Fuellung.
    if value == "linear" then value = "vertical" end
    UIDropDownMenu_SetSelectedValue(dropdown, value)
    UIDropDownMenu_SetText(dropdown, ChoiceLabel(value))
  end
  row.Refresh = Refresh
  AddTooltip(row, key)
  AddTooltip(dropdown, key)
  AddTooltip(dropdown.Button, key)
  return row
end

local function AddColor(label, key)
  local row = LabelRow(label)
  local swatch = CreateFrame("Button", nil, row)
  swatch:SetSize(42, 18)
  swatch:SetPoint("RIGHT", row, "RIGHT", -6, 0)
  local tex = swatch:CreateTexture(nil, "BACKGROUND")
  tex:SetAllPoints()
  tex:SetColorTexture(1, 1, 1, 1)
  swatch.texture = tex

  local function Refresh()
    local db = ArcDB()
    local color = db and db[key]
    if color then
      tex:SetColorTexture(color.r or 1, color.g or 1, color.b or 1, 1)
    end
  end
  swatch:SetScript("OnClick", function()
    local db = ArcDB()
    if not db or not db[key] then return end
    local old = db[key]
    local info = {
      r = old.r or 1, g = old.g or 1, b = old.b or 1,
      hasOpacity = false,
      swatchFunc = function()
        local r, g, b = ColorPickerFrame:GetColorRGB()
        db[key] = { r = r, g = g, b = b }
        Refresh()
        Apply()
      end,
      cancelFunc = function(previous)
        if previous then db[key] = { r = previous.r, g = previous.g, b = previous.b } end
        Refresh()
        Apply()
      end,
      previousValues = { r = old.r or 1, g = old.g or 1, b = old.b or 1 },
    }
    if ColorPickerFrame.SetupColorPickerAndShow then
      ColorPickerFrame:SetupColorPickerAndShow(info)
    else
      ColorPickerFrame.func = info.swatchFunc
      ColorPickerFrame.cancelFunc = info.cancelFunc
      ColorPickerFrame:SetColorRGB(info.r, info.g, info.b)
      ColorPickerFrame:Show()
    end
  end)
  row.Refresh = Refresh
  AddTooltip(row, key)
  AddTooltip(swatch, key)
  return row
end

local function AddNestedNumber(label, side, field, minValue, maxValue)
  local row = LabelRow(label)
  local eb = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
  eb:SetSize(65, 20)
  eb:SetPoint("RIGHT", row, "RIGHT", -7, 0)
  eb:SetAutoFocus(false)
  eb:SetJustifyH("RIGHT")
  local function Refresh()
    local db = ArcDB()
    local value = db and db.calibration and db.calibration[side] and db.calibration[side][field]
    if value ~= nil then eb:SetText(FormatNumber(value)) end
  end
  local function Commit()
    local db = ArcDB()
    local value = ParseNumber(eb:GetText())
    if db and value then
      value = math.max(minValue, math.min(maxValue, value))
      db.calibration[side][field] = value
      Apply()
    end
    Refresh()
    eb:ClearFocus()
  end
  eb:SetScript("OnEnterPressed", Commit)
  eb:SetScript("OnEditFocusLost", Commit)
  eb:SetScript("OnEscapePressed", function(self) Refresh(); self:ClearFocus() end)
  row.Refresh = Refresh
  AddTooltip(row, side .. "_" .. field)
  AddTooltip(eb, side .. "_" .. field)
  return row
end

local function AddNestedCheck(label, side, field)
  local row = LabelRow(label)
  local cb = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  cb:SetScript("OnClick", function(self)
    local db = ArcDB()
    if db then
      db.calibration[side][field] = self:GetChecked() and true or false
      Apply()
    end
  end)
  row.Refresh = function()
    local db = ArcDB()
    if db then cb:SetChecked(db.calibration[side][field] == true) end
  end
  AddTooltip(row, side .. "_" .. field)
  AddTooltip(cb, side .. "_" .. field)
  return row
end

local function AddButton(label, callback, tooltipKey)
  local row = NewRow(32)
  local btn = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
  btn:SetSize(180, 24)
  btn:SetPoint("CENTER")
  btn:SetText(label)
  btn:SetScript("OnClick", callback)
  AddTooltip(row, tooltipKey)
  AddTooltip(btn, tooltipKey)
  return row
end

local function RefreshAll()
  for _, row in ipairs(rows) do
    if row.Refresh then row.Refresh() end
  end
end

local function LayoutRows(tab)
  local y = -8
  for _, row in ipairs(tabRows[tab] or {}) do
    row:Show()
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, y)
    y = y - row:GetHeight()
  end
  for _, row in ipairs(rows) do
    if row.tab ~= tab then row:Hide() end
  end
  scrollChild:SetHeight(math.max(1, -y + 8))
end

local function SetActiveTab(tab)
  activeTab = tab
  for _, entry in ipairs(tabs) do
    if entry.id == tab then entry.button:Disable() else entry.button:Enable() end
  end
  LayoutRows(tab)
  if scrollFrame then scrollFrame:SetVerticalScroll(0) end
end

function module.CreatePanel()
  if panel then return panel end

  panel = CreateFrame("Frame", "CleanHud_OptionsPanel", UIParent, "BackdropTemplate")
  panel:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
  panel:SetPoint("CENTER")
  panel:SetFrameStrata("DIALOG")
  panel:SetMovable(true)
  panel:EnableMouse(true)
  panel:RegisterForDrag("LeftButton")
  panel:SetScript("OnDragStart", panel.StartMoving)
  panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
  panel:SetScript("OnShow", function()
    if CleanHud.ArcHud and CleanHud.ArcHud.SetEditMode then
      CleanHud.ArcHud:SetEditMode(true)
    end
  end)
  panel:SetScript("OnHide", function()
    if CleanHud.ArcHud and CleanHud.ArcHud.SetEditMode then
      CleanHud.ArcHud:SetEditMode(false)
    end
  end)
  panel:SetClampedToScreen(true)
  panel:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 8, right = 8, top = 8, bottom = 8 },
  })

  local title = NewLabel(panel, L("title"), "GameFontNormalLarge")
  local titleWidth = title:GetStringWidth()
  local titleLogo = panel:CreateTexture(nil, "ARTWORK")
  titleLogo:SetTexture("Interface\\AddOns\\CleanHud\\media\\cleanhud_logo")
  titleLogo:SetSize(22, 22)
  titleLogo:SetPoint("CENTER", panel, "TOP", -(titleWidth + 28) / 2 + 11, -20)
  title:ClearAllPoints()
  title:SetPoint("LEFT", titleLogo, "RIGHT", 6, 0)

  local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, -4)

  local tabDefinitions = {
    { id = "general", label = L("tab_general") },
    { id = "positions", label = L("tab_positions") },
    { id = "opacity", label = L("tab_opacity") },
    { id = "colors", label = L("tab_colors") },
    { id = "values", label = L("tab_values") },
    { id = "elements", label = L("tab_elements") },
    { id = "advanced", label = L("tab_advanced") },
  }
  tabs = {}
  for index, definition in ipairs(tabDefinitions) do
    local tabId = definition.id
    local button = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    local column = (index - 1) % 4
    local tabRow = math.floor((index - 1) / 4)
    local rowColumnOffset = tabRow == 1 and 0.5 or 0
    button:SetSize(82, 22)
    button:SetPoint("TOPLEFT", panel, "TOPLEFT", 20 + (column + rowColumnOffset) * 83, -42 - tabRow * 23)
    button:SetText(definition.label)
    button:SetScript("OnClick", function() SetActiveTab(tabId) end)
    tabs[#tabs + 1] = { id = tabId, button = button }
  end

  scrollFrame = CreateFrame("ScrollFrame", "CleanHudOptionsScroll", panel, "UIPanelScrollFrameTemplate")
  scrollFrame:SetPoint("TOPLEFT", panel, "TOPLEFT", 18, -94)
  scrollFrame:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -34, 16)
  scrollChild = CreateFrame("Frame", nil, scrollFrame)
  scrollChild:SetSize(PANEL_WIDTH - 58, 1)
  scrollFrame:SetScrollChild(scrollChild)

  -- Allgemein
  AddSection(L("section_general"))
  AddCheck(L("arcs_enabled"), "enabled")
  AddDropdown(L("bar_shape"), "fillMode", FILL_MODES)
  AddNumber(L("scale"), "scale", 0.05, 2.0, "%.2f")
  AddNumber(L("size"), "size", 100, 600, "%.0f")

  currentTab = "positions"
  AddSection(L("section_positions"))
  LabelRow(L("drag_hint"))
  AddNumber(L("player_x"), "playerOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_y"), "playerOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("pet_x"), "petOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_y"), "petOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_x"), "targetOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_y"), "targetOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_of_target_x"), "totOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_of_target_y"), "totOffsetY", -1000, 1000, "%.0f")

  currentTab = "opacity"
  AddSection(L("section_opacity"))
  AddNumber(L("in_combat"), "alphaCombat", 0.05, 1.0, "%.2f")
  AddNumber(L("with_target"), "alphaTarget", 0.05, 1.0, "%.2f")
  AddNumber(L("at_rest"), "alphaRest", 0.05, 1.0, "%.2f")
  AddCheck(L("idle_fade"), "fadeAtRest")
  AddNumber(L("idle_alpha"), "idleAlpha", 0.05, 1.0, "%.2f")

  currentTab = "colors"
  AddSection(L("section_colors"))
  AddCheck(L("custom_health_color"), "useHealthColor")
  AddColor(L("choose_health_color"), "healthColor")
  AddCheck(L("custom_power_color"), "usePowerColor")
  AddColor(L("choose_power_color"), "powerColor")

  currentTab = "values"
  AddSection(L("section_numbers"))
  AddDropdown(L("player_health"), "textPlayerHealth", TEXT_MODES)
  AddDropdown(L("player_power"), "textPlayerPower", TEXT_MODES)
  AddDropdown(L("pet_health"), "textPetHealth", TEXT_MODES)
  AddDropdown(L("pet_power"), "textPetPower", TEXT_MODES)
  AddDropdown(L("target_health"), "textTargetHealth", TEXT_MODES)
  AddDropdown(L("target_power"), "textTargetPower", TEXT_MODES)
  AddDropdown(L("target_of_target_health"), "textTotHealth", TEXT_MODES)
  AddDropdown(L("target_of_target_power"), "textTotPower", TEXT_MODES)

  currentTab = "elements"
  AddSection(L("section_elements"))
  AddCheck(L("player_portrait"), "showPlayerPortrait")
  AddCheck(L("player_level"), "showPlayerLevel")
  AddCheck(L("pet_arcs"), "showPet")
  AddCheck(L("pet_portrait"), "showPetPortrait")
  AddCheck(L("pet_level"), "showPetLevel")
  AddCheck(L("target_arcs"), "showTarget")
  AddCheck(L("target_portrait"), "showTargetPortrait")
  AddCheck(L("target_level"), "showTargetLevel")
  AddCheck(L("target_of_target"), "showTargetTarget")
  AddCheck(L("target_of_target_portrait"), "showTargetTargetPortrait")
  AddCheck(L("target_of_target_level"), "showTargetTargetLevel")

  currentTab = "advanced"
  AddSection(L("section_default_ui"))
  AddCheck(L("hide_player_frame"), "hidePlayerFrame", true)
  AddCheck(L("hide_target_frame"), "hideTargetFrame", true)

  AddSection(L("section_calibration"))
  AddNestedNumber(L("left_start"), "left", "start", 0, 1)
  AddNestedNumber(L("left_end"), "left", "finish", 0, 1)
  AddNestedCheck(L("left_reverse"), "left", "reverse")
  AddNestedNumber(L("right_start"), "right", "start", 0, 1)
  AddNestedNumber(L("right_end"), "right", "finish", 0, 1)
  AddNestedCheck(L("right_reverse"), "right", "reverse")
  AddButton(L("reset_calibration"), function()
    local db = ArcDB()
    if db then
      db.calibration.left = { start = 0.0783, finish = 0.6565, reverse = false }
      db.calibration.right = { start = 0.9217, finish = 0.6565, reverse = true }
      db.fillFeather = 0
      Apply()
      RefreshAll()
    end
  end, "reset_calibration")

  SetActiveTab(activeTab)
  RefreshAll()
  panel:Hide()
  return panel
end

function module.Refresh()
  RefreshAll()
end

function module.RefreshPositionInputs()
  for _, row in ipairs(positionRows) do
    if row.Refresh then row.Refresh() end
  end
end

function module.Toggle()
  if not panel then module.CreatePanel() end
  if panel:IsShown() then panel:Hide() else RefreshAll(); panel:Show() end
end

function module.OnInitialize()
  -- CleanHudDB ist zu diesem Zeitpunkt bereits vom Core initialisiert.
end

function module.OnLogin()
  module.CreatePanel()
end

CleanHud.Options = module
CleanHud.RegisterModule(module)
return module
