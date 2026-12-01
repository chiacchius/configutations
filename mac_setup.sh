#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │  mac_setup.sh · dotfiles for macOS (Apple Silicon / Intel)               │
# │  Homebrew · Oh My Zsh · Starship · tmux · vim · Ghostty · Catppuccin     │
# │                                                                          │
# │  Config files are SYMLINKED from this repo: edit them here, changes are  │
# │  live. Anything already in place is moved to ~/.dotfiles_backup/<date>.  │
# ╰──────────────────────────────────────────────────────────────────────────╯
# Compatible with the stock macOS /bin/bash 3.2.

set -o pipefail

REPO="$(cd "$(dirname "$0")" && pwd -P)"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"
CONFIG="$HOME/.config"
CATPPUCCIN="https://raw.githubusercontent.com/catppuccin"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# ── Catppuccin Mocha colours for the installer itself ───────────────────────
rgb() { printf '\033[38;2;%sm' "$1"; }
MAUVE=$(rgb "203;166;247"); PINK=$(rgb "245;194;231"); RED=$(rgb "243;139;168")
PEACH=$(rgb "250;179;135"); YELLOW=$(rgb "249;226;175"); GREEN=$(rgb "166;227;161")
TEAL=$(rgb "148;226;213"); BLUE=$(rgb "137;180;250"); GREY=$(rgb "108;112;134")
BOLD=$'\033[1m'; RESET=$'\033[0m'

ok()     { printf '  %s✔%s %s\n' "$GREEN" "$RESET" "$*"; }
info()   { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$*"; }
warn()   { printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$*"; }
fail()   { printf '  %s✘ %s%s\n' "$RED" "$*" "$RESET" >&2; }
banner() {
  printf '\n%s╭──%s %s%s%s\n' "$MAUVE" "$RESET" "$BOLD$PINK" "$1" "$RESET"
  printf '%s╰────────────────────────────────────────────────────────%s\n' "$MAUVE" "$RESET"
}
has() { command -v "$1" >/dev/null 2>&1; }

logo() {
  printf '%s' "$MAUVE$BOLD"
  cat <<'EOF'

   ┏┳┓┏━┓┏━╸   ┏━╸┏━┓┏┓╻┏━╸
   ┃┃┃┣━┫┃     ┃  ┃ ┃┃┗┫┣╸
   ╹ ╹╹ ╹┗━╸   ┗━╸┗━┛╹ ╹╹
EOF
  printf '%s   %sdotfiles for macOS · Catppuccin Mocha%s\n' "$RESET" "$GREY" "$RESET"
  printf '   '
  for c in "$RED" "$PEACH" "$YELLOW" "$GREEN" "$TEAL" "$BLUE" "$MAUVE" "$PINK"; do printf '%s██%s' "$c" "$RESET"; done
  printf '\n'
}

# ── Helpers ─────────────────────────────────────────────────────────────────
# link <repo-relative source> <absolute destination>
link() {
  local src="$REPO/$1" dst="$2" saved
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    ok "already linked ${dst/#$HOME/~}"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP"
    saved="$BACKUP/$(printf '%s' "${dst#$HOME/}" | tr '/' '%')"
    mv "$dst" "$saved"
    warn "backup ${dst/#$HOME/~} → ${saved/#$HOME/~}"
  fi
  ln -s "$src" "$dst" && ok "linked ${dst/#$HOME/~} → ${src/#$HOME/~}"
}

# fetch <url> <destination>   (download a theme file)
fetch() {
  mkdir -p "$(dirname "$2")"
  if curl -fsSL --retry 3 --retry-delay 2 "$1" -o "$2.tmp"; then
    mv "$2.tmp" "$2" && ok "downloaded ${2/#$HOME/~}"
  else
    rm -f "$2.tmp"; fail "download failed: $1"; return 1
  fi
}

# clone <github owner/repo> <destination>
clone() {
  if [ -d "$2/.git" ]; then
    git -C "$2" pull --quiet --ff-only && ok "updated $(basename "$2")" || warn "could not update $(basename "$2")"
  else
    git clone --quiet --depth=1 "https://github.com/$1.git" "$2" && ok "cloned $1"
  fi
}

# ── Steps ───────────────────────────────────────────────────────────────────
step_brew() {
  banner "󰏗  Homebrew packages & apps"
  if ! xcode-select -p >/dev/null 2>&1; then
    warn "Xcode Command Line Tools missing: a dialog will open, re-run this script afterwards."
    xcode-select --install; exit 1
  fi
  if ! has brew; then
    info "installing Homebrew…"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || exit 1
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
  fi
  ok "Homebrew $(brew --version | head -1 | awk '{print $2}')"
  brew bundle --file="$REPO/Brewfile" && ok "Brewfile installed"
}

step_zsh() {
  banner "  Zsh · Oh My Zsh · plugins · Starship"
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "installing Oh My Zsh…"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  else
    ok "Oh My Zsh already installed"
  fi
  clone zsh-users/zsh-autosuggestions          "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  clone zsh-users/zsh-syntax-highlighting      "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
  clone zsh-users/zsh-history-substring-search "$ZSH_CUSTOM/plugins/zsh-history-substring-search"
  clone MichaelAquilina/zsh-you-should-use     "$ZSH_CUSTOM/plugins/you-should-use"
  clone Aloxaf/fzf-tab                         "$ZSH_CUSTOM/plugins/fzf-tab"

  fetch "$CATPPUCCIN/zsh-syntax-highlighting/main/themes/catppuccin_mocha-zsh-syntax-highlighting.zsh" \
        "$CONFIG/zsh/catppuccin-syntax-highlighting.zsh"
  link zsh/.zshrc               "$HOME/.zshrc"
  link zsh/aliases.zsh          "$CONFIG/zsh/aliases.zsh"
  link zsh/functions.zsh        "$CONFIG/zsh/functions.zsh"
  link starship/starship.toml   "$CONFIG/starship.toml"
  link bin/disk-free            "$HOME/.local/bin/disk-free"
  link bin/net-ip               "$HOME/.local/bin/net-ip"
  link bin/bigfiles             "$HOME/.local/bin/bigfiles"

  if [ ! -f "$HOME/.zshrc.local" ]; then
    printf '%s\n' "# Machine-specific settings & secrets (not in git). Sourced by ~/.zshrc." \
                  "# export NO_FETCH=1        # disable the fastfetch greeting" > "$HOME/.zshrc.local"
    ok "created ~/.zshrc.local for private settings"
  fi
  [ "$(dscl . -read "$HOME" UserShell 2>/dev/null | awk '{print $2}')" = "/bin/zsh" ] \
    || { chsh -s /bin/zsh && ok "default shell → /bin/zsh"; }
}

step_tmux() {
  banner "  tmux · TPM · resurrect/continuum"
  link tmux/.tmux.conf "$HOME/.tmux.conf"
  link tmux/scripts    "$CONFIG/tmux/scripts"
  clone tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
  # TPM reads the plugin list from a running server that loaded ~/.tmux.conf
  if command -v tmux >/dev/null 2>&1 &&
     tmux -f "$HOME/.tmux.conf" new-session -d -s __tpm_setup 2>/dev/null &&
     "$HOME/.tmux/plugins/tpm/tpm" >/dev/null 2>&1 &&
     "$HOME/.tmux/plugins/tpm/bin/install_plugins" >/dev/null 2>&1; then
    tmux kill-session -t __tpm_setup 2>/dev/null
    ok "tmux plugins installed (resurrect, continuum)"
  else
    tmux kill-session -t __tpm_setup 2>/dev/null
    warn "open tmux and press  Ctrl-z  I  to install plugins"
  fi
}

step_nano() {
  banner "󰲶  nano · Catppuccin · syntax highlighting"
  if [ ! -x "$(brew --prefix 2>/dev/null)/bin/nano" ]; then
    warn "GNU nano is not installed (macOS ships pico): run --brew first"
  fi
  link nano/nanorc "$CONFIG/nano/nanorc"
  if [ -f "$HOME/.nanorc" ] && [ ! -L "$HOME/.nanorc" ]; then
    warn "~/.nanorc exists and takes precedence over ~/.config/nano/nanorc"
  fi
}

step_vim() {
  banner "  Vim · vim-plug · Catppuccin"
  link vim/.vimrc "$HOME/.vimrc"
  mkdir -p "$HOME/.vim/undodir"
  fetch https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim "$HOME/.vim/autoload/plug.vim"
  vim -E -s -u "$HOME/.vimrc" +PlugInstall +PlugClean! +qall >/dev/null 2>&1
  ok "vim plugins installed"
}

step_themes() {
  banner "󰏘  Catppuccin themes: bat · btop · eza · lazygit · fastfetch"
  # bat
  if has bat; then
    local bat_dir; bat_dir="$(bat --config-dir)"
    fetch "$CATPPUCCIN/bat/main/themes/Catppuccin%20Mocha.tmTheme" "$bat_dir/themes/Catppuccin Mocha.tmTheme"
    link bat/config "$bat_dir/config"
    bat cache --build >/dev/null && ok "bat theme cache rebuilt"
  else
    warn "bat not installed, skipped (run --brew first)"
  fi
  # btop
  fetch "$CATPPUCCIN/btop/main/themes/catppuccin_mocha.theme" "$CONFIG/btop/themes/catppuccin_mocha.theme"
  local btop_conf="$CONFIG/btop/btop.conf"
  if [ -f "$btop_conf" ]; then
    sed -i '' -e 's|^color_theme = .*|color_theme = "catppuccin_mocha"|' \
              -e 's|^theme_background = .*|theme_background = False|' "$btop_conf"
  else
    printf '%s\n' 'color_theme = "catppuccin_mocha"' 'theme_background = False' \
                  'rounded_corners = True' 'vim_keys = True' 'graph_symbol = "braille"' > "$btop_conf"
  fi
  ok "btop → catppuccin_mocha"
  # eza
  fetch "$CATPPUCCIN/eza/main/themes/mocha/catppuccin-mocha-mauve.yml" "$CONFIG/eza/theme.yml"
  # lazygit (only if you don't have a config yet)
  if [ ! -f "$CONFIG/lazygit/config.yml" ]; then
    fetch "$CATPPUCCIN/lazygit/main/themes-mergable/mocha/mauve.yml" "$CONFIG/lazygit/config.yml"
  else
    ok "lazygit config already present, left untouched"
  fi
  # fastfetch
  link fastfetch/config.jsonc "$CONFIG/fastfetch/config.jsonc"
}

step_git() {
  banner "  Git · delta"
  fetch "$CATPPUCCIN/delta/main/catppuccin.gitconfig" "$CONFIG/git/catppuccin.gitconfig"
  link git/delta.gitconfig "$CONFIG/git/delta.gitconfig"
  local inc
  for inc in "~/.config/git/catppuccin.gitconfig" "~/.config/git/delta.gitconfig"; do
    if git config --global --get-all include.path 2>/dev/null | grep -qxF "$inc"; then
      ok "~/.gitconfig already includes $inc"
    else
      git config --global --add include.path "$inc" && ok "~/.gitconfig now includes $inc"
    fi
  done
}

step_ghostty() {
  banner "󰊠  Ghostty terminal"
  link ghostty/config "$CONFIG/ghostty/config"
  local gh="/Applications/Ghostty.app/Contents/MacOS/ghostty"
  if [ -x "$gh" ]; then
    "$gh" +validate-config >/dev/null 2>&1 && ok "config valid" || warn "check: $gh +validate-config"
  else
    warn "Ghostty not installed yet (it is in the Brewfile)"
  fi
}

step_macos() {
  banner "  macOS system preferences"
  bash "$REPO/macos/defaults.sh"
}

usage() {
  logo
  cat <<EOF

${BOLD}Usage:${RESET} ./mac_setup.sh [options]     ${GREY}(no options = everything except --macos)${RESET}

  ${MAUVE}--all${RESET}       brew + zsh + tmux + vim + nano + themes + git + ghostty
  ${MAUVE}--brew${RESET}      Homebrew + every package/app in the Brewfile
  ${MAUVE}--zsh${RESET}       Oh My Zsh, plugins, Starship prompt, aliases & functions
  ${MAUVE}--tmux${RESET}      tmux config, status bar scripts, TPM plugins
  ${MAUVE}--vim${RESET}       .vimrc + plugins
  ${MAUVE}--nano${RESET}      nanorc: colours, line numbers, mouse, Mac-style shortcuts
  ${MAUVE}--themes${RESET}    Catppuccin for bat, btop, eza, lazygit + fastfetch
  ${MAUVE}--git${RESET}       delta as git pager (+ sane git defaults)
  ${MAUVE}--ghostty${RESET}   Ghostty terminal config
  ${MAUVE}--macos${RESET}     Finder/Dock/keyboard/screenshot tweaks (macos/defaults.sh)
  ${MAUVE}-h, --help${RESET}  this help
EOF
}

# ── Main ────────────────────────────────────────────────────────────────────
if [ "$(uname -s)" != "Darwin" ]; then
  fail "this setup is for macOS only"; exit 1
fi

STEPS=""
[ $# -eq 0 ] && STEPS="brew zsh tmux vim nano themes git ghostty"
for arg in "$@"; do
  case "$arg" in
    --all)    STEPS="$STEPS brew zsh tmux vim nano themes git ghostty" ;;
    --brew|--zsh|--tmux|--vim|--nano|--themes|--git|--ghostty|--macos) STEPS="$STEPS ${arg#--}" ;;
    -h|--help) usage; exit 0 ;;
    *) fail "unknown option: $arg"; usage; exit 1 ;;
  esac
done

logo
# run steps in a fixed order, each at most once
for s in brew zsh tmux vim nano themes git ghostty macos; do
  case " $STEPS " in *" $s "*) "step_$s" ;; esac
done

banner "✨ All done"
[ -d "$BACKUP" ] && info "previous files saved in ${BACKUP/#$HOME/~}"
info "open a new terminal (Ghostty recommended) or run:  exec zsh"
info "tmux: prefix is Ctrl-z · Ctrl-z ? shows every key binding"
