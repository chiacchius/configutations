#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │  macOS defaults · developer-friendly tweaks · run: ./mac_setup.sh --macos│
# │  Every setting can be reverted with: defaults delete <domain> <key>      │
# ╰──────────────────────────────────────────────────────────────────────────╯
set -u

c_ok=$'\e[38;2;166;227;161m'; c_sec=$'\e[1;38;2;203;166;247m'; c_off=$'\e[0m'
section() { printf '\n%s ▸ %s%s\n' "$c_sec" "$1" "$c_off"; }
set_default() { defaults write "$@" && printf '   %s✔%s %s %s\n' "$c_ok" "$c_off" "$2" "${*:3}"; }

osascript -e 'tell application "System Settings" to quit' 2>/dev/null

# ── Finder ────────────────────────────────────────────────────────────────
section "Finder"
set_default NSGlobalDomain AppleShowAllExtensions -bool true
set_default com.apple.finder ShowPathbar -bool true
set_default com.apple.finder ShowStatusBar -bool true
set_default com.apple.finder _FXShowPosixPathInTitle -bool true
set_default com.apple.finder _FXSortFoldersFirst -bool true
set_default com.apple.finder FXPreferredViewStyle -string "Nlsv"          # list view
set_default com.apple.finder FXDefaultSearchScope -string "SCcf"          # search current folder
set_default com.apple.finder FXEnableExtensionChangeWarning -bool false
set_default com.apple.finder NewWindowTarget -string "PfHm"               # new window → ~
set_default com.apple.desktopservices DSDontWriteNetworkStores -bool true # no .DS_Store on shares
set_default com.apple.desktopservices DSDontWriteUSBStores -bool true     # …and on USB drives
chflags nohidden ~/Library && printf '   %s✔%s ~/Library visible\n' "$c_ok" "$c_off"

# Folder sizes in list view ("Calculate all sizes"). The flag lives in nested
# dictionaries, so the domain is exported, edited with PlistBuddy and imported
# back through cfprefsd (editing the .plist on disk directly gets overwritten).
finder_folder_sizes() {
  local pb=/usr/libexec/PlistBuddy tmp view dict key
  tmp="$(mktemp -t finder).plist"
  defaults export com.apple.finder "$tmp" || return 1
  for view in StandardViewSettings FK_StandardViewSettings; do      # normal + search windows
    for dict in ExtendedListViewSettingsV2 ListViewSettings; do
      key=":${view}:${dict}:calculateAllSizes"
      "$pb" -c "Set ${key} true" "$tmp" 2>/dev/null ||
        "$pb" -c "Add :${view} dict" -c "Add :${view}:${dict} dict" -c "Add ${key} bool true" "$tmp" 2>/dev/null
    done
  done
  defaults import com.apple.finder "$tmp" && rm -f "$tmp" &&
    printf '   %s✔%s folder sizes shown in list view (calculateAllSizes)\n' "$c_ok" "$c_off"
}
finder_folder_sizes

# ── Keyboard & text ───────────────────────────────────────────────────────
section "Keyboard & text"
set_default NSGlobalDomain KeyRepeat -int 2                 # fast key repeat
set_default NSGlobalDomain InitialKeyRepeat -int 15         # short delay before repeat
set_default NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false   # no “smart” quotes
set_default NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false    # no em-dash swap
set_default NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false  # no ". " on double space
set_default NSGlobalDomain AppleKeyboardUIMode -int 2       # Tab moves through all controls
# Hold a key to repeat it instead of showing the accents popup (handy in vim).
# Disabled by default because it removes the è/é popup: uncomment if you want it.
# set_default NSGlobalDomain ApplePressAndHoldEnabled -bool false

# ── Dialogs ───────────────────────────────────────────────────────────────
section "Save & print dialogs"
set_default NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
set_default NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true
set_default NSGlobalDomain PMPrintingExpandedStateForPrint -bool true
set_default NSGlobalDomain NSDocumentSaveNewDocumentsToCloud -bool false     # save locally by default

# ── Screenshots ───────────────────────────────────────────────────────────
section "Screenshots"
mkdir -p "$HOME/Pictures/Screenshots"
set_default com.apple.screencapture location -string "$HOME/Pictures/Screenshots"
set_default com.apple.screencapture type -string "png"
set_default com.apple.screencapture disable-shadow -bool true

# ── Dock & Mission Control ────────────────────────────────────────────────
section "Dock"
set_default com.apple.dock show-recents -bool false
set_default com.apple.dock autohide-delay -float 0
set_default com.apple.dock autohide-time-modifier -float 0.35
set_default com.apple.dock minimize-to-application -bool true
set_default com.apple.dock mru-spaces -bool false           # don't reorder Spaces
# set_default com.apple.dock autohide -bool true            # uncomment to auto-hide the Dock

# ── Apps ──────────────────────────────────────────────────────────────────
section "Apps"
set_default com.apple.ActivityMonitor ShowCategory -int 0   # all processes
set_default com.apple.ActivityMonitor IconType -int 5       # CPU graph in the Dock icon
set_default com.apple.TextEdit RichText -int 0              # plain text by default
set_default com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true

# ── Apply ─────────────────────────────────────────────────────────────────
section "Restarting Finder, Dock, SystemUIServer"
for app in Finder Dock SystemUIServer; do killall "$app" &>/dev/null; done
printf '\n%s✨ Done. Some changes need a logout to apply everywhere.%s\n' "$c_ok" "$c_off"
