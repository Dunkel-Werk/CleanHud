-- Visibility: steuert die Blizzard-Standardfenster und Debuffanzeige.
-- - Frames werden defensiv ueber _G gesucht (Namen koennen sich aendern).
-- - Protected Frames werden im Kampf nicht per Hide/Show veraendert.

local module = {}

-- Ueber die Deckkraft ausgeblendete Fenster: Frame-Name -> DB-Option.
-- Das Spielerfenster wird dagegen per Hide/Show geschaltet (siehe module.Apply).
local FRAME_OPTIONS = {
  { frame = "TargetFrame", option = "hideTargetFrame" },
  { frame = "FocusFrame", option = "hideFocusFrame" },
  { frame = "DebuffFrame", option = "hideDebuffFrame" },
}

local applyFrame = nil
-- Bereits mit einem OnShow-Hook versehene Einheitenfenster, Schluessel ist der Frame-Name.
local unitFramesHooked = {}
local debuffFrameHooked = nil
-- Von CleanHud ausgeblendete Fenster. Nur diese werden wieder eingeblendet, damit von
-- anderen Addons ausgeblendete Fenster verborgen bleiben. Schluessel ist der Frame-Name.
local originalAlpha = {}
local playerFrameHidden = false
local idleFadeFrame = nil
local fadeControllers = {}
local fadeControllerByKey = {}
local fadeScanElapsed = 0
local fadeUpdateElapsed = 0
local fadeWasEnabled = {}
local chatActivityFrame
local chatControllerByEditBox = {}
local chatActivationHooksInstalled = false

local FADE_DELAY = 5
local FADE_DURATION = 1.5

-- Standardfenster nur ausblenden, solange das HUD sie ersetzt.
local function ShouldHide(option)
  if not CleanHudDB or CleanHudDB[option] ~= true then
    return false
  end
  -- Ist das HUD nicht gestartet, fehlten sonst beide Anzeigen.
  if not CleanHud.IsStarted(CleanHud.ArcHud) then
    return false
  end
  return not CleanHudDB.arcs or CleanHudDB.arcs.enabled ~= false
end

local function SetFrameAlpha(frame, alpha)
  if frame and frame.SetAlpha then
    pcall(frame.SetAlpha, frame, alpha)
  end
end

-- Blendet ein Fenster ueber die Deckkraft aus und merkt sich den vorherigen Wert.
local function HideByAlpha(frameName, frame)
  if originalAlpha[frameName] == nil then
    originalAlpha[frameName] = frame:GetAlpha()
  end
  frame:SetAlpha(0)
end

-- Stellt die Deckkraft nur wieder her, wenn CleanHud das Fenster ausgeblendet hat.
local function RestoreAlpha(frameName, frame)
  local alpha = originalAlpha[frameName]
  if alpha ~= nil then
    originalAlpha[frameName] = nil
    frame:SetAlpha(alpha)
  end
end

local function AddFadeElement(controller, frame)
  if not frame or not frame.GetAlpha or controller.elementSet[frame] then
    return
  end
  local ok, alpha = pcall(frame.GetAlpha, frame)
  local element = { frame = frame, alpha = ok and alpha or 1 }
  controller.elementSet[frame] = element
  controller.elements[#controller.elements + 1] = element
  if controller.kind == "quest" and hooksecurefunc and frame.SetAlpha then
    pcall(hooksecurefunc, frame, "SetAlpha", function(owner)
      if not CleanHudDB or controller.applyingAlpha or controller.factor >= 1 then return end
      if CleanHudDB.fadeQuestTracker ~= true then return end
      local expectedAlpha = element.alpha * controller.factor
      local alphaOK, currentAlpha = pcall(owner.GetAlpha, owner)
      if alphaOK and math.abs((currentAlpha or 1) - expectedAlpha) > 0.01 then
        controller.applyingAlpha = true
        SetFrameAlpha(owner, expectedAlpha)
        controller.applyingAlpha = false
      end
    end)
  end
end

local function WakeChat(controller)
  if not controller or not CleanHudDB or CleanHudDB.fadeChat ~= true then
    return
  end
  controller.lastActivity = GetTime()
  controller.factor = 1
end

local function HookChatEditBox(controller, editBox)
  if not editBox or controller.editBoxHooked == editBox or not editBox.HookScript then
    return
  end
  controller.editBoxHooked = editBox
  chatControllerByEditBox[editBox] = controller
  pcall(editBox.HookScript, editBox, "OnEditFocusGained", function()
    controller.editing = true
    WakeChat(controller)
  end)
  pcall(editBox.HookScript, editBox, "OnEditFocusLost", function()
    controller.editing = false
    controller.lastActivity = GetTime()
  end)
  pcall(editBox.HookScript, editBox, "OnShow", function()
    WakeChat(controller)
  end)
  pcall(editBox.HookScript, editBox, "OnTextChanged", function(_, userInput)
    if userInput then
      controller.editing = true
      WakeChat(controller)
    end
  end)
end

local function EnsureFadeController(key, frame, extraFrames)
  if not frame then return end
  local controller = fadeControllerByKey[key]
  if not controller or controller.root ~= frame then
    local shown = false
    if frame.IsVisible then
      local shownOK, result = pcall(frame.IsVisible, frame)
      shown = shownOK and result or false
    end
    controller = {
      key = key,
      root = frame,
      kind = key:match("^quest") and "quest" or "chat",
      elements = {},
      elementSet = {},
      factor = 1,
      lastActivity = GetTime(),
      wasVisible = shown,
      editing = false,
    }
    fadeControllerByKey[key] = controller
    fadeControllers[#fadeControllers + 1] = controller
    if controller.kind == "quest" and frame.HookScript then
      pcall(frame.HookScript, frame, "OnShow", function()
        controller.lastActivity = GetTime()
      end)
      pcall(frame.HookScript, frame, "OnHide", function()
        controller.lastActivity = GetTime()
      end)
    end
  end
  AddFadeElement(controller, frame)
  for _, extra in pairs(extraFrames or {}) do
    AddFadeElement(controller, extra)
    if extra and extra.IsObjectType then
      local ok, isEditBox = pcall(extra.IsObjectType, extra, "EditBox")
      if ok and isEditBox then HookChatEditBox(controller, extra) end
    end
  end
  return controller
end

-- Der Bearbeitungsmodus braucht dauerhaft sichtbare Fenster.
local function IsEditModeActive()
  local manager = EditModeManagerFrame
  if not manager or not manager.IsEditModeActive then return false end
  local ok, active = pcall(manager.IsEditModeActive, manager)
  return ok and active == true
end

local function IsFrameHovered(frame)
  if not frame or not frame.IsVisible or not frame.IsMouseOver then return false end
  local ok, hovered = pcall(function()
    return frame:IsVisible() and frame:IsMouseOver()
  end)
  return ok and hovered == true
end

-- Mauskontakt nur abfragen, keine Skripte an die Unterelemente haengen: Ein
-- OnEnter-Skript macht jedes Element mausaktiv, sodass es dem Auswahlfeld des
-- Bearbeitungsmodus die Maus wegnehmen kann.
-- Der Tracker selbst reicht weit unter seinen Inhalt, NineSlice umfasst nur diesen.
local function IsQuestTrackerHovered(tracker)
  if not tracker.NineSlice then return IsFrameHovered(tracker) end
  return IsFrameHovered(tracker.NineSlice) or IsFrameHovered(tracker.Header)
end

-- Blizzard blendet die Tabs je nach Auswahl, Meldung und Mauskontakt selbst.
-- Dessen Wert als Grundwert uebernehmen und sofort mit unserem Faktor verrechnen;
-- zwei unabhaengige Schreiber wuerden die Tabs flackern lassen.
local function HookChatTab(controller, tab)
  if not tab or controller.tab == tab then
    return
  end
  controller.tab = tab
  local element = controller.elementSet[tab]
  hooksecurefunc(tab, "SetAlpha", function(owner, alpha)
    if controller.applyingAlpha then
      return
    end
    element.alpha = alpha
    if controller.factor < 1 then
      controller.applyingAlpha = true
      SetFrameAlpha(owner, alpha * controller.factor)
      controller.applyingAlpha = false
    end
  end)
end

local function ScanFadeWindows()
  local chatCount = tonumber(NUM_CHAT_WINDOWS) or 10
  for index = 1, chatCount do
    local chat = _G["ChatFrame" .. index]
    if chat then
      local tab = _G["ChatFrame" .. index .. "Tab"]
      local controller = EnsureFadeController("chat" .. index, chat, {
        tab,
        _G["ChatFrame" .. index .. "EditBox"],
      })
      HookChatTab(controller, tab)
    end
  end

  for _, name in ipairs({ "ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame" }) do
    local candidate = _G[name]
    if candidate then
      EnsureFadeController("questTracker_" .. name, candidate)
    end
  end
end

local function SetFadeEnabled()
  if not CleanHudDB then return end
  local chatEnabled = CleanHudDB.fadeChat == true
  local questEnabled = CleanHudDB.fadeQuestTracker == true
  if chatEnabled or questEnabled then
    ScanFadeWindows()
  end
  local now = GetTime()
  for _, kind in ipairs({ "chat", "quest" }) do
    local enabled = questEnabled
    if kind == "chat" then enabled = chatEnabled end
    if enabled and fadeWasEnabled[kind] ~= true then
      for _, controller in ipairs(fadeControllers) do
        if controller.kind == kind then
          controller.lastActivity = now
          controller.factor = 1
        end
      end
    elseif not enabled and fadeWasEnabled[kind] == true then
      for _, controller in ipairs(fadeControllers) do
        if controller.kind == kind then
          controller.factor = 1
          for _, element in ipairs(controller.elements) do
            SetFrameAlpha(element.frame, element.alpha)
          end
        end
      end
    end
    fadeWasEnabled[kind] = enabled
  end
end

local function UpdateFadeWindows(elapsed)
  if not CleanHudDB then return end
  local chatEnabled = CleanHudDB.fadeChat == true
  local questEnabled = CleanHudDB.fadeQuestTracker == true
  if not chatEnabled and not questEnabled then return end
  fadeScanElapsed = fadeScanElapsed + elapsed
  if fadeScanElapsed >= 1 then
    fadeScanElapsed = 0
    ScanFadeWindows()
  end
  fadeUpdateElapsed = fadeUpdateElapsed + elapsed
  if fadeUpdateElapsed < 0.05 then return end
  elapsed = fadeUpdateElapsed
  fadeUpdateElapsed = 0

  local now = GetTime()
  local editModeActive = IsEditModeActive()
  local activeEditBox
  if ChatEdit_GetActiveWindow then
    local activeOK, activeWindow = pcall(ChatEdit_GetActiveWindow)
    if activeOK then activeEditBox = activeWindow end
  end
  -- Angedockte Chats teilen sich eine Tab-Leiste und blenden deshalb gemeinsam:
  -- nur das gewaehlte Fenster ist sichtbar, die Tabs der anderen aber auch.
  local dockHovered = false
  local dockActivity = 0
  for _, controller in ipairs(fadeControllers) do
    local controllerEnabled = questEnabled
    if controller.kind == "chat" then controllerEnabled = chatEnabled end
    controller.docked = controller.kind == "chat" and controller.root.isDocked and true or false
    if controllerEnabled then
      local visible = true
      if controller.root.IsVisible then
        local visibleOK, result = pcall(controller.root.IsVisible, controller.root)
        visible = visibleOK and result or false
      end
      if visible and not controller.wasVisible then
        controller.lastActivity = now
      end
      controller.wasVisible = visible
      local hovered = controller.kind == "quest" and IsQuestTrackerHovered(controller.root)
      if controller.kind == "chat" and (visible or controller.docked) then
        local editing = chatControllerByEditBox[activeEditBox] == controller
        if editing then
          controller.editing = true
          controller.lastActivity = now
        elseif controller.editing then
          controller.editing = false
          controller.lastActivity = now
        end
        if controller.editing then hovered = true end
        for _, element in ipairs(controller.elements) do
          if element.frame:IsVisible() and element.frame.IsMouseOver and element.frame:IsMouseOver() then
            hovered = true
            break
          end
          if element.frame.HasFocus and element.frame:HasFocus() then
            hovered = true
            break
          end
        end
      end
      if hovered then controller.lastActivity = now end
      controller.hovered = hovered
      if controller.docked then
        dockHovered = dockHovered or hovered
        dockActivity = math.max(dockActivity, controller.lastActivity)
      end
    end
  end

  for _, controller in ipairs(fadeControllers) do
    local controllerEnabled = questEnabled
    if controller.kind == "chat" then controllerEnabled = chatEnabled end
    if controllerEnabled then
      local hovered = controller.hovered
      if controller.docked then
        hovered = dockHovered
        controller.lastActivity = dockActivity
      end
      if editModeActive then
        -- Sofort voll einblenden; nach dem Verlassen beginnt die Wartezeit neu.
        controller.factor = 1
        controller.lastActivity = now
      end
      local target = (hovered or now - controller.lastActivity < FADE_DELAY) and 1 or 0
      local step = elapsed / FADE_DURATION
      if controller.factor < target then
        controller.factor = math.min(target, controller.factor + step)
      elseif controller.factor > target then
        controller.factor = math.max(target, controller.factor - step)
      end
      for _, element in ipairs(controller.elements) do
        local alpha = element.alpha * controller.factor
        if element.frame == controller.tab then
          controller.applyingAlpha = true
          SetFrameAlpha(element.frame, alpha)
          controller.applyingAlpha = false
        else
          if controller.kind == "chat" and controller.editing then
            alpha = 1
          end
          SetFrameAlpha(element.frame, alpha)
        end
      end
    end
  end
end

-- Blizzard kann Ziel- und Fokusfenster bei einer Auswahl erneut einblenden.
-- Der Hook wendet die gespeicherte Einstellung auch auf dieses Einblenden an.
local function HookUnitFrame(frameName, option)
  local unitFrame = _G[frameName]
  if not unitFrame or unitFramesHooked[frameName] == unitFrame or not unitFrame.HookScript then
    return
  end

  unitFramesHooked[frameName] = unitFrame
  unitFrame:HookScript("OnShow", function(frame)
    if not ShouldHide(option) then
      return
    end
    -- Die geschuetzten Fenster lassen sich im Kampf nicht zuverlaessig
    -- ausblenden, etwa wenn ein Angreifer zum Ziel wird. Die Deckkraft kann
    -- angepasst werden, ohne den geschuetzten Sichtbarkeitszustand zu aendern.
    HideByAlpha(frameName, frame)
  end)
end

local function HookDebuffFrame()
  if C_AddOns and C_AddOns.LoadAddOn then
    pcall(C_AddOns.LoadAddOn, "Blizzard_BuffFrame")
  end
  local debuffFrame = DebuffFrame
  if not debuffFrame or debuffFrameHooked == debuffFrame or not debuffFrame.HookScript then
    return
  end

  debuffFrameHooked = debuffFrame
  debuffFrame:HookScript("OnShow", function(frame)
    if ShouldHide("hideDebuffFrame") then
      HideByAlpha("DebuffFrame", frame)
    end
  end)
end

local function ApplyUnitFrameVisibility(frameName, option)
  if not ShouldHide(option) then
    return
  end
  HookUnitFrame(frameName, option)
  local unitFrame = _G[frameName]
  if unitFrame and unitFrame.SetAlpha then
    HideByAlpha(frameName, unitFrame)
  end
end

---Wendet die Optionen auf alle Kandidaten-Frames an.
function module.Apply()
  if not CleanHudDB then
    return
  end
  SetFadeEnabled()
  HookUnitFrame("TargetFrame", "hideTargetFrame")
  HookUnitFrame("FocusFrame", "hideFocusFrame")
  HookDebuffFrame()
  for _, entry in ipairs(FRAME_OPTIONS) do
    local f = _G[entry.frame]
    if f and f.SetAlpha then
      if ShouldHide(entry.option) then
        HideByAlpha(entry.frame, f)
      else
        RestoreAlpha(entry.frame, f)
      end
    end
  end
  -- Hide/Show ist beim geschuetzten Spielerfenster nur ausserhalb des Kampfes erlaubt.
  local playerFrame = PlayerFrame
  if not playerFrame or InCombatLockdown() then
    return
  end
  if ShouldHide("hidePlayerFrame") then
    if playerFrame:IsShown() then
      playerFrameHidden = true
      playerFrame:Hide()
    end
  elseif playerFrameHidden then
    playerFrameHidden = false
    playerFrame:Show()
  end
end

function module.OnLogin()
  module.Apply()
  if not idleFadeFrame then
    idleFadeFrame = CreateFrame("Frame")
    idleFadeFrame:SetScript("OnUpdate", function(_, elapsed)
      UpdateFadeWindows(elapsed)
    end)
  end
  if not chatActivityFrame then
    chatActivityFrame = CreateFrame("Frame")
    for _, event in ipairs({
      "CHAT_MSG_WHISPER", "CHAT_MSG_BN_WHISPER",
      "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
      "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
      "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
      "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER",
    }) do
      pcall(chatActivityFrame.RegisterEvent, chatActivityFrame, event)
    end
    chatActivityFrame:SetScript("OnEvent", function()
      for _, controller in ipairs(fadeControllers) do
        if controller.kind == "chat" then WakeChat(controller) end
      end
    end)
  end
  if not chatActivationHooksInstalled and hooksecurefunc then
    chatActivationHooksInstalled = true
    pcall(hooksecurefunc, "ChatEdit_ActivateChat", function(editBox)
      local controller = chatControllerByEditBox[editBox]
      if controller then
        controller.editing = true
        WakeChat(controller)
      end
    end)
    pcall(hooksecurefunc, "ChatFrame_OpenChat", function(_, chatFrame)
      local editBox = chatFrame and chatFrame.editBox
      local controller = chatControllerByEditBox[editBox]
      if controller then
        controller.editing = true
        WakeChat(controller)
      end
    end)
  end
  if not applyFrame then
    applyFrame = CreateFrame("Frame")
    applyFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    applyFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    applyFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
    applyFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
    applyFrame:SetScript("OnEvent", function(_, event)
      if event == "PLAYER_TARGET_CHANGED" or event == "PLAYER_FOCUS_CHANGED" then
        local function ApplyVisibility()
          if event == "PLAYER_TARGET_CHANGED" then
            ApplyUnitFrameVisibility("TargetFrame", "hideTargetFrame")
          else
            ApplyUnitFrameVisibility("FocusFrame", "hideFocusFrame")
          end
        end
        ApplyVisibility()
        if not InCombatLockdown() and C_Timer and C_Timer.After then
          C_Timer.After(0, ApplyVisibility)
        end
      else
        module.Apply()
      end
    end)
  end
end

CleanHud.Visibility = module
CleanHud.RegisterModule(module)
