-- StartupReport: Hinweisfenster fuer Fehler beim Start.
-- Kein registriertes Modul und ohne Abhaengigkeit von anderen Modulen, damit es auch
-- erscheint, wenn diese ausfallen.

local L = CleanHud.L
local WINDOW_WIDTH, WINDOW_HEIGHT = 540, 400
local reportFrame, messageText, reportBox
local reportText = ""

local function CreateReportFrame()
  local window = CreateFrame("Frame", "CleanHud_StartupReport", UIParent)
  window:Hide()
  window:SetSize(WINDOW_WIDTH, WINDOW_HEIGHT)
  window:SetPoint("CENTER")
  window:SetFrameStrata("FULLSCREEN_DIALOG")
  window:SetClampedToScreen(true)
  window:EnableMouse(true)
  window:SetMovable(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  -- Blizzard schliesst die hier eingetragenen Fenster mit Escape.
  table.insert(UISpecialFrames, "CleanHud_StartupReport")

  local border = window:CreateTexture(nil, "BACKGROUND")
  border:SetAllPoints(window)
  border:SetColorTexture(0.75, 0.25, 0.2, 1)
  local background = window:CreateTexture(nil, "BORDER")
  background:SetPoint("TOPLEFT", window, "TOPLEFT", 1, -1)
  background:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -1, 1)
  background:SetColorTexture(0.035, 0.03, 0.025, 1)

  local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", window, "TOPLEFT", 16, -14)
  title:SetText(L("startup_title"))

  messageText = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  messageText:SetPoint("TOPLEFT", window, "TOPLEFT", 16, -42)
  messageText:SetWidth(WINDOW_WIDTH - 32)
  messageText:SetJustifyH("LEFT")
  messageText:SetWordWrap(true)

  local closeButton = CreateFrame("Button", nil, window, "UIPanelCloseButton")
  closeButton:SetPoint("TOPRIGHT", window, "TOPRIGHT", -2, -2)

  -- Unter dem Hinweistext verankern: dessen Hoehe haengt von der Zahl der Bereiche ab.
  local scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", messageText, "BOTTOMLEFT", 0, -12)
  scroll:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -36, 48)

  reportBox = CreateFrame("EditBox", nil, scroll)
  reportBox:SetMultiLine(true)
  -- Nie von selbst fokussieren, sonst faengt das Fenster nach dem Login die Tastatur ab.
  reportBox:SetAutoFocus(false)
  reportBox:SetFontObject(ChatFontNormal)
  reportBox:SetWidth(WINDOW_WIDTH - 56)
  reportBox:SetScript("OnEscapePressed", reportBox.ClearFocus)
  -- Nur zum Kopieren gedacht: Eingaben sofort verwerfen.
  reportBox:SetScript("OnTextChanged", function(self, userInput)
    if userInput then
      self:SetText(reportText)
      self:HighlightText()
    end
  end)
  scroll:SetScrollChild(reportBox)

  local selectButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  selectButton:SetSize(130, 24)
  selectButton:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", 14, 12)
  selectButton:SetText(L("startup_select"))
  selectButton:SetScript("OnClick", function()
    reportBox:SetFocus()
    reportBox:HighlightText()
  end)
  local selectHint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  selectHint:SetPoint("LEFT", selectButton, "RIGHT", 8, 0)
  selectHint:SetText(L("startup_select_hint"))

  local reloadButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
  reloadButton:SetSize(110, 24)
  reloadButton:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -14, 12)
  reloadButton:SetText(L("startup_reload"))
  reloadButton:SetScript("OnClick", function() C_UI.Reload() end)

  reportFrame = window
end

---Zeigt alle Startfehler gesammelt in einem Fenster mit kopierbarem Bericht.
function CleanHud.ShowStartupReport()
  if not reportFrame then CreateReportFrame() end
  local lines = { string.format(L("startup_affected"), CleanHud.GetFailedAreas()) }
  if not CleanHud.IsStarted(CleanHud.ArcHud) then
    lines[#lines + 1] = L("startup_blizzard_visible")
  end
  lines[#lines + 1] = L("startup_hint")
  messageText:SetText(table.concat(lines, "\n"))
  -- Senkrechte Striche verdoppeln, sonst deutet WoW sie als Farb- oder Linkcode.
  reportText = CleanHud.GetStartupReport():gsub("|", "||")
  reportBox:SetText(reportText)
  reportFrame:Show()
end
