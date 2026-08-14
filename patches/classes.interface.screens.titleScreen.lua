local Screen = {}
local TitleScreenBackground = require("classes.sprites.TitleScreenBackground")
local CoromonLogo = require("classes.sprites.CoromonLogo")
local Bird = require("classes.sprites.Bird")
local confirmPopupBuilder = require("classes.interface.overlays.confirmPopupBuilder")
local MessagePopup = require("classes.interface.overlays.MessagePopup")
local gameSettingsMigrationTitleScreenMessages = {}
local gameSettingsMigrationTitleScreenOnCompleteFunctions = {}
function Screen:addGameSettingsMigrationTitleScreenMessage(_message)
  gameSettingsMigrationTitleScreenMessages[#gameSettingsMigrationTitleScreenMessages + 1] = _message
end
function Screen:addGameSettingsMigrationTitleScreenOnCompleteFunction(_onComplete)
  gameSettingsMigrationTitleScreenOnCompleteFunctions[#gameSettingsMigrationTitleScreenOnCompleteFunctions + 1] = _onComplete
end
function Screen:new(_onShow)
  local isCoromonRoguePlanet = app:isCoromonRoguePlanet()
  local parentGroup = rectHelper:newContainerObject(displayGroups.titleScreen, {
    width = device.maxContentWidth,
    height = device.maxContentHeight
  })
  magnet:center(parentGroup, 0, 0)
  local parentGroupContentGroup = groupHelper:new(parentGroup)
  local parentGroupTopGroup = groupHelper:new(parentGroup)
  inputHelper:increaseInputLevel()
  inputHelper:setKeyEventShouldDetectUnknownGamepads(true)
  if isCoromonRoguePlanet then
    soundHelper:playMusic("sounds/backgroundMusic/titleScreen_rogue", {fadeOutTime = 0, fadeInTime = 500})
  else
    soundHelper:playMusic("sounds/backgroundMusic/titleScreen", {fadeOutTime = 0, fadeInTime = 500})
  end
  local gamepadNavigation = combinedNavigationBuilder:new()
  local keyboardNavigation = combinedNavigationBuilder:new()
  local inputNavigation = inputNavigationBuilder:new({gamepad = gamepadNavigation, keyboard = keyboardNavigation})
  local titleScreenNavigation = verticalNavigationBuilder:new()
  local focusSelector = FocusSelector:newAnimated(parentGroupTopGroup)
  local function recreateTitleScreen()
    GameCenter:hideAccessPoint()
    timer.cancel("titleScreen")
    display.remove(parentGroup)
    inputHelper:decreaseInputLevel()
    inputHelper:setKeyEventShouldDetectUnknownGamepads(false)
    titleScreen:new()
  end
  local backgroundContainer = groupHelper:newContainer(parentGroupContentGroup, device.maxContentWidth, device.maxContentHeight)
  local background = TitleScreenBackground:new(backgroundContainer, isCoromonRoguePlanet and "rogue" or "default")
  magnet:center(background, 0, 0)
  if app:isDevelopBuild() then
    local devBuildText = textHelper:new(parentGroupContentGroup, "outline_8", "DEV BUILD: V" .. app.version)
    magnet:topCenter(devBuildText, 0, 0)
    parentGroup.devBuildText = devBuildText
    if device.isSimulator then
      do
        local devBuildRoguePlanetIcon = Type.crimsonite:createBigIconWithGlow(parentGroupContentGroup)
        magnetRightToLeftAware:topCenter(devBuildRoguePlanetIcon, -15, 15, devBuildText)
        parentGroup.devBuildRoguePlanetIcon = devBuildRoguePlanetIcon
        local devBuildRoguePlanetCheckbox = UICheckboxBuilder:new(parentGroupContentGroup, isCoromonRoguePlanet, "none", false)
        magnetRightToLeftAware:topCenter(devBuildRoguePlanetCheckbox, 6, 13, devBuildText)
        local function tryTransitionCheckboxTo(_direction, _allowCyclicRotation)
          local newCheckboxValue, didChange = devBuildRoguePlanetCheckbox:getNextCheckboxValue(directionHelper:toHorizontalNumber(_direction), _allowCyclicRotation)
          if not didChange then
            return
          end
          soundHelper:playSound("menuCheckbox")
          CoromonDebugHelper:setShouldLoadRoguePlanetOnDevelopBuild(newCheckboxValue)
          inputHelper:blockInput()
          devBuildRoguePlanetCheckbox:setEnabledStateWithTransition(newCheckboxValue, function()
            inputHelper:unblockInput()
            recreateTitleScreen()
          end)
        end
        local devBuildRoguePlanetCheckboxNavigation = devBuildRoguePlanetCheckbox:createDirectionalAndUseButtonNavigation(function(event)
          tryTransitionCheckboxTo(event.direction)
        end, function(_obj)
          focusSelector:ensureSize(_obj.width, _obj.height)
          magnet:center(focusSelector, 0, 0, _obj)
        end)
        titleScreenNavigation:add(devBuildRoguePlanetCheckboxNavigation)
        inputHelper:addTouchable(devBuildRoguePlanetCheckbox, inputHelper:onReleaseWithinBounds(function(event)
          tryTransitionCheckboxTo("right", true)
        end))
      end
    end
  end
  if not isCoromonRoguePlanet then
    do
      local sunbeamConfigsBySunbeamType = {
        {
          -20,
          180,
          320
        },
        {
          10,
          80,
          290
        },
        {
          -70,
          120,
          230
        }
      }
      for i = 1, #sunbeamConfigsBySunbeamType do
        local sunbeamConfigs = sunbeamConfigsBySunbeamType[i]
        for j = 1, #sunbeamConfigs do
          local sunbeamSprite = imageHelper:new(backgroundContainer, "images/interface/screens/titleScreen/sunbeam_" .. i .. ".png", {
            alpha = 0,
            isVisible = not isTakingUIScreenshots
          })
          magnet:topLeft(sunbeamSprite, sunbeamConfigs[j], 0, background)
          transition.wiggle(sunbeamSprite, {
            function(_next, _obj, _overtime)
              transition.show(_obj, 1500, outQuad, {
                overtime = _overtime,
                delay = math.random(100, 2500)
              }, _next)
            end,
            function(_next, _obj, _overtime)
              transition.fadeOut(_obj, 1500, inQuad, {
                delay = 500,
                overtime = _overtime,
                delay = math.random(100, 500)
              }, _next)
            end
          })
        end
      end
      local foreground = imageHelper:newObject(backgroundContainer, "images/interface/screens/titleScreen/foreground.png")
      magnet:bottomCenter(foreground, 0, 0)
      local foregroundBottomLeft = imageHelper:newObject(backgroundContainer, "images/interface/screens/titleScreen/foreground_bottomLeft.png")
      magnet:bottomLeft(foregroundBottomLeft, 0, 0)
      local foregroundBottomRight = imageHelper:newObject(backgroundContainer, "images/interface/screens/titleScreen/foreground_bottomRight.png")
      magnet:bottomRight(foregroundBottomRight, 0, 0)
      local foregroundTopLeft = imageHelper:newObject(backgroundContainer, "images/interface/screens/titleScreen/foreground_topLeft.png")
      magnet:topLeft(foregroundTopLeft, 0, 0)
      local foregroundTopRight = imageHelper:newObject(backgroundContainer, "images/interface/screens/titleScreen/foreground_topRight.png")
      magnet:topRight(foregroundTopRight, 0, 0)
      parentGroup.foreground = foreground
      parentGroup.foregroundBottomLeft = foregroundBottomLeft
      parentGroup.foregroundBottomRight = foregroundBottomRight
      parentGroup.foregroundTopLeft = foregroundTopLeft
      parentGroup.foregroundTopRight = foregroundTopRight
      local function createBird(_xOffset, _yOffset, _deltaLimits)
        local bird = Bird:new(backgroundContainer, "titleScreen", transition, _deltaLimits)
        if isTakingUIScreenshots then
          bird.isVisible = false
        end
        local function doRandomActionAfterDelay()
          timer.performWithRandomDelay(3000, 5000, function()
            bird:tryRandomAction(function(_deltaTileX, _deltaTileY)
              if display:isDisplayObject(bird) then
                doRandomActionAfterDelay()
              end
            end)
          end, "titleScreen")
        end
        doRandomActionAfterDelay()
        magnet:bottomCenter(bird, _xOffset, _yOffset, foreground)
      end
      createBird(-70, 60, {
        left = math.floor(8.125),
        top = 4,
        right = math.floor(4.375),
        bottom = 2
      })
      createBird(-140, 80, {
        left = math.floor(3.75),
        top = 4,
        right = math.floor(8.75),
        bottom = 2
      })
      createBird(110, 80, {
        left = math.floor(6.875),
        top = 4,
        right = math.floor(5.625),
        bottom = 2
      })
      createBird(160, 100, {
        left = math.floor(10),
        top = 4,
        right = math.floor(2.5),
        bottom = 2
      })
      if not isTakingUIScreenshots then
        TitleScreenBackground:createRandomBirdAnimations(backgroundContainer, "titleScreen")
      end
    end
  end
  local logo = CoromonLogo:new(parentGroupContentGroup, {alpha = 0})
  magnet:center(logo, 0, isCoromonRoguePlanet and -70 or -40)
  local swurmySequenceShuffleBag = Shufflebag:new():addByAmountObjectArray({
    {amount = 4, object = "blink_2"},
    {amount = 2, object = "blink_1"},
    {amount = 2, object = "bite"},
    {amount = 1, object = "lookAway"}
  })
  local function playRandomSwurmySequences()
    logo:playSwurmySequence(swurmySequenceShuffleBag:roll(), function()
      timer.performWithRandomDelay(2000, 3000, function()
        playRandomSwurmySequences()
      end, "titleScreen")
    end)
  end
  if isCoromonRoguePlanet then
    local roguePlanetLogo = imageHelper:new(parentGroupContentGroup, "images/interface/screens/titleScreen/logoRoguePlanet.png")
    magnet:center(roguePlanetLogo, 0, -6)
    parentGroup.roguePlanetLogo = roguePlanetLogo
  end
  local menuButtonsGroup = groupHelper:new(parentGroupContentGroup)
  menuButtonsGroup.alpha = 0
  local menuButtonsNavigation = verticalNavigationBuilder:new()
  local mainButtonStyle = UIContainerStyle.gradient_blueOrFluorescent
  local redButtonStyle = UIContainerStyle.gradient_red
  local playButtonTextPrepared = textHelper:newPrepared("outline_10_bold", {
    text = localise("menu.titleScreen.playButton"),
    fillEffect = mainButtonStyle:getFontOutlineFillEffect()
  })
  local settingsButtonTextPrepared = textHelper:newPrepared("outline_10_bold", {
    text = localise("menu.pauseMenuScreen.settingsScreen"),
    fillEffect = mainButtonStyle:getFontOutlineFillEffect()
  })
  local modsButtonTextPrepared = textHelper:newPrepared("outline_10_bold", {
    text = "Mods",
    fillEffect = mainButtonStyle:getFontOutlineFillEffect()
  })
  local exitButtonTextPrepared = not (device.isIOS or device.isTvOS or device.isSwitch) and textHelper:newPrepared("outline_10_bold", {
    text = localise("menu.titleScreen.exitButton"),
    fillEffect = redButtonStyle:getFontOutlineFillEffect()
  }) or nil
  local buttonWidth = math.max(60, playButtonTextPrepared.width, settingsButtonTextPrepared.width, modsButtonTextPrepared.width, exitButtonTextPrepared and exitButtonTextPrepared.width or 0) + 16
  local buttonHeight = 24
  local buttonSpacing = -1
  local playButton = UIContainerBuilder:new(menuButtonsGroup, mainButtonStyle, buttonWidth, buttonHeight)
  magnet:atBottomCenter(playButton, 0, 4, parentGroup.roguePlanetLogo or logo)
  local playButtonText = textHelper:spawnPrepared(playButton, playButtonTextPrepared)
  magnet:center(playButtonText, 0, -2, playButton)
  local playButtonNavigation = navigations:createUseButtonNavigation(playButton)
  playButtonNavigation:setOnObtainFocus(focusSelector:ensureSizeAndAlignToGradientButton())
  menuButtonsNavigation:addAndSetSelected(playButtonNavigation)
  inputHelper:addMouseHoverable(playButton, UIButton:showHoverVariantOnHover())
  local settingsButton = UIContainerBuilder:new(menuButtonsGroup, mainButtonStyle, buttonWidth, buttonHeight)
  magnet:atBottomCenter(settingsButton, 0, buttonSpacing, playButton)
  local settingsButtonText = textHelper:spawnPrepared(settingsButton, settingsButtonTextPrepared)
  magnet:center(settingsButtonText, 0, -2, settingsButton)
  local settingsButtonNavigation = navigations:createUseButtonNavigation(settingsButton)
  settingsButtonNavigation:setOnObtainFocus(focusSelector:ensureSizeAndAlignToGradientButton())
  menuButtonsNavigation:add(settingsButtonNavigation)
  inputHelper:addMouseHoverable(settingsButton, UIButton:showHoverVariantOnHover())
  local modsButton = UIContainerBuilder:new(menuButtonsGroup, mainButtonStyle, buttonWidth, buttonHeight)
  magnet:atBottomCenter(modsButton, 0, buttonSpacing, settingsButton)
  local modsButtonText = textHelper:spawnPrepared(modsButton, modsButtonTextPrepared)
  magnet:center(modsButtonText, 0, -2, modsButton)
  local modsButtonNavigation = navigations:createUseButtonNavigation(modsButton)
  modsButtonNavigation:setOnObtainFocus(focusSelector:ensureSizeAndAlignToGradientButton())
  menuButtonsNavigation:add(modsButtonNavigation)
  inputHelper:addMouseHoverable(modsButton, UIButton:showHoverVariantOnHover())
  local exitButton
  if not device.isIOS and not device.isTvOS and not device.isSwitch then
    exitButton = UIContainerBuilder:new(menuButtonsGroup, redButtonStyle, buttonWidth, buttonHeight)
    magnet:atBottomCenter(exitButton, 0, buttonSpacing, modsButton)
    local exitButtonText = textHelper:spawnPrepared(exitButton, exitButtonTextPrepared)
    magnet:center(exitButtonText, 0, -2, exitButton)
    local exitButtonNavigation = navigations:createUseButtonNavigation(exitButton)
    exitButtonNavigation:setOnObtainFocus(focusSelector:ensureSizeAndAlignToGradientButton())
    menuButtonsNavigation:add(exitButtonNavigation)
    inputHelper:addMouseHoverable(exitButton, UIButton:showHoverVariantOnHover())
  end
  titleScreenNavigation:addAndSetSelected(menuButtonsNavigation)
  if not gameSettings:getEnableOnlineSavesSetting() and not device:hasToUnlockFullGame() and not device.usesICloud then
    local onlineSavesDisabled = imageHelper:new(menuButtonsGroup, "images/interface/screens/titleScreen/onlineSavesDisabled.png")
    magnetRightToLeftAware:atRightCenter(onlineSavesDisabled, 4, -1, settingsButton)
    parentGroup.onlineSavesDisabled = onlineSavesDisabled
  end
  gamepadNavigation:add(navigations:createShowNavigation(focusSelector))
  gamepadNavigation:add(titleScreenNavigation)
  local menuButtonsNumericKeyNavigation = navigations:createNumericKeyTouchNavigation(menuButtonsNavigation:getChildObjects())
  gamepadNavigation:add(menuButtonsNumericKeyNavigation)
  keyboardNavigation:add(menuButtonsNumericKeyNavigation)
  local socialButtonsNavigation = horizontalNavigationBuilder:new():setRightToLeftAware()
  if not device.isSwitch and not app:usesTapTapAndroidStore() and false then
    do
      local socialMediaButtonSpacing = 28
      local socialMediaButtonMargin = gameSettings:getSafeHorizontalInsetOrAtleast(4)
      local socialMediaButtons = {}
      local function addSocialMediaButton(_socialMediaProvider, _url, _side, _index)
        local socialMediaButton = groupHelper:newAnchored(parentGroupContentGroup)
        local baseButton = imageHelper:new(socialMediaButton, "images/interface/screens/titleScreen/" .. _socialMediaProvider .. ".png")
        local hoverButton = imageHelper:new(socialMediaButton, "images/interface/screens/titleScreen/" .. _socialMediaProvider .. "_hover.png")
        local xOffset = socialMediaButtonMargin + (_index - 1) * socialMediaButtonSpacing
        magnet:invalidateOnSafeAreaChangedEvent(baseButton, function()
          magnetRightToLeftAware(_side == "left" and "bottomLeft" or "bottomRight", socialMediaButton, xOffset, 2)
        end)
        inputHelper:addMouseHoverable(baseButton, UIButton:switchVisibilitiesOnHover(baseButton, hoverButton))
        inputHelper:addTouchable(socialMediaButton, UIButton:createTouchableListener(UIButtonTransition.fancyPress, function(event)
          system.openURL(_url)
        end))
        socialButtonsNavigation:add(navigations:createUseButtonNavigation(socialMediaButton, function(_obj)
          focusSelector:ensureSize(baseButton.width, baseButton.height - 5)
          magnet:center(focusSelector, 0, -1, baseButton)
        end))
        socialMediaButtons[#socialMediaButtons + 1] = socialMediaButton
      end
      addSocialMediaButton("discord", "https://discord.gg/coromon", "left", 1)
      addSocialMediaButton("youtube", "https://www.youtube.com/@CoromonTheGame", "left", 2)
      addSocialMediaButton("instagram", "https://www.instagram.com/coromonthegame", "right", 2)
      addSocialMediaButton("facebook", "https://www.facebook.com/coromonthegame", "right", 1)
      parentGroup.socialMediaButtons = socialMediaButtons
    end
  end
  titleScreenNavigation:add(socialButtonsNavigation)
  local ajaxLoader = AjaxLoader:newPlaying(parentGroupContentGroup, {isVisible = false})
  magnet:center(ajaxLoader, 0, 12, parentGroup)
  inputHelper:enableNativeBackToExitForAndroid()
  local hasShownSaveslotClustersScreen = false
  local function showSaveslotClustersScreen()
    hasShownSaveslotClustersScreen = true
    inputHelper:disableNativeBackToExitForAndroid()
    GameCenter:hideAccessPoint()
    inputNavigation:handleRemoveFocus()
  end
  local function hideSaveslotClustersScreen()
    inputHelper:enableNativeBackToExitForAndroid()
    GameCenter:showAccessPoint(languageHelper:selectedLanguageCodeRendersRightToLeft() and "topLeading" or "topTrailing", not hasShownSaveslotClustersScreen)
    inputNavigation:handleObtainFocus()
  end
  inputHelper:addTouchable(playButton, UIButton:createTouchableListener(UIButtonTransition.fancyPress, function(event)
    inputHelper:blockInput()
    showSaveslotClustersScreen()
    ajaxLoader.isVisible = true
    IAP:validatePurchasesIfOnAndroid(function()
      SaveslotFacade:getSaveslotClustersByDeviceId(function(_error, _saveslotClustersPerDeviceId)
        ajaxLoader.isVisible = false
        local confirmPopup = confirmPopupBuilder:newIf(_error ~= nil, {
          text = _error and localise("menu.titleScreen.confirmPopup.wantToLoadOfflineSaveslot.switch", {
            error = localise("global.OnlineError." .. _error)
          }) or nil,
          onNo = hideSaveslotClustersScreen,
          createCustomPopupContentFunction = function()
            return imageHelper:new(nil, "images/interface/screens/titleScreen/onlineSavesDisabled.png")
          end,
          onYes = function()
            if _error ~= nil then
              gameSettings:setEnableOnlineSavesSetting(false)
              gameSettings:saveSettings()
            end
            pauseMenu:createInstance()
            pauseMenu:addOnAfterCloseFunction(hideSaveslotClustersScreen)
            local screenName, screenParams = SaveslotClustersScreen:getScreenForTitleScreen(_saveslotClustersPerDeviceId, function(_saveslotCluster, _saveslotIndex, _saveslot, _saveslotData, _onWorldLoaded)
              inputNavigation:handleRemoveFocus()
              soundHelper:stopMusic(300)
              worldTransitions:inTransition("fade", function()
                timer.cancel("titleScreen")
                display.remove(parentGroup)
                pauseMenu:forceDestroyIfCreated()
                inputHelper:decreaseInputLevel()
                inputHelper:setKeyEventShouldDetectUnknownGamepads(false)
                if app:isCoromon1() and not gameSettings:didImportInitialSharedWearableItemsAndMonsterSpriteSkinUIDs() then
                  local saveslotsClustersByDeviceIds = SaveslotPreferences:getSaveslotsClustersByDeviceIds(OnlineAuthentication:getDeviceIds() or {"self"})
                  for i = 1, #saveslotsClustersByDeviceIds do
                    local saveslotClusters = saveslotsClustersByDeviceIds[i]
                    for j = 1, #saveslotClusters do
                      local saveslotCluster = saveslotClusters[j]
                      local saveslotData = saveslotCluster.offlineManual or saveslotCluster.offlineAuto
                      if saveslotData then
                        local decryptedSaveslotData = saveslotDataHelper:decrypt(saveslotData.encryptedData)
                        if decryptedSaveslotData then
                          gameSettings:synchronizeSharedWearableItemsAndMonsterSpriteSkinUIDs(decryptedSaveslotData)
                        end
                      end
                    end
                  end
                  gameSettings:setDidImportInitialSharedWearableItemsAndMonsterSpriteSkinUIDs()
                end
                if not _saveslotData then
                  local saveslotData = {}
                  if app:isCoromon1() then
                    gameSettings:synchronizeSharedWearableItemsAndMonsterSpriteSkinUIDs(saveslotData, true)
                    gameSettings:saveSettings()
                  end
                  playerStateHelper:createNewGame(_saveslotIndex, _saveslotCluster, "fade", _onWorldLoaded)
                else
                  if app:isCoromon1() then
                    gameSettings:synchronizeSharedWearableItemsAndMonsterSpriteSkinUIDs(_saveslotData)
                    gameSettings:saveSettings()
                  end
                  local offlineAutoVersionId = _saveslotCluster.offlineAuto and _saveslotCluster.offlineAuto.versionId or nil
                  local offlineManualVersionId = _saveslotCluster.offlineManual and _saveslotCluster.offlineManual.versionId or nil
                  local onlineAutoVersionId = _saveslotCluster.onlineAuto and _saveslotCluster.onlineAuto.version or nil
                  local onlineManualVersionId = _saveslotCluster.onlineManual and _saveslotCluster.onlineManual.version or nil
                  local iCloudAutoVersionId = _saveslotCluster.iCloudAuto and _saveslotCluster.iCloudAuto.versionId or nil
                  local iCloudManualVersionId = _saveslotCluster.iCloudManual and _saveslotCluster.iCloudManual.versionId or nil
                  playerStateHelper:loadGame(_saveslotData, _saveslotCluster, onlineManualVersionId or offlineManualVersionId or iCloudManualVersionId, onlineAutoVersionId or offlineAutoVersionId or iCloudAutoVersionId, "fade", function()
                    _onWorldLoaded()
                  end)
                end
              end)
            end)
            pauseMenu:showScreen(screenName, screenParams)
          end
        })
        if confirmPopup then
          confirmPopup:open()
        end
      end)
    end)
  end))
  inputHelper:addTouchable(settingsButton, UIButton:createTouchableListener(UIButtonTransition.fancyPress, function(event)
    inputNavigation:handleRemoveFocus()
    inputHelper:disableNativeBackToExitForAndroid()
    pauseMenu:createInstance()
    local originalLanguageCode = languageHelper:getSelectedLanguageCode()
    pauseMenu:addOnAfterCloseFunction(function()
      if originalLanguageCode ~= languageHelper:getSelectedLanguageCode() then
        recreateTitleScreen()
      else
        inputHelper:enableNativeBackToExitForAndroid()
        inputNavigation:handleObtainFocus()
      end
    end)
    pauseMenu:showScreen(settingsScreen:getScreenForTitleScreen())
  end))
  inputHelper:addTouchable(modsButton, UIButton:createTouchableListener(UIButtonTransition.fancyPress, function(event)
    inputNavigation:handleRemoveFocus()
    inputHelper:disableNativeBackToExitForAndroid()
    pauseMenu:createInstance()
    pauseMenu:addOnAfterCloseFunction(function()
      inputHelper:enableNativeBackToExitForAndroid()
      inputNavigation:handleObtainFocus()
    end)
    pauseMenu:showScreenModloader("modLoader.screens.modsScreen", {isFromTitleScreen = true, hasTransition = true})
  end))
  if exitButton then
    inputHelper:addTouchable(exitButton, UIButton:createTouchableListener(UIButtonTransition.fancyPress, function(event)
      confirmPopupBuilder:new({
        text = localise("menu.titleScreen.confirmPopup"),
        onYes = native.requestExit
      }):open()
    end))
  end
  inputHelper:blockInput()
  local function playForegroundIntro()
    local foreground = parentGroup.foreground
    local foregroundBottomLeft = parentGroup.foregroundBottomLeft
    local foregroundBottomRight = parentGroup.foregroundBottomRight
    local foregroundTopLeft = parentGroup.foregroundTopLeft
    local foregroundTopRight = parentGroup.foregroundTopRight
    local foregroundRise = foreground.height * 0.4
    transition.fromDelta(foreground, 450, outQuad, {y = foregroundRise})
    transition.fadeIn(foreground, 450, outQuad)
    local bottomLeftDeltaX = -foregroundBottomLeft.width * 0.65
    local bottomLeftDeltaY = foregroundBottomLeft.height * 0.5
    transition.fromDelta(foregroundBottomLeft, 400, outQuad, {x = bottomLeftDeltaX, y = bottomLeftDeltaY}, {delay = 60})
    transition.fadeIn(foregroundBottomLeft, 400, outQuad, {delay = 60})
    local bottomRightDeltaX = foregroundBottomRight.width * 0.6
    local bottomRightDeltaY = foregroundBottomRight.height * 0.45
    transition.fromDelta(foregroundBottomRight, 400, outQuad, {x = bottomRightDeltaX, y = bottomRightDeltaY}, {delay = 80})
    transition.fadeIn(foregroundBottomRight, 400, outQuad, {delay = 80})
    local topLeftDeltaX = -foregroundTopLeft.width * 0.6
    local topLeftDeltaY = -foregroundTopLeft.height * 0.6
    transition.fromDelta(foregroundTopLeft, 350, outQuad, {x = topLeftDeltaX, y = topLeftDeltaY}, {delay = 110})
    transition.fadeIn(foregroundTopLeft, 350, outQuad, {delay = 110})
    local topRightDeltaX = foregroundTopRight.width * 0.65
    local topRightDeltaY = -foregroundTopRight.height * 0.6
    transition.fromDelta(foregroundTopRight, 350, outQuad, {x = topRightDeltaX, y = topRightDeltaY}, {delay = 130})
    transition.fadeIn(foregroundTopRight, 350, outQuad, {delay = 130})
  end
  if parentGroup.foreground then
    playForegroundIntro()
  end
  transition.fadeIn(parentGroup, 350, outQuad, function()
    transition.to(logo, 500, inQuad, {alpha = 1}, {delay = 150})
    transition.to(menuButtonsGroup, 500, inQuad, {alpha = 1}, {delay = 150}, function()
      playRandomSwurmySequences()
      inputHelper:unblockInput()
      functionHelper:forEachOnComplete(gameSettingsMigrationTitleScreenMessages, function(_message, _onMessageComplete)
        MessagePopup:newImportant(_message, _onMessageComplete):open()
      end, function()
        gameSettingsMigrationTitleScreenMessages = {}
        functionHelper:forEachOnComplete(gameSettingsMigrationTitleScreenOnCompleteFunctions, function(_onCompleteFunction, _onCompleteFunctionComplete)
          _onCompleteFunction(_onCompleteFunctionComplete)
        end, function()
          gameSettingsMigrationTitleScreenOnCompleteFunctions = {}
          inputNavigation:handleObtainFocus()
          gameSettings:optionallyShowKeyboardControls(function()
            GameCenter:showAccessPoint(languageHelper:selectedLanguageCodeRendersRightToLeft() and "topLeading" or "topTrailing", not hasShownSaveslotClustersScreen)
            if _onShow then
              _onShow(parentGroup)
            end
          end)
        end)
      end)
    end)
  end)
  return parentGroup
end
return Screen
