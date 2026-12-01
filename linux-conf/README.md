# linux-conf · dotfiles per Linux

La stessa configurazione del Mac (cartella principale del repo), adattata a Linux: stessa palette **Catppuccin Mocha**, stesso prompt, stessi alias, stesso tmux, vim e nano.

```text
╭─  matteo  ~/progetti 󰋊 152 GB · 64%  12:55                 main ●1 ✚2   3.12 (.venv)  192.168.1.20
╰─ ❯
```

Distribuzioni supportate: **Ubuntu 22.04+**, **Debian 12+** (e derivate: Mint, Pop!_OS…) e **Fedora 40+**, su **x86_64** e **ARM64**. Funziona anche in **WSL**.

## Installazione

```bash
git clone <repo> ~/dotfiles
cd ~/dotfiles/linux-conf
./linux_setup.sh          # tutto
```

Serve `sudo` per i pacchetti e per cambiare la shell. I file di configurazione sono **symlink** verso questa cartella, quindi una modifica qui ha effetto subito. Se in quella posizione c'è già un file, lo script lo sposta prima in `~/.dotfiles_backup/<data>/`. Puoi rilanciare lo script quante volte vuoi, anche solo per aggiornare gli strumenti (`--tools`).

| Opzione     | Cosa fa |
|-------------|---------|
| `--pkgs`    | pacchetti base con apt/dnf: zsh, git, tmux, vim, nano, btop, ripgrep, jq, xclip/wl-clipboard … |
| `--tools`   | starship, eza, bat, fd, fzf, zoxide, delta, lazygit, dust, duf, vivid, glow, tldr, fastfetch, uv in `~/.local/bin` |
| `--fonts`   | FiraCode Nerd Font in `~/.local/share/fonts` (saltato in WSL) |
| `--zsh`     | Oh My Zsh, plugin, Starship, alias e funzioni, shell predefinita → zsh |
| `--tmux`    | `.tmux.conf`, script della status bar, plugin (resurrect + continuum) |
| `--vim`     | `.vimrc` + plugin |
| `--nano`    | `nanorc` con colori, numeri di riga, mouse e scorciatoie da Mac |
| `--themes`  | Catppuccin per bat, btop, eza, lazygit + fastfetch |
| `--git`     | delta come pager di git (in un include, il tuo `~/.gitconfig` resta tuo) |
| `--ghostty` | configurazione di Ghostty (il terminale va installato a parte: [ghostty.org](https://ghostty.org/docs/install/binary)) |
| `--docker`  | Docker Engine + Compose dal repository ufficiale (saltato se `docker` c'è già) |

## Differenze rispetto al Mac

| | macOS | Linux |
|---|---|---|
| Strumenti CLI | Homebrew | binari ufficiali dalle release GitHub, versioni statiche *musl* quando esistono (girano anche con glibc vecchie) |
| Docker | OrbStack | Docker Engine (`--docker`) |
| Spazio libero nel prompt | come Finder (incluso lo spazio eliminabile) | spazio disponibile su `/`, come `df -h` |
| IP / VPN | interfacce `utun` | `tun`, `wg`, `tailscale0`, `ppp`, `nordlynx` … (le interfacce Docker e bridge sono ignorate) |
| `bigfiles` | volume dati APFS | tutti i filesystem locali montati (`/`, `/home`, `/data` …) |
| Appunti | `pbcopy` | alias `pbcopy`/`pbpaste` su wl-copy (Wayland), xclip (X11) o clip.exe (WSL); in tmux anche OSC 52 via SSH |
| Alias di sistema | `brewup`, `flushdns`, `showfiles` … | `sysup` (apt/dnf upgrade), `flushdns` (resolvectl), `services`, `errors` (journalctl), `ports` (ss), `open`/`o` (xdg-open) |
| Logo nel prompt e in fastfetch | mela | logo della distribuzione |
| nano | Homebrew nano 9 | nano della distribuzione; con nano 6 (Ubuntu 22.04) i colori `#rgb` diventano i colori base del terminale |
| Ghostty | scorciatoie con `⌘` | scorciatoie con `Ctrl+Shift` |
| Preferenze di sistema (`--macos`) | Finder, Dock, tastiera | non previste |

## Dopo l'installazione
- **Esci e rientra** (o riavvia), così zsh diventa la shell predefinita, poi apri un nuovo terminale.
- Nel terminale imposta il font **FiraCode Nerd Font**, altrimenti le icone non si vedono (Ghostty lo usa già).
- Prova `palette` e `truecolor` per controllare i colori, `bigfiles` per i file più pesanti, `fetch` per il riepilogo di sistema.
- vim usa gli appunti di sistema solo se è compilato con `+clipboard`: su Debian/Ubuntu installa `vim-gtk3`, su Fedora `vim-X11`.
- Impostazioni private o specifiche della macchina: `~/.zshrc.local` (non è nel repo). Per non far partire fastfetch all'apertura: `export NO_FETCH=1`.
