# ╭──────────────────────────────────────────────────────────────╮
# │  aliases.zsh  ·  sourced by ~/.zshrc                         │
# ╰──────────────────────────────────────────────────────────────╯

# ── Listing (eza: icons, git status, colours) ──────────────────────
if (( $+commands[eza] )); then
  alias ls='eza --icons=always --group-directories-first'
  alias l='eza -1 --icons=always --group-directories-first'
  alias ll='eza -lh --icons=always --group-directories-first --git --time-style=relative'
  alias la='eza -lagh --icons=always --group-directories-first --git --time-style=long-iso'
  alias lt='eza --tree --level=2 --icons=always --group-directories-first --git-ignore'
  alias ltt='eza --tree --level=4 --icons=always --group-directories-first --git-ignore'
  alias lS='eza -lh --icons=always --sort=size --reverse'      # biggest first
  alias lm='eza -lh --icons=always --sort=modified --reverse'  # newest first
fi

# ── Better defaults ────────────────────────────────────────────────
(( $+commands[bat]   )) && alias cat='bat --paging=never'
(( $+commands[dust]  )) && alias du='dust'
(( $+commands[duf]   )) && alias df='duf'
alias disk='disk-free'                                       # 󰋊 117 GB · 24%
(( $+commands[btop]  )) && alias top='btop' && alias htop='btop'
(( $+commands[tldr]  )) && alias help='tldr'
alias grep='grep --color=auto'
alias diff='diff --color=auto'
alias mkdir='mkdir -pv'
alias cp='cp -iv'
alias mv='mv -iv'
alias wget='wget -c'

# ── Navigation ─────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias dl='cd ~/Downloads'
alias dt='cd ~/Desktop'
alias pw='cd ~/Desktop/personal_work'

# ── Git / tools ────────────────────────────────────────────────────
alias lg='lazygit'
alias gtree='git log --graph --pretty=format:"%C(#f38ba8)%h%C(reset) %C(#a6e3a1)(%cr)%C(reset) %C(#cdd6f4)%s%C(reset) %C(#89b4fa)<%an>%C(#f9e2af)%d%C(reset)" --abbrev-commit'
alias gundo='git reset --soft HEAD~1'
alias svenv='sudo $(which python3)'
alias py='python3'
alias venv='python3 -m venv .venv && source .venv/bin/activate'
alias activate='source .venv/bin/activate'

# ── Config shortcuts ───────────────────────────────────────────────
alias zshconfig='${EDITOR:-vim} ~/.zshrc'
alias aliases='${EDITOR:-vim} $ZSH_CONFIG_DIR/aliases.zsh'
alias nanoconfig='${EDITOR:-vim} ~/.config/nano/nanorc'
alias tmuxconfig='${EDITOR:-vim} ~/.tmux.conf'
alias starconfig='${EDITOR:-vim} ~/.config/starship.toml'
alias reload='exec zsh'

# ── macOS ──────────────────────────────────────────────────────────
alias brewup='brew update && brew upgrade && brew cleanup --prune=all && brew doctor'
alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder && echo "DNS cache flushed"'
alias showfiles='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
alias hidefiles='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
alias lock='pmset displaysleepnow'
alias afk='open -a ScreenSaverEngine'
alias battery='pmset -g batt'
alias o='open .'

# ── Network ────────────────────────────────────────────────────────
alias myip='curl -s https://ifconfig.me && echo'
alias localip='net-ip'                                        # VPN IP if a VPN is up
alias ports='sudo lsof -iTCP -sTCP:LISTEN -n -P'
alias speed='speedtest'

# ── Misc ───────────────────────────────────────────────────────────
alias path='print -l $path'
alias now='date +"%Y-%m-%d %H:%M:%S"'
alias week='date +%V'
alias c='clear'
alias h='history 1 | tail -50'
alias fetch='fastfetch'

# ── OrbStack (docker, compose, Linux machines) ─────────────────────
if (( $+commands[orb] )); then
  alias ostart='orb start'
  alias ostop='orb stop'
  alias ostatus='orb status'
  alias omachines='orb list'
fi
if (( $+commands[docker] )); then
  alias dps='docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
  alias dpsa='docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"'
  alias dimg='docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}\t{{.CreatedSince}}"'
  alias dprune='docker system prune -af --volumes'
  alias dlogs='docker logs -f --tail 200'
  alias dsh='f() { docker exec -it "$1" sh -c "command -v bash >/dev/null && exec bash || exec sh"; }; f'
fi
