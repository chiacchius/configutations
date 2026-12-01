#!/usr/bin/env bash
# ╭──────────────────────────────────────────────────────────────────────────╮
# │  linux_setup.sh · dotfiles for Linux (Ubuntu/Debian · Fedora)            │
# │  Oh My Zsh · Starship · tmux · vim · nano · Ghostty · Catppuccin Mocha   │
# │                                                                          │
# │  Same setup as the macOS one (../mac_setup.sh):                          │
# │  • base packages from apt / dnf                                          │
# │  • modern CLI tools (starship, eza, bat, fd, fzf, delta …) as official   │
# │    GitHub release binaries in ~/.local/bin → same versions as on the Mac │
# │  • config files SYMLINKED from this folder; anything already in place is │
# │    moved to ~/.dotfiles_backup/<date>                                    │
# ╰──────────────────────────────────────────────────────────────────────────╯

set -o pipefail

REPO="$(cd "$(dirname "$0")" && pwd -P)"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
CATPPUCCIN="https://raw.githubusercontent.com/catppuccin"
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
export PATH="$BIN:$PATH"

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

   ╻  ╻┏┓╻╻ ╻╻ ╻   ┏━╸┏━┓┏┓╻┏━╸
   ┃  ┃┃┗┫┃ ┃┏╋┛   ┃  ┃ ┃┃┗┫┣╸
   ┗━╸╹╹ ╹┗━┛╹ ╹   ┗━╸┗━┛╹ ╹╹
EOF
  printf '%s   %sdotfiles for Linux · Catppuccin Mocha%s\n' "$RESET" "$GREY" "$RESET"
  printf '   '
  for c in "$RED" "$PEACH" "$YELLOW" "$GREEN" "$TEAL" "$BLUE" "$MAUVE" "$PINK"; do printf '%s██%s' "$c" "$RESET"; done
  printf '\n'
}

# ── System detection ────────────────────────────────────────────────────────
OS_ID="" OS_LIKE="" OS_NAME="Linux"
if [ -r /etc/os-release ]; then
  . /etc/os-release
  OS_ID="$ID" OS_LIKE="${ID_LIKE:-}" OS_NAME="${PRETTY_NAME:-$NAME}"
fi
if has apt-get; then PKG=apt
elif has dnf; then PKG=dnf
else PKG=""
fi
IS_WSL=false
grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null && IS_WSL=true

case "$(uname -m)" in
  x86_64|amd64)  A=x86_64  G=x86_64 D=amd64   F=amd64 ;;
  aarch64|arm64) A=aarch64 G=arm64  D=aarch64 F=arm64 ;;
  *)             A="" ;;
esac

SUDO=""
[ "$(id -u)" -ne 0 ] && SUDO="sudo"

# ── Helpers ─────────────────────────────────────────────────────────────────
# link <folder-relative source> <absolute destination>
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

# install the packages that exist in this distro's repositories, warn about the rest
pkg_install() {
  local p want="" missing=""
  for p in "$@"; do
    case "$PKG" in
      apt) apt-cache show "$p" >/dev/null 2>&1 && want="$want $p" || missing="$missing $p" ;;
      dnf) dnf -q info "$p" >/dev/null 2>&1 && want="$want $p" || missing="$missing $p" ;;
    esac
  done
  [ -n "$missing" ] && warn "not in the repositories, skipped:$missing"
  [ -z "$want" ] && return 0
  info "installing:$want"
  case "$PKG" in
    apt) $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq $want >/dev/null ;;
    dnf) $SUDO dnf install -y -q $want >/dev/null ;;
  esac && ok "packages installed"
}

# latest release tag of a GitHub repo, read from the /releases/latest redirect
# (no API call → no 60-requests-per-hour limit)
latest_tag() {
  curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" 2>/dev/null |
    sed -n 's#.*/releases/tag/##p'
}

# gh_install <owner/repo> <asset template[|fallback template]> <binary> [more binaries …]
#   template placeholders: {TAG} tag · {V} tag without "v" · {A} x86_64|aarch64
#                          {G} x86_64|arm64 · {D} amd64|aarch64 · {F} amd64|arm64
#   static musl builds are listed first: they run on any glibc (Ubuntu 22.04, Debian 12 …)
gh_install() {
  local repo="$1" templates="$2" tag="" tpl asset url tmp b f got=""; shift 2
  case "$templates" in
    *'{TAG}'*|*'{V}'*)
      tag=$(latest_tag "$repo")
      [ -n "$tag" ] || { fail "$repo: cannot find the latest release"; return 1; } ;;
  esac
  tmp=$(mktemp -d)
  local IFS_OLD=$IFS; IFS='|'
  for tpl in $templates; do
    IFS=$IFS_OLD
    asset=${tpl//\{TAG\}/$tag}; asset=${asset//\{V\}/${tag#v}}
    asset=${asset//\{A\}/$A};     asset=${asset//\{G\}/$G}
    asset=${asset//\{D\}/$D};     asset=${asset//\{F\}/$F}
    if [ -n "$tag" ]; then url="https://github.com/$repo/releases/download/$tag/$asset"
    else url="https://github.com/$repo/releases/latest/download/$asset"
    fi
    if curl -fsSL --retry 3 --retry-delay 2 "$url" -o "$tmp/pkg.tar.gz" 2>/dev/null &&
       tar -xzf "$tmp/pkg.tar.gz" -C "$tmp" 2>/dev/null; then got=$asset; break; fi
  done
  IFS=$IFS_OLD
  [ -n "$got" ] || { fail "$repo: download failed"; rm -rf "$tmp"; return 1; }
  mkdir -p "$BIN"
  for b in "$@"; do
    # executables only: some archives also ship a completion script with the same name
    f=$(find "$tmp" -type f -name "$b" -perm -u+x | head -1)
    if [ -z "$f" ]; then warn "$b not found in $got"; continue; fi
    install -m 755 "$f" "$BIN/$b"
    if ! "$BIN/$b" --version >/dev/null 2>&1 && ! "$BIN/$b" --help >/dev/null 2>&1; then
      rm -f "$BIN/$b"; warn "$b does not run on this system (glibc too old?): skipped"
    fi
  done
  rm -rf "$tmp"
  ok "$repo ${tag:-latest} → ~/.local/bin"
}

# ── Steps ───────────────────────────────────────────────────────────────────
step_pkgs() {
  banner "󰏗  Base packages ($PKG · $OS_NAME)"
  [ -n "$PKG" ] || { fail "neither apt nor dnf found: install zsh git curl tmux vim nano btop ripgrep by hand"; return 1; }
  case "$PKG" in
    apt)
      $SUDO env DEBIAN_FRONTEND=noninteractive apt-get update -qq >/dev/null && ok "apt index updated"
      pkg_install zsh git curl wget ca-certificates unzip tar xz-utils gzip file less man-db \
        tmux vim nano btop ripgrep jq tree fontconfig xclip wl-clipboard bsdextrautils \
        iproute2 procps lsof upower locales python3 python3-pip python3-venv \
        virtualenvwrapper command-not-found
      ;;
    dnf)
      pkg_install zsh git curl wget ca-certificates unzip tar xz gzip file less man-db \
        wget2-wget tmux vim-enhanced nano btop ripgrep jq tree fontconfig xclip wl-clipboard \
        iproute procps-ng lsof upower util-linux-user findutils python3 python3-pip \
        python3-virtualenvwrapper PackageKit-command-not-found
      ;;
  esac
}

step_tools() {
  banner "  CLI tools (GitHub releases → ~/.local/bin)"
  [ -n "$A" ] || { fail "unsupported CPU $(uname -m): only x86_64 and aarch64"; return 1; }
  gh_install starship/starship       "starship-{A}-unknown-linux-musl.tar.gz"                                              starship
  gh_install ajeetdsouza/zoxide      "zoxide-{V}-{A}-unknown-linux-musl.tar.gz"                                            zoxide
  gh_install junegunn/fzf            "fzf-{V}-linux_{F}.tar.gz"                                                            fzf
  gh_install eza-community/eza       "eza_{A}-unknown-linux-musl.tar.gz|eza_{A}-unknown-linux-gnu.tar.gz"                 eza
  gh_install sharkdp/bat             "bat-{TAG}-{A}-unknown-linux-musl.tar.gz|bat-{TAG}-{A}-unknown-linux-gnu.tar.gz"     bat
  gh_install sharkdp/fd              "fd-{TAG}-{A}-unknown-linux-musl.tar.gz|fd-{TAG}-{A}-unknown-linux-gnu.tar.gz"       fd
  gh_install sharkdp/vivid           "vivid-{TAG}-{A}-unknown-linux-musl.tar.gz|vivid-{TAG}-{A}-unknown-linux-gnu.tar.gz" vivid
  gh_install dandavison/delta        "delta-{TAG}-{A}-unknown-linux-musl.tar.gz|delta-{TAG}-{A}-unknown-linux-gnu.tar.gz" delta
  gh_install bootandy/dust           "dust-{TAG}-{A}-unknown-linux-musl.tar.gz|dust-{TAG}-{A}-unknown-linux-gnu.tar.gz"   dust
  gh_install muesli/duf              "duf_{V}_linux_{G}.tar.gz"                                                            duf
  gh_install jesseduffield/lazygit   "lazygit_{V}_linux_{G}.tar.gz"                                                        lazygit
  gh_install charmbracelet/glow      "glow_{V}_Linux_{G}.tar.gz"                                                           glow
  gh_install tldr-pages/tlrc         "tlrc-{TAG}-{A}-unknown-linux-musl.tar.gz|tlrc-{TAG}-{A}-unknown-linux-gnu.tar.gz"   tldr
  gh_install fastfetch-cli/fastfetch "fastfetch-linux-{D}.tar.gz"                                                          fastfetch
  gh_install astral-sh/uv            "uv-{A}-unknown-linux-musl.tar.gz|uv-{A}-unknown-linux-gnu.tar.gz"                   uv uvx
  # our helper scripts
  link bin/disk-free "$BIN/disk-free"
  link bin/net-ip    "$BIN/net-ip"
  link bin/bigfiles  "$BIN/bigfiles"
}

step_fonts() {
  banner "  FiraCode Nerd Font"
  if $IS_WSL; then
    warn "WSL: install the font on Windows and select it in Windows Terminal"; return
  fi
  local dir="$HOME/.local/share/fonts/FiraCodeNerdFont" tmp
  if ls "$dir"/FiraCodeNerdFont-Regular.ttf >/dev/null 2>&1; then
    ok "already installed"
  else
    tmp=$(mktemp -d)
    curl -fsSL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.zip -o "$tmp/f.zip" &&
      mkdir -p "$dir" && unzip -oq "$tmp/f.zip" '*.ttf' -d "$dir" && ok "installed in ${dir/#$HOME/~}" ||
      fail "font download failed"
    rm -rf "$tmp"
  fi
  has fc-cache && fc-cache -f "$dir" >/dev/null 2>&1 && ok "font cache refreshed"
  info "select \"FiraCode Nerd Font\" in your terminal's profile (Ghostty uses it already)"
}

step_zsh() {
  banner "  Zsh · Oh My Zsh · plugins · Starship"
  has zsh || { fail "zsh missing: run --pkgs first"; return 1; }
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "installing Oh My Zsh…"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
      "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended >/dev/null 2>&1
    ok "Oh My Zsh installed"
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
  link zsh/.zshrc             "$HOME/.zshrc"
  link zsh/aliases.zsh        "$CONFIG/zsh/aliases.zsh"
  link zsh/functions.zsh      "$CONFIG/zsh/functions.zsh"
  link starship/starship.toml "$CONFIG/starship.toml"

  if [ ! -f "$HOME/.zshrc.local" ]; then
    printf '%s\n' "# Machine-specific settings & secrets (not in git). Sourced by ~/.zshrc." \
                  "# export NO_FETCH=1        # disable the fastfetch greeting" > "$HOME/.zshrc.local"
    ok "created ~/.zshrc.local for private settings"
  fi
  local zsh_path current
  zsh_path=$(command -v zsh)
  current=$(getent passwd "$USER" 2>/dev/null | cut -d: -f7)
  if [ "$current" = "$zsh_path" ] || [ "$current" = "/bin/zsh" ] || [ "$current" = "/usr/bin/zsh" ]; then
    ok "default shell is already zsh"
  elif $SUDO chsh -s "$zsh_path" "$USER" 2>/dev/null; then
    ok "default shell → $zsh_path (log out and back in)"
  else
    warn "could not change the shell: run  chsh -s $zsh_path"
  fi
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

step_vim() {
  banner "  Vim · vim-plug · Catppuccin"
  link vim/.vimrc "$HOME/.vimrc"
  mkdir -p "$HOME/.vim/undodir"
  fetch https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim "$HOME/.vim/autoload/plug.vim"
  if has vim; then
    vim -E -s -u "$HOME/.vimrc" +PlugInstall +PlugClean! +qall >/dev/null 2>&1
    ok "vim plugins installed"
  fi
  has vim && ! vim --version | grep -q '+clipboard' &&
    info "this vim has no system clipboard: install vim-gtk3 (Debian/Ubuntu) or vim-X11 (Fedora) if you need it"
}

step_nano() {
  banner "󰲶  nano · Catppuccin · syntax highlighting"
  has nano || { warn "nano not installed (run --pkgs)"; }
  local ver major dst="$CONFIG/nano/nanorc"
  ver=$(nano --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1)
  major=${ver%%.*}
  if [ -n "$major" ] && [ "$major" -lt 7 ]; then
    # nano < 7 has no #rgb colours: write a copy with the terminal's base colours
    [ -L "$dst" ] && rm -f "$dst"
    mkdir -p "$(dirname "$dst")"
    sed -E -e '/^set showcursor/d' \
      -e 's/#223/black/g; s/#334/black/g; s/#445/blue/g; s/#caf/magenta/g; s/#f8a/red/g' \
      -e 's/#aea/green/g; s/#feb/yellow/g; s/#cdf/white/g; s/#678/lightblack/g; s/#bbf/lightblue/g' \
      "$REPO/nano/nanorc" > "$dst"
    ok "nano $ver: wrote a copy with base colours to ${dst/#$HOME/~} (re-run after editing nano/nanorc)"
  else
    link nano/nanorc "$dst"
  fi
  [ -f "$HOME/.nanorc" ] && [ ! -L "$HOME/.nanorc" ] &&
    warn "~/.nanorc exists and takes precedence over ~/.config/nano/nanorc"
  return 0
}

step_themes() {
  banner "󰏘  Catppuccin themes: bat · btop · eza · lazygit · fastfetch"
  if has bat; then
    local bat_dir; bat_dir="$(bat --config-dir)"
    fetch "$CATPPUCCIN/bat/main/themes/Catppuccin%20Mocha.tmTheme" "$bat_dir/themes/Catppuccin Mocha.tmTheme"
    link bat/config "$bat_dir/config"
    bat cache --build >/dev/null && ok "bat theme cache rebuilt"
  else
    warn "bat not installed, skipped (run --tools first)"
  fi
  fetch "$CATPPUCCIN/btop/main/themes/catppuccin_mocha.theme" "$CONFIG/btop/themes/catppuccin_mocha.theme"
  local btop_conf="$CONFIG/btop/btop.conf"
  if [ -f "$btop_conf" ]; then
    sed -i -e 's|^color_theme = .*|color_theme = "catppuccin_mocha"|' \
           -e 's|^theme_background = .*|theme_background = False|' "$btop_conf"
  else
    printf '%s\n' 'color_theme = "catppuccin_mocha"' 'theme_background = False' \
                  'rounded_corners = True' 'vim_keys = True' 'graph_symbol = "braille"' > "$btop_conf"
  fi
  ok "btop → catppuccin_mocha"
  fetch "$CATPPUCCIN/eza/main/themes/mocha/catppuccin-mocha-mauve.yml" "$CONFIG/eza/theme.yml"
  if [ ! -f "$CONFIG/lazygit/config.yml" ]; then
    fetch "$CATPPUCCIN/lazygit/main/themes-mergable/mocha/mauve.yml" "$CONFIG/lazygit/config.yml"
  else
    ok "lazygit config already present, left untouched"
  fi
  link fastfetch/config.jsonc "$CONFIG/fastfetch/config.jsonc"
}

step_git() {
  banner "  Git · delta"
  has git || { fail "git missing: run --pkgs first"; return 1; }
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
  if has ghostty; then
    ghostty +validate-config >/dev/null 2>&1 && ok "config valid" || warn "check: ghostty +validate-config"
  else
    info "Ghostty not installed: packages for every distro → https://ghostty.org/docs/install/binary"
  fi
}

step_docker() {
  banner "  Docker Engine + Compose"
  if has docker; then ok "docker already installed ($(docker --version 2>/dev/null | cut -d, -f1))"; return; fi
  if $IS_WSL; then warn "WSL: use Docker Desktop for Windows with WSL integration"; return; fi
  case "$PKG" in
    apt)
      local distro="$OS_ID" codename
      case " $OS_ID $OS_LIKE " in
        *" ubuntu "*) distro=ubuntu; codename="${UBUNTU_CODENAME:-$VERSION_CODENAME}" ;;
        *" debian "*) distro=debian; codename="${DEBIAN_CODENAME:-$VERSION_CODENAME}" ;;
        *) fail "unsupported apt distro: $OS_ID"; return 1 ;;
      esac
      [ "$OS_ID" = debian ] && codename="$VERSION_CODENAME"
      $SUDO install -m 0755 -d /etc/apt/keyrings
      curl -fsSL "https://download.docker.com/linux/$distro/gpg" | $SUDO tee /etc/apt/keyrings/docker.asc >/dev/null
      $SUDO chmod a+r /etc/apt/keyrings/docker.asc
      echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/$distro $codename stable" |
        $SUDO tee /etc/apt/sources.list.d/docker.list >/dev/null
      $SUDO apt-get update -qq >/dev/null
      $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
        docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin >/dev/null ;;
    dnf)
      $SUDO dnf install -y -q dnf-plugins-core >/dev/null
      $SUDO dnf config-manager addrepo --from-repofile=https://download.docker.com/linux/fedora/docker-ce.repo 2>/dev/null ||
        $SUDO dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo
      $SUDO dnf install -y -q docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin >/dev/null ;;
    *) fail "neither apt nor dnf found"; return 1 ;;
  esac || { fail "docker installation failed"; return 1; }
  has systemctl && $SUDO systemctl enable --now docker >/dev/null 2>&1
  $SUDO usermod -aG docker "$USER" && ok "docker installed · you are in the docker group (log out and back in)"
}

usage() {
  logo
  cat <<EOF

${BOLD}Usage:${RESET} ./linux_setup.sh [options]     ${GREY}(no options = everything)${RESET}

  ${MAUVE}--all${RESET}       everything below
  ${MAUVE}--pkgs${RESET}      base packages with apt/dnf (zsh, tmux, vim, nano, btop, ripgrep …)
  ${MAUVE}--tools${RESET}     starship eza bat fd fzf zoxide delta lazygit dust duf vivid glow tldr fastfetch uv
  ${MAUVE}--fonts${RESET}     FiraCode Nerd Font in ~/.local/share/fonts
  ${MAUVE}--zsh${RESET}       Oh My Zsh, plugins, Starship prompt, aliases & functions
  ${MAUVE}--tmux${RESET}      tmux config, status bar scripts, TPM plugins
  ${MAUVE}--vim${RESET}       .vimrc + plugins
  ${MAUVE}--nano${RESET}      nanorc: colours, line numbers, mouse, Mac-style shortcuts
  ${MAUVE}--themes${RESET}    Catppuccin for bat, btop, eza, lazygit + fastfetch
  ${MAUVE}--git${RESET}       delta as git pager (+ sane git defaults)
  ${MAUVE}--ghostty${RESET}   Ghostty terminal config
  ${MAUVE}--docker${RESET}    Docker Engine + Compose from docker.com (skipped if docker exists)
  ${MAUVE}-h, --help${RESET}  this help
EOF
}

# ── Main ────────────────────────────────────────────────────────────────────
ALL="pkgs tools fonts zsh tmux vim nano themes git ghostty docker"
STEPS=""
[ $# -eq 0 ] && STEPS="$ALL"
for arg in "$@"; do
  case "$arg" in
    --all) STEPS="$STEPS $ALL" ;;
    --pkgs|--tools|--fonts|--zsh|--tmux|--vim|--nano|--themes|--git|--ghostty|--docker) STEPS="$STEPS ${arg#--}" ;;
    -h|--help) usage; exit 0 ;;
    *) fail "unknown option: $arg"; usage; exit 1 ;;
  esac
done

if [ "$(uname -s)" != "Linux" ]; then
  fail "this setup is for Linux (on macOS use ../mac_setup.sh)"; exit 1
fi

logo
info "$OS_NAME · $(uname -m) · ${PKG:-no package manager}$($IS_WSL && echo ' · WSL')"
case " $STEPS " in *" pkgs "*|*" docker "*|*" zsh "*)
  [ -n "$SUDO" ] && { $SUDO -v || { fail "sudo is needed for packages / shell change"; exit 1; }; } ;;
esac

for s in $ALL; do
  case " $STEPS " in *" $s "*) "step_$s" ;; esac
done

banner "✨ All done"
[ -d "$BACKUP" ] && info "previous files saved in ${BACKUP/#$HOME/~}"
info "open a new terminal (or run:  exec zsh)"
info "tmux: prefix is Ctrl-z · Ctrl-z ? shows every key binding"
