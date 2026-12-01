# ╭──────────────────────────────────────────────────────────────╮
# │  functions.zsh  ·  sourced by ~/.zshrc                       │
# ╰──────────────────────────────────────────────────────────────╯

# mkdir + cd in one go
mkcd() { mkdir -p -- "$1" && cd -- "$1" }

# cd into a directory picked with fzf (with tree preview)
fcd() {
  local dir
  dir=$(fd --type d --hidden --follow --exclude .git . "${1:-.}" 2>/dev/null |
        fzf --border-label=' cd ' --preview 'eza --tree --level=2 --color=always --icons=always {}') &&
    cd -- "$dir"
}

# open a file picked with fzf in $EDITOR
fe() {
  local -a files
  files=("${(@f)$(fzf --multi --border-label=' edit ' \
            --preview 'bat --color=always --style=numbers --line-range=:300 {}')}")
  [[ -n "$files" ]] && ${EDITOR:-vim} -- "${files[@]}"
}

# live ripgrep → fzf → open the match at the right line
frg() {
  local hit
  hit=$(rg --color=always --line-number --no-heading --smart-case "${*:-}" |
        fzf --ansi --delimiter : --border-label=' ripgrep ' \
            --preview 'bat --color=always --highlight-line {2} {1}' \
            --preview-window 'up,60%,border-bottom,+{2}+3/3') || return
  ${EDITOR:-vim} "+${${hit#*:}%%:*}" "${hit%%:*}"
}

# kill processes picked with fzf
fkill() {
  local pids
  pids=$(ps -eo pid,user,%cpu,%mem,comm | sed 1d |
         fzf --multi --border-label=' kill ' --header='TAB to select, ENTER to kill' |
         awk '{print $1}')
  [[ -n "$pids" ]] && echo "$pids" | xargs kill -"${1:-15}" && echo "killed: ${pids//$'\n'/ }"
}

# checkout a git branch with fzf (local + remote)
fbr() {
  local branch
  branch=$(git branch --all --sort=-committerdate --color=always | grep -v HEAD |
           fzf --ansi --border-label=' branches ' \
               --preview 'git log --oneline --graph --color=always -20 $(sed "s/^[* ]*//" <<< {})' |
           sed 's/^[* ]*//; s#remotes/[^/]*/##') && git switch "$branch"
}

# who is listening on a port?   port 8080
port() { sudo ss -ltnup "( sport = :${1:?usage: port <number>} )" }

# weather in the terminal        weather [city]
weather() { curl -s "https://wttr.in/${1:-Rome}?lang=it&F" }

# quick cheat sheet               cheat tar
cheat() { curl -s "https://cheat.sh/${1:?usage: cheat <command>}" }

# timestamped backup copy         bak file.conf → file.conf.20261110-1530.bak
bak() { cp -iv -- "$1" "$1.$(date +%Y%m%d-%H%M).bak" }

# open a file with its default app (like Quick Look / open on macOS)
ql() { xdg-open "$@" &>/dev/null & disown }

# show the Catppuccin Mocha palette used across this setup
palette() {
  local -a names=(rosewater flamingo pink mauve red maroon peach yellow
                  green teal sky sapphire blue lavender text overlay0 surface0 base)
  local -a hexes=(f5e0dc f2cdcd f5c2e7 cba6f7 f38ba8 eba0ac fab387 f9e2af
                  a6e3a1 94e2d5 89dceb 74c7ec 89b4fa b4befe cdd6f4 6c7086 313244 1e1e2e)
  local i r g b
  for i in {1..${#names}}; do
    r=$((16#${hexes[i][1,2]})) g=$((16#${hexes[i][3,4]})) b=$((16#${hexes[i][5,6]}))
    printf '\e[48;2;%d;%d;%dm      \e[0m \e[38;2;%d;%d;%dm%-10s\e[0m #%s\n' \
      $r $g $b $r $g $b "${names[i]}" "${hexes[i]}"
  done
}

# 24-bit colour test (a smooth rainbow means truecolor works)
truecolor() {
  local i r g b
  for i in {0..76}; do
    r=$((255 - i * 255 / 76)); g=$((i * 510 / 76)); b=$((i * 255 / 76))
    (( g > 255 )) && g=$((510 - g))
    printf '\e[48;2;%d;%d;%dm \e[0m' $r $g $b
  done
  printf '\n'
}
