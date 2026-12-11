#!/usr/bin/env bash

defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXPreferredViewStyle -string clmv
defaults write com.apple.finder FXDefaultSearchScope -string SCcf
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
chflags nohidden ~/Library
chmod 700 ~

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
defaults write com.apple.dock tilesize -int 48
defaults write com.apple.dock orientation -string bottom
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock persistent-others -array

defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain AppleKeyboardUIMode -int 3
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain AppleShowScrollBars -string Always
defaults write NSGlobalDomain AppleScrollerPagingBehavior -bool true
defaults write NSGlobalDomain AppleHighlightColor -string "0.650980 0.850980 0.580392"
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSWindowResizeTime -float 0.001
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
defaults write NSGlobalDomain PMPrintingExpandedStateForPrint2 -bool true
defaults write NSGlobalDomain com.apple.springing.enabled -bool true
defaults write NSGlobalDomain com.apple.springing.delay -float 0

defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 3
defaults write NSGlobalDomain com.apple.mouse.scaling -float 3
defaults write NSGlobalDomain ContextMenuGesture -int 1
defaults -currentHost write NSGlobalDomain com.apple.trackpad.enableSecondaryClick -bool true
defaults -currentHost write NSGlobalDomain com.apple.trackpad.trackpadCornerClickBehavior -int 1
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    defaults write "$domain" Clicking -bool true
    defaults write "$domain" TrackpadRightClick -bool true
    defaults write "$domain" TrackpadCornerSecondaryClick -int 2
    defaults write "$domain" TrackpadThreeFingerDrag -bool true
done
for domain in com.apple.AppleMultitouchMouse com.apple.driver.AppleBluetoothMultitouch.mouse; do
    defaults write "$domain" MouseButtonMode -string TwoButton
done

mkdir -p ~/Desktop/Screenshots
defaults write com.apple.screencapture location -string ~/Desktop/Screenshots
defaults write com.apple.screencapture disable-shadow -bool true

defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true
defaults write com.apple.menuextra.clock ShowSeconds -bool true
defaults write com.apple.menuextra.clock FlashDateSeparators -bool true

defaults write com.apple.ActivityMonitor OpenMainWindow -bool true
defaults write com.apple.ActivityMonitor IconType -int 5
defaults write com.apple.ActivityMonitor ShowCategory -int 0

# Rex's look has no config file yet: init.lua only takes keybindings. These
# preference keys are undocumented and may change in a Rex update. Move them to
# rex.set in init.lua once Rex supports general settings there.
rex=com.superlogical.rex
osascript -e 'quit app "Rex"' >/dev/null 2>&1
defaults write "$rex" Workspace.lightThemeID -string coastal-linen
defaults write "$rex" Workspace.appearance -string light
defaults write "$rex" Workspace.terminalFontName -string "JetBrainsMono Nerd Font"
defaults write "$rex" Workspace.terminalFontPointSize -int 15
defaults write "$rex" Workspace.terminalCellHeightPercent -int 20
defaults write "$rex" Workspace.terminalCursorStyle -string bar
defaults write "$rex" Workspace.terminalCursorBlinkIntervalMilliseconds -int 0
defaults write "$rex" Workspace.terminalCursorBlinkUsesCustomInterval -bool false
defaults write "$rex" Workspace.terminalOptionKeyBehavior -string leftActsAsAlt
defaults write "$rex" Workspace.terminalPaddingX -int 16
defaults write "$rex" Workspace.terminalPaddingY -int 12
defaults write "$rex" Workspace.terminalCopyOnSelect -bool false
defaults write "$rex" rex.developer-mode-enabled -bool true
defaults write "$rex" Workspace.experiments.isAdvancedAppearanceEnabled -bool true
defaults write "$rex" Workspace.usesAdvancedCustomization -bool true
defaults write "$rex" Workspace.windowTransparencyPercent -int 8
defaults write "$rex" Workspace.toolbarBehavior -string onHover
defaults write "$rex" Workspace.paneHeaderVisibility -string onHover
defaults write "$rex" Workspace.showsPaneHeaders -bool false
defaults write "$rex" Workspace.showsActivePaneBorder -bool true
defaults write "$rex" Workspace.activePaneBorderColor -string accent
defaults write "$rex" Workspace.activePaneBorderTransition -string fade
defaults write "$rex" Workspace.inactivePaneContentOpacity -string 0.85
defaults write "$rex" Workspace.animationStyle -string snappy
defaults write "$rex" Workspace.balancesSplitsOnCreation -bool true
defaults write "$rex" Workspace.terminalPaddingColor -string extend
defaults write "$rex" Workspace.tintsPanesWithProgramBackground -bool true
defaults write "$rex" Workspace.terminalImproveTextContrast -bool true
defaults write "$rex" Workspace.cursorShadersEnabled -bool true
defaults write "$rex" Workspace.cursorShader -string comet
defaults write "$rex" Workspace.terminalCopyAnimation -bool true
defaults write "$rex" Workspace.terminalSelectionRoundedCorners -bool true
defaults write "$rex" Workspace.terminalSmoothScrolling -bool true
defaults write "$rex" Workspace.smoothResizeEnabled -bool true
defaults write "$rex" Workspace.showsKeySequenceHints -bool true

killall Finder Dock SystemUIServer ControlCenter >/dev/null 2>&1
