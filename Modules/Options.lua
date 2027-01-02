-- CleanHud: vollstaendiges Optionsfenster.
-- Die Optionen schreiben direkt in CleanHudDB bzw. CleanHudDB.arcs und
-- rufen danach die passenden Apply-Funktionen der Module auf.

local module = {}
local L = CleanHud.L
local PANEL_WIDTH, PANEL_HEIGHT = 680, 640
local SIDEBAR_WIDTH = 148
local CONTENT_WIDTH = PANEL_WIDTH - SIDEBAR_WIDTH - 36
local SCROLL_WIDTH = CONTENT_WIDTH - 40
local ROW_HEIGHT, SECTION_HEIGHT = 27, 30
local rows = {}
local positionRows = {}
local tabRows = {}
local tabs = {}
local positionTabs = {}
local panel, scrollChild, scrollFrame
local contentPanel
local debugCopyFrame
local debugCopyEditBox
local activeTab = "general"
local activePositionTab = "player"
local currentTab = "general"
local currentSubTab
local decimalComma = GetLocale and GetLocale() == "deDE"

local TEXT_MODES = { "none", "percent", "value", "both" }
local ALIGN_MODES = { "auto", "left", "right" }
local FILL_MODES ={ "vertical", "sphere", "radial" }
local POSITION_KEYS = {
  playerOffsetX = true, playerOffsetY = true,
  playerValuesOffsetX = true, playerValuesOffsetY = true,
  playerHealthValuesOffsetX = true, playerHealthValuesOffsetY = true,
  playerPowerValuesOffsetX = true, playerPowerValuesOffsetY = true,
  playerPortraitOffsetX = true, playerPortraitOffsetY = true,
  petOffsetX = true, petOffsetY = true,
  petValuesOffsetX = true, petValuesOffsetY = true,
  petHealthValuesOffsetX = true, petHealthValuesOffsetY = true,
  petPowerValuesOffsetX = true, petPowerValuesOffsetY = true,
  petPortraitOffsetX = true, petPortraitOffsetY = true,
  targetOffsetX = true, targetOffsetY = true,
  targetValuesOffsetX = true, targetValuesOffsetY = true,
  targetHealthValuesOffsetX = true, targetHealthValuesOffsetY = true,
  targetPowerValuesOffsetX = true, targetPowerValuesOffsetY = true,
  targetPortraitOffsetX = true, targetPortraitOffsetY = true,
  targetThreatOffsetX = true, targetThreatOffsetY = true,
  totOffsetX = true, totOffsetY = true,
  totValuesOffsetX = true, totValuesOffsetY = true,
  totHealthValuesOffsetX = true, totHealthValuesOffsetY = true,
  totPowerValuesOffsetX = true, totPowerValuesOffsetY = true,
  totPortraitOffsetX = true, totPortraitOffsetY = true,
  focusOffsetX = true, focusOffsetY = true,
  focusValuesOffsetX = true, focusValuesOffsetY = true,
  focusHealthValuesOffsetX = true, focusHealthValuesOffsetY = true,
  focusPowerValuesOffsetX = true, focusPowerValuesOffsetY = true,
  focusPortraitOffsetX = true, focusPortraitOffsetY = true,
}

local function ChoiceLabel(value)
  local key = "choice_" .. tostring(value)
  local label = L(key)
  return label == key and tostring(value) or label
end

local function ArcDB()
  return CleanHudDB and CleanHudDB.arcs
end

local function SetMediaTexture(texture, path)
  local ok, result = pcall(texture.SetTexture, texture, path)
  CleanHud.DebugAsset("PNG", path, ok and result ~= false)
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
  if CleanHud and CleanHud.MinimapBorder and CleanHud.MinimapBorder.Apply then
    CleanHud.MinimapBorder.Apply()
  end
  if CleanHud and CleanHud.MinimapHeader and CleanHud.MinimapHeader.Apply then
    CleanHud.MinimapHeader.Apply()
  end
  if CleanHud and CleanHud.BarBorders and CleanHud.BarBorders.Apply then
    CleanHud.BarBorders.Apply()
  end
  if CleanHud and CleanHud.ActionBarBorders and CleanHud.ActionBarBorders.Apply then
    CleanHud.ActionBarBorders.Apply()
  end
  if CleanHud and CleanHud.ChatWindow and CleanHud.ChatWindow.Apply then
    CleanHud.ChatWindow.Apply()
  end
end

-- Nur die schmalen Rahmen neu einfaerben; das HUD-Layout bleibt unberuehrt.
local function ApplyBorders()
  CleanHud.MinimapBorder.Apply()
  CleanHud.BarBorders.Apply()
  CleanHud.ActionBarBorders.Apply()
  CleanHud.ChatWindow.ApplyBorders()
end

local function NewLabel(parent, value, font)
  local fs = parent:CreateFontString(nil, "OVERLAY", font or "GameFontNormalSmall")
  fs:SetText(value)
  return fs
end

local function AddPanelSurface(frame, backgroundColor, borderColor)
  local background = frame:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints(frame)
  background:SetTexture("Interface\\Buttons\\WHITE8X8")
  background:SetVertexColor(backgroundColor[1], backgroundColor[2], backgroundColor[3], backgroundColor[4])

  local borders = {}
  for index = 1, 4 do
    borders[index] = frame:CreateTexture(nil, "BORDER")
    borders[index]:SetTexture("Interface\\Buttons\\WHITE8X8")
    borders[index]:SetVertexColor(borderColor[1], borderColor[2], borderColor[3], borderColor[4])
  end
  borders[1]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  borders[1]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  borders[1]:SetHeight(1)
  borders[2]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
  borders[2]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
  borders[2]:SetHeight(1)
  borders[3]:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
  borders[3]:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
  borders[3]:SetWidth(1)
  borders[4]:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
  borders[4]:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
  borders[4]:SetWidth(1)
end

local function OpenDebugCopyWindow(debugLog)
  if not debugCopyFrame then
    debugCopyFrame = CreateFrame("Frame", nil, UIParent)
    debugCopyFrame:SetSize(570, 390)
    debugCopyFrame:SetPoint("CENTER")
    debugCopyFrame:SetFrameStrata("DIALOG")
    debugCopyFrame:SetClampedToScreen(true)
    debugCopyFrame:EnableMouse(true)
    debugCopyFrame:SetMovable(true)
    debugCopyFrame:RegisterForDrag("LeftButton")
    debugCopyFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    debugCopyFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    AddPanelSurface(debugCopyFrame, { 0.035, 0.045, 0.06, 0.98 }, { 0.32, 0.35, 0.42, 0.9 })

    local title = debugCopyFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", debugCopyFrame, "TOPLEFT", 14, -12)
    title:SetText(L("debug_copy"))

    local instructions = debugCopyFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    instructions:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -7)
    instructions:SetText(L("debug_copy_instructions"))

    local closeButton = CreateFrame("Button", nil, debugCopyFrame, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", debugCopyFrame, "TOPRIGHT", -1, -1)

    local debugScroll = CreateFrame("ScrollFrame", nil, debugCopyFrame, "UIPanelScrollFrameTemplate")
    debugScroll:SetPoint("TOPLEFT", debugCopyFrame, "TOPLEFT", 12, -54)
    debugScroll:SetPoint("BOTTOMRIGHT", debugCopyFrame, "BOTTOMRIGHT", -30, 12)

    debugCopyEditBox = CreateFrame("EditBox", nil, debugScroll)
    debugCopyEditBox:SetMultiLine(true)
    debugCopyEditBox:SetAutoFocus(false)
    debugCopyEditBox:SetFontObject(ChatFontNormal)
    debugCopyEditBox:SetTextInsets(4, 4, 4, 4)
    debugCopyEditBox:SetWidth(515)
    debugCopyEditBox:SetHeight(12000)
    debugCopyEditBox:SetScript("OnEscapePressed", function() debugCopyFrame:Hide() end)
    debugScroll:SetScrollChild(debugCopyEditBox)
    debugCopyFrame:Hide()
  end

  debugCopyEditBox:SetText(debugLog)
  debugCopyFrame:Show()
  debugCopyEditBox:SetFocus()
  debugCopyEditBox:HighlightText()
end

local function SetButtonTextColor(button, red, green, blue)
  local text = button and button.GetFontString and button:GetFontString()
  if text then text:SetTextColor(red, green, blue) end
end

local function AddTooltip(frame, key)
  if not frame or not key then return end
  local text = L("tooltip_" .. key)
  if text == "tooltip_" .. key then return end
  frame:HookScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(text, NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function NewRow(height)
  local row = CreateFrame("Frame", nil, scrollChild)
  row:SetSize(SCROLL_WIDTH, height or ROW_HEIGHT)
  row:EnableMouse(true)
  row.tab = currentTab
  row.subtab = currentSubTab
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

local function AddCheck(label, key, isCore, onChange)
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
      if onChange then onChange() end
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
    -- Unveraenderte Felder nicht speichern: das wuerde das HUD unnoetig neu aufbauen
    -- und beim Ziehen entstandene Nachkommastellen durch den gerundeten Text ersetzen.
    if eb:GetText() == FormatNumber(tonumber(db[key]) or 0, format) then return end
    local value = ParseNumber(eb:GetText())
    if value then
      if minValue then value = math.max(minValue, value) end
      if maxValue then value = math.min(maxValue, value) end
      db[key] = value
      Apply()
    end
    Refresh()
  end
  -- Enter gibt nur den Fokus ab; gespeichert wird einmalig in OnEditFocusLost.
  eb:SetScript("OnEnterPressed", eb.ClearFocus)
  eb:SetScript("OnEditFocusLost", Commit)
  eb:SetScript("OnEscapePressed", function(self) Refresh(); self:ClearFocus() end)
  row.Refresh = Refresh
  row.editBox = eb
  AddTooltip(row, key)
  AddTooltip(eb, key)
  return row
end

-- Zahlenfeld mit Schieberegler. onSlide(value) uebernimmt den Wert waehrend des
-- Ziehens; das vollstaendige Layout folgt erst beim Loslassen, weil es alle SVGs neu laedt.
local function AddSlider(label, key, minValue, maxValue, step, format, onSlide)
  local row = AddNumber(label, key, minValue, maxValue, format)
  local eb = row.editBox
  local refreshNumber = row.Refresh
  local slider = CreateFrame("Slider", nil, row)
  slider:SetSize(170, 18)
  slider:SetPoint("RIGHT", eb, "LEFT", -16, 0)
  slider:SetOrientation("HORIZONTAL")
  slider:EnableMouse(true)
  slider:SetMinMaxValues(minValue, maxValue)
  slider:SetValueStep(step)
  slider:SetObeyStepOnDrag(true)
  local track = slider:CreateTexture(nil, "BACKGROUND")
  track:SetTexture("Interface\\Buttons\\WHITE8X8")
  track:SetVertexColor(0.45, 0.4, 0.3, 0.9)
  track:SetHeight(3)
  track:SetPoint("LEFT", slider, "LEFT")
  track:SetPoint("RIGHT", slider, "RIGHT")
  local thumb = slider:CreateTexture(nil, "ARTWORK")
  thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
  thumb:SetVertexColor(0.98, 0.74, 0.16, 1)
  thumb:SetSize(8, 16)
  slider:SetThumbTexture(thumb)

  -- Beim Setzen aus der DB darf der Regler den Wert nicht zurueckschreiben.
  local refreshing = false
  local function RefreshSlider()
    local db = ArcDB()
    if not db then return end
    refreshing = true
    slider:SetValue(tonumber(db[key]) or minValue)
    refreshing = false
  end
  slider:SetScript("OnValueChanged", function(_, value)
    if refreshing or not ArcDB() then return end
    -- Auf die Schrittweite runden, um Fliesskommareste zu vermeiden.
    value = tonumber(string.format("%.2f", math.floor(value / step + 0.5) * step))
    onSlide(math.max(minValue, math.min(maxValue, value)))
    refreshNumber()
  end)
  slider:SetScript("OnMouseDown", function() eb:ClearFocus() end)
  slider:SetScript("OnMouseUp", Apply)
  -- Feuert auch nach Enter und nach dem Speichern des Zahlenfelds.
  eb:HookScript("OnEditFocusLost", RefreshSlider)
  row.Refresh = function()
    refreshNumber()
    RefreshSlider()
  end
  row.Refresh()
  AddTooltip(slider, key)
  return row
end

-- setValue ersetzt optional das direkte Schreiben in die DB.
-- tooltipKey: gemeinsamer Tooltip mehrerer Felder, sonst gilt key.
local function AddDropdown(label, key, choices, setValue, tooltipKey)
  tooltipKey = tooltipKey or key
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
        if setValue then
          setValue(selectedValue)
        else
          db[key] = selectedValue
        end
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
    -- Alte Versionen speicherten "linear" fuer vertikale Fuellung.
    local value = db[key] == "linear" and "vertical" or db[key]
    UIDropDownMenu_SetSelectedValue(dropdown, value)
    UIDropDownMenu_SetText(dropdown, ChoiceLabel(value))
  end
  row.Refresh = Refresh
  AddTooltip(row, tooltipKey)
  AddTooltip(dropdown, tooltipKey)
  AddTooltip(dropdown.Button, tooltipKey)
  return row
end

-- Textausrichtung von Leben und Ressource einer Einheit.
local function AddAlignment(prefix)
  AddDropdown(L("align_health"), prefix .. "HealthAlign", ALIGN_MODES, nil, "healthAlign")
  AddDropdown(L("align_power"), prefix .. "PowerAlign", ALIGN_MODES, nil, "powerAlign")
end

-- isCore: Farbe liegt in CleanHudDB statt in den HUD-Optionen.
-- applyFn: ersetzt das vollstaendige Apply() nach einer Farbaenderung.
local function AddColor(label, key, enableKey, isCore, applyFn)
  local GetDB = isCore and CoreDB or ArcDB
  local ApplyColor = applyFn or Apply
  local row = LabelRow(label)
  local swatch = CreateFrame("Button", nil, row)
  swatch:SetSize(42, 18)
  swatch:SetPoint("RIGHT", row, "RIGHT", -6, 0)
  local tex = swatch:CreateTexture(nil, "BACKGROUND")
  tex:SetAllPoints()
  tex:SetColorTexture(1, 1, 1, 1)
  swatch.texture = tex

  local function Refresh()
    local db = GetDB()
    local color = db and db[key]
    local enabled = db and (not enableKey or db[enableKey] == true)
    swatch:SetEnabled(enabled == true)
    if color then
      tex:SetColorTexture(color.r or 1, color.g or 1, color.b or 1, enabled and 1 or 0.35)
    end
  end
  swatch:SetScript("OnClick", function()
    local db = GetDB()
    if not db or not db[key] or (enableKey and db[enableKey] ~= true) then return end
    local old = db[key]
    local info = {
      r = old.r or 1, g = old.g or 1, b = old.b or 1,
      hasOpacity = false,
      swatchFunc = function()
        local r, g, b = ColorPickerFrame:GetColorRGB()
        db[key] = { r = r, g = g, b = b }
        Refresh()
        ApplyColor()
      end,
      cancelFunc = function(previous)
        if previous then db[key] = { r = previous.r, g = previous.g, b = previous.b } end
        Refresh()
        ApplyColor()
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
    -- Unveraenderte Felder nicht speichern, siehe AddNumber.
    if not db or eb:GetText() == FormatNumber(db.calibration[side][field]) then return end
    local value = ParseNumber(eb:GetText())
    if value then
      value = math.max(minValue, math.min(maxValue, value))
      db.calibration[side][field] = value
      Apply()
    end
    Refresh()
  end
  -- Enter gibt nur den Fokus ab; gespeichert wird einmalig in OnEditFocusLost.
  eb:SetScript("OnEnterPressed", eb.ClearFocus)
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
  row.button = btn
  AddTooltip(row, tooltipKey)
  AddTooltip(btn, tooltipKey)
  return row
end

local function RefreshAll()
  for _, row in ipairs(rows) do
    if row.Refresh then row.Refresh() end
  end
end

local function LayoutRows(tab, subtab)
  local y = -8
  for _, row in ipairs(tabRows[tab] or {}) do
    if not row.subtab or row.subtab == subtab then
      row:Show()
      row:ClearAllPoints()
      row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, y)
      y = y - row:GetHeight()
    else
      row:Hide()
    end
  end
  for _, row in ipairs(rows) do
    if row.tab ~= tab then row:Hide() end
  end
  scrollChild:SetHeight(math.max(1, -y + 8))
end

-- Vorschau nur bei sichtbarem Fenster mit aktivem Positions-Tab.
local function UpdatePreviewMode(panelShown)
  if CleanHud.ArcHud and CleanHud.ArcHud.SetPreviewMode then
    CleanHud.ArcHud:SetPreviewMode(panelShown and activeTab == "positions")
  end
end

local function SetActivePositionTab(subtab)
  activePositionTab = subtab
  for _, entry in ipairs(positionTabs) do
    local selected = entry.id == subtab
    entry.button:Enable()
    entry.marker:SetShown(selected)
    if selected then
      SetButtonTextColor(entry.button, 1, 0.82, 0.2)
    else
      SetButtonTextColor(entry.button, 0.82, 0.82, 0.82)
    end
  end
  LayoutRows("positions", subtab)
  if scrollFrame then scrollFrame:SetVerticalScroll(0) end
end

local function SetActiveTab(tab)
  activeTab = tab
  for _, entry in ipairs(tabs) do
    local selected = entry.id == tab
    entry.button:Enable()
    entry.marker:SetShown(selected)
    if selected then
      SetButtonTextColor(entry.button, 1, 0.82, 0.2)
    else
      SetButtonTextColor(entry.button, 0.82, 0.82, 0.82)
    end
  end
  if tab == "positions" then
    for _, entry in ipairs(positionTabs) do entry.button:Show() end
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", contentPanel, "TOPLEFT", 12, -48)
    scrollFrame:SetPoint("BOTTOMRIGHT", contentPanel, "BOTTOMRIGHT", -28, 12)
    SetActivePositionTab(activePositionTab)
  else
    for _, entry in ipairs(positionTabs) do entry.button:Hide() end
    scrollFrame:ClearAllPoints()
    scrollFrame:SetPoint("TOPLEFT", contentPanel, "TOPLEFT", 12, -12)
    scrollFrame:SetPoint("BOTTOMRIGHT", contentPanel, "BOTTOMRIGHT", -28, 12)
    LayoutRows(tab)
  end
  if scrollFrame then scrollFrame:SetVerticalScroll(0) end
  UpdatePreviewMode(panel:IsShown())
end

function module.CreatePanel()
  if panel then return panel end

  panel = CreateFrame("Frame", "CleanHud_OptionsPanel", UIParent)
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
    UpdatePreviewMode(true)
  end)
  panel:SetScript("OnHide", function()
    UpdatePreviewMode(false)
    if CleanHud.ArcHud and CleanHud.ArcHud.SetEditMode then
      CleanHud.ArcHud:SetEditMode(false)
    end
  end)
  panel:SetClampedToScreen(true)
  -- Blizzard schliesst die hier eingetragenen Fenster mit Escape.
  if UISpecialFrames then
    table.insert(UISpecialFrames, "CleanHud_OptionsPanel")
  end
  AddPanelSurface(panel, { 0.035, 0.03, 0.025, 0.96 }, { 0.45, 0.4, 0.3, 0.95 })

  local sidebar = CreateFrame("Frame", nil, panel)
  sidebar:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -48)
  sidebar:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 12, 34)
  sidebar:SetWidth(SIDEBAR_WIDTH)
  AddPanelSurface(sidebar, { 0.025, 0.025, 0.035, 0.9 }, { 0.35, 0.33, 0.28, 0.9 })

  contentPanel = CreateFrame("Frame", nil, panel)
  contentPanel:SetPoint("TOPLEFT", panel, "TOPLEFT", SIDEBAR_WIDTH + 22, -48)
  contentPanel:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -14, 34)
  AddPanelSurface(contentPanel, { 0.035, 0.035, 0.045, 0.86 }, { 0.45, 0.4, 0.3, 0.9 })

  positionTabs = {}
  local positionTabDefinitions = {
    { id = "player", label = L("drag_player") },
    { id = "pet", label = L("drag_pet") },
    { id = "target", label = L("drag_target") },
    { id = "tot", label = L("drag_target_of_target") },
    { id = "focus", label = L("drag_focus") },
  }
  -- Fuenf Tabs muessen nebeneinander in den Inhaltsbereich passen.
  local subTabWidth = 93
  for index, definition in ipairs(positionTabDefinitions) do
    local subTabId = definition.id
    local button = CreateFrame("Button", nil, contentPanel, "UIPanelButtonTemplate")
    button:SetSize(subTabWidth, 25)
    button:SetPoint("TOPLEFT", contentPanel, "TOPLEFT", 10 + (index - 1) * (subTabWidth + 3), -10)
    button:SetText(definition.label)
    button:SetNormalFontObject("GameFontNormalSmall")
    button:SetHighlightFontObject("GameFontHighlightSmall")
    local marker = button:CreateTexture(nil, "ARTWORK")
    marker:SetTexture("Interface\\Buttons\\WHITE8X8")
    marker:SetSize(3, 15)
    marker:SetPoint("LEFT", button, "LEFT", 5, 0)
    marker:SetVertexColor(0.98, 0.74, 0.16, 1)
    marker:Hide()
    button:SetScript("OnClick", function() SetActivePositionTab(subTabId) end)
    positionTabs[#positionTabs + 1] = { id = subTabId, button = button, marker = marker }
    button:Hide()
  end

  local title = NewLabel(panel, L("title"), "GameFontNormalLarge")
  local titleLogo = panel:CreateTexture(nil, "ARTWORK")
  SetMediaTexture(titleLogo, "Interface\\AddOns\\CleanHud\\media\\logo_cleanhud.png")
  titleLogo:SetSize(26, 26)
  titleLogo:SetPoint("LEFT", panel, "TOPLEFT", SIDEBAR_WIDTH + 24, -23)
  title:ClearAllPoints()
  title:SetPoint("LEFT", titleLogo, "RIGHT", 7, 0)

  local footerCredit = NewLabel(panel, L("footer_credit"), "GameFontNormalSmall")
  footerCredit:SetPoint("BOTTOM", panel, "BOTTOM", -7, 11)
  footerCredit:SetTextColor(0.72, 0.69, 0.62)
  local footerLogo = panel:CreateTexture(nil, "ARTWORK")
  SetMediaTexture(footerLogo, "Interface\\AddOns\\CleanHud\\media\\logo_dunkelwerk.png")
  footerLogo:SetSize(40, 40)
  footerLogo:SetPoint("LEFT", footerCredit, "RIGHT", 5, 0)

  local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -4, -4)

  local tabDefinitions = {
    { id = "general", label = L("tab_general") },
    { id = "elements", label = L("tab_elements") },
    { id = "values", label = L("tab_values") },
    { id = "positions", label = L("tab_positions") },
    { id = "colors", label = L("tab_colors") },
    { id = "opacity", label = L("tab_opacity") },
    { id = "advanced", label = L("tab_advanced") },
  }
  tabs = {}
  for index, definition in ipairs(tabDefinitions) do
    local tabId = definition.id
    local button = CreateFrame("Button", nil, sidebar, "UIPanelButtonTemplate")
    button:SetSize(SIDEBAR_WIDTH - 18, 27)
    button:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 9, -12 - (index - 1) * 33)
    button:SetText(definition.label)
    button:SetNormalFontObject("GameFontNormalSmall")
    local marker = button:CreateTexture(nil, "ARTWORK")
    marker:SetTexture("Interface\\Buttons\\WHITE8X8")
    marker:SetSize(3, 17)
    marker:SetPoint("LEFT", button, "LEFT", 5, 0)
    marker:SetVertexColor(0.98, 0.74, 0.16, 1)
    marker:Hide()
    button:SetScript("OnClick", function() SetActiveTab(tabId) end)
    tabs[#tabs + 1] = { id = tabId, button = button, marker = marker }
  end

  scrollFrame = CreateFrame("ScrollFrame", "CleanHudOptionsScroll", panel, "UIPanelScrollFrameTemplate")
  scrollFrame:SetPoint("TOPLEFT", contentPanel, "TOPLEFT", 12, -12)
  scrollFrame:SetPoint("BOTTOMRIGHT", contentPanel, "BOTTOMRIGHT", -28, 12)
  scrollChild = CreateFrame("Frame", nil, scrollFrame)
  scrollChild:SetSize(SCROLL_WIDTH, 1)
  scrollFrame:SetScrollChild(scrollChild)

  -- Allgemein
  AddSection(L("section_general"))
  AddCheck(L("arcs_enabled"), "enabled")
  AddDropdown(L("bar_shape"), "fillMode", FILL_MODES, function(mode)
    CleanHud.ArcHud:SetFillMode(mode)
    -- Groesse und Positionen wechseln mit der Form; Eingabefelder nachziehen.
    RefreshAll()
  end)
  AddSlider(L("scale"), "scale", 1, 5, 0.05, "%.2f", function(value)
    CleanHud.ArcHud:SetScale(value)
  end)
  -- Die Groesse braucht das volle Layout; beim Ziehen aendert sich daher nur die Zahl.
  AddSlider(L("size"), "size", 100, 500, 5, "%.0f", function(value)
    ArcDB().size = value
  end)
  AddSection(L("section_default_ui"))
  AddCheck(L("fade_chat"), "fadeChat", true)
  AddCheck(L("fade_quest_tracker"), "fadeQuestTracker", true)
  AddCheck(L("hide_player_frame"), "hidePlayerFrame", true)
  AddCheck(L("hide_target_frame"), "hideTargetFrame", true)
  AddCheck(L("hide_focus_frame"), "hideFocusFrame", true)
  AddCheck(L("hide_debuff_frame"), "hideDebuffFrame", true)
  AddCheck(L("thin_minimap_border"), "thinMinimapBorder", true)
  AddCheck(L("hide_minimap_header_borders"), "hideMinimapHeaderBorders", true)
  AddCheck(L("thin_bar_borders"), "thinBarBorders", true)
  AddCheck(L("thin_action_bar_borders"), "thinActionBarBorders", true)
  AddCheck(L("thin_status_bar_borders"), "thinStatusBarBorders", true)
  AddCheck(L("thin_chat_border"), "thinChatBorder", true)
  AddCheck(L("resizable_chat"), "resizableChat", true)

  currentTab = "positions"
  currentSubTab = "player"
  AddSection(L("drag_player"))
  LabelRow(L("drag_hint"))
  AddNumber(L("player_x"), "playerOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_y"), "playerOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("player_values_x"), "playerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_values_y"), "playerValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("player_health_values_x"), "playerHealthValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_health_values_y"), "playerHealthValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("player_power_values_x"), "playerPowerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_power_values_y"), "playerPowerValuesOffsetY", -1000, 1000, "%.0f")
  AddAlignment("player")
  AddNumber(L("player_portrait_x"), "playerPortraitOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("player_portrait_y"), "playerPortraitOffsetY", -1000, 1000, "%.0f")

  currentSubTab = "pet"
  AddSection(L("drag_pet"))
  LabelRow(L("drag_hint"))
  AddNumber(L("pet_x"), "petOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_y"), "petOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("pet_values_x"), "petValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_values_y"), "petValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("pet_health_values_x"), "petHealthValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_health_values_y"), "petHealthValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("pet_power_values_x"), "petPowerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_power_values_y"), "petPowerValuesOffsetY", -1000, 1000, "%.0f")
  AddAlignment("pet")
  AddNumber(L("pet_portrait_x"), "petPortraitOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("pet_portrait_y"), "petPortraitOffsetY", -1000, 1000, "%.0f")

  currentSubTab = "target"
  AddSection(L("drag_target"))
  LabelRow(L("drag_hint"))
  AddNumber(L("target_x"), "targetOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_y"), "targetOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_values_x"), "targetValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_values_y"), "targetValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_health_values_x"), "targetHealthValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_health_values_y"), "targetHealthValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_power_values_x"), "targetPowerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_power_values_y"), "targetPowerValuesOffsetY", -1000, 1000, "%.0f")
  AddAlignment("target")
  AddNumber(L("target_portrait_x"), "targetPortraitOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_portrait_y"), "targetPortraitOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("target_threat_x"), "targetThreatOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_threat_y"), "targetThreatOffsetY", -1000, 1000, "%.0f")

  currentSubTab = "tot"
  AddSection(L("drag_target_of_target"))
  LabelRow(L("drag_hint"))
  AddNumber(L("target_of_target_x"), "totOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("target_of_target_y"), "totOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("tot_values_x"), "totValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("tot_values_y"), "totValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("tot_health_values_x"), "totHealthValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("tot_health_values_y"), "totHealthValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("tot_power_values_x"), "totPowerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("tot_power_values_y"), "totPowerValuesOffsetY", -1000, 1000, "%.0f")
  AddAlignment("tot")
  AddNumber(L("tot_portrait_x"), "totPortraitOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("tot_portrait_y"), "totPortraitOffsetY", -1000, 1000, "%.0f")

  currentSubTab = "focus"
  AddSection(L("drag_focus"))
  LabelRow(L("drag_hint"))
  AddNumber(L("focus_x"), "focusOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("focus_y"), "focusOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("focus_values_x"), "focusValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("focus_values_y"), "focusValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("focus_health_values_x"), "focusHealthValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("focus_health_values_y"), "focusHealthValuesOffsetY", -1000, 1000, "%.0f")
  AddNumber(L("focus_power_values_x"), "focusPowerValuesOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("focus_power_values_y"), "focusPowerValuesOffsetY", -1000, 1000, "%.0f")
  AddAlignment("focus")
  AddNumber(L("focus_portrait_x"), "focusPortraitOffsetX", -1000, 1000, "%.0f")
  AddNumber(L("focus_portrait_y"), "focusPortraitOffsetY", -1000, 1000, "%.0f")
  currentSubTab = nil
  AddButton(L("reset_positions"), function()
    if not ArcDB() then return end
    CleanHud.ArcHud:ResetLayout()
    Apply()
    RefreshAll()
  end, "reset_positions")

  currentTab = "opacity"
  AddSection(L("section_opacity"))
  AddNumber(L("in_combat"), "alphaCombat", 0.05, 1.0, "%.2f")
  AddNumber(L("with_target"), "alphaTarget", 0.05, 1.0, "%.2f")
  AddNumber(L("at_rest"), "alphaRest", 0.05, 1.0, "%.2f")
  AddCheck(L("idle_fade"), "fadeAtRest")
  AddNumber(L("idle_alpha"), "idleAlpha", 0.05, 1.0, "%.2f")

  currentTab = "colors"
  AddSection(L("section_colors"))
  local healthColorRow
  AddCheck(L("custom_health_color"), "useHealthColor", false, function() healthColorRow.Refresh() end)
  local healthColorHint = NewRow(38)
  local healthColorHintText = NewLabel(healthColorHint, L("health_color_hint"), "GameFontHighlightSmall")
  healthColorHintText:SetPoint("LEFT", healthColorHint, "LEFT", 5, 0)
  healthColorHintText:SetPoint("RIGHT", healthColorHint, "RIGHT", -5, 0)
  healthColorHintText:SetJustifyH("LEFT")
  healthColorHintText:SetJustifyV("MIDDLE")
  healthColorHintText:SetWordWrap(true)
  healthColorHintText:SetTextColor(0.78, 0.78, 0.78)
  -- Nur umfaerben: der Farbwaehler meldet jede Mausbewegung.
  healthColorRow = AddColor(L("choose_health_color"), "healthColor", "useHealthColor", false,
    CleanHud.ArcHud.ApplyColors)
  local powerColorRow
  AddCheck(L("custom_power_color"), "usePowerColor", false, function() powerColorRow.Refresh() end)
  powerColorRow = AddColor(L("choose_power_color"), "powerColor", "usePowerColor", false,
    CleanHud.ArcHud.ApplyColors)
  -- Rahmen der Lebens- und Ressourcenanzeigen; nur einfaerben statt neu aufbauen.
  local frameColorRow
  AddCheck(L("custom_frame_color"), "useFrameColor", false, function() frameColorRow.Refresh() end)
  frameColorRow = AddColor(L("choose_frame_color"), "frameColor", "useFrameColor", false,
    CleanHud.ArcHud.ApplyFrameColor)
  -- Gemeinsame Farbe aller schmalen Rahmen (Minimap, Knoepfe, Taschen, Menueband, Leisten, Chat-Eingabefeld).
  local borderColorRow
  AddCheck(L("custom_border_color"), "useBorderColor", true, function() borderColorRow.Refresh() end)
  borderColorRow = AddColor(L("choose_border_color"), "borderColor", "useBorderColor", true, ApplyBorders)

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
  AddDropdown(L("focus_health"), "textFocusHealth", TEXT_MODES)
  AddDropdown(L("focus_power"), "textFocusPower", TEXT_MODES)

  currentTab = "elements"
  AddSection(L("section_elements"))
  AddCheck(L("player_portrait"), "showPlayerPortrait")
  AddCheck(L("player_level"), "showPlayerLevel")
  AddCheck(L("player_debuffs"), "showPlayerDebuffs")
  AddCheck(L("pet_arcs"), "showPet")
  AddCheck(L("pet_portrait"), "showPetPortrait")
  AddCheck(L("pet_level"), "showPetLevel")
  AddCheck(L("target_arcs"), "showTarget")
  AddCheck(L("target_portrait"), "showTargetPortrait")
  AddCheck(L("target_level"), "showTargetLevel")
  AddCheck(L("target_debuffs"), "showTargetDebuffs")
  AddCheck(L("target_of_target"), "showTargetTarget")
  AddCheck(L("target_of_target_portrait"), "showTargetTargetPortrait")
  AddCheck(L("target_of_target_level"), "showTargetTargetLevel")
  AddCheck(L("focus_arcs"), "showFocus")
  AddCheck(L("focus_portrait"), "showFocusPortrait")
  AddCheck(L("focus_level"), "showFocusLevel")
  AddCheck(L("focus_debuffs"), "showFocusDebuffs")

  currentTab = "advanced"
  local copyDebugButton
  AddCheck(L("debug_mode"), "debugMode", true, function()
    CleanHud.Debug("debug_enabled")
    if copyDebugButton then
      copyDebugButton:SetEnabled(CoreDB().debugMode == true)
    end
  end)
  local copyDebugRow = AddButton(L("debug_copy"), function()
    local debugLog = CleanHud.GetDebugLog()
    if debugLog == "" then
      print(L("debug_log_empty"))
      return
    end
    OpenDebugCopyWindow(debugLog)
  end, "debug_copy")
  copyDebugButton = copyDebugRow.button
  copyDebugButton:SetEnabled(CoreDB().debugMode == true)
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
