# mac-conf · dotfiles per macOS

Il mio setup del terminale su macOS, con un'unica palette, **Catppuccin Mocha**, usata ovunque:
prompt, tmux, vim, bat, btop, eza, fzf, git diff e Ghostty.

```text
╭─  matteo  …/mac-conf 󰋊 156 GB · 32%  12:55                 main ●1 ✚2   3.14 (.venv)  192.168.50.164
╰─ ❯
```

> **Linux?** La stessa configurazione per Ubuntu, Debian e Fedora è in [`linux-conf/`](linux-conf/README.md): `cd linux-conf && ./linux_setup.sh`.

## Installazione

```bash
git clone <repo> ~/Desktop/personal_work/configurations/mac-conf
cd ~/Desktop/personal_work/configurations/mac-conf
./mac_setup.sh            # tutto tranne le preferenze di sistema
./mac_setup.sh --macos    # (opzionale) Finder, Dock, tastiera, screenshot
```

I file di configurazione sono **symlink** verso questo repo, quindi una modifica qui ha effetto subito.
Se in quella posizione c'è già un file, lo script lo sposta prima in `~/.dotfiles_backup/<data>/`.
Puoi rilanciare lo script quante volte vuoi: i passaggi già fatti vengono saltati e i plugin vengono aggiornati.

| Opzione     | Cosa fa |
|-------------|---------|
| `--brew`    | Homebrew + tutto il [Brewfile](Brewfile) (CLI, Ghostty, OrbStack, Nerd Font) |
| `--zsh`     | Oh My Zsh, plugin, Starship, alias e funzioni, `~/.zshrc.local` |
| `--tmux`    | `.tmux.conf`, script per la status bar, TPM + resurrect/continuum |
| `--vim`     | `.vimrc` + plugin (vim-plug) |
| `--nano`    | `nanorc` con colori, numeri di riga, mouse e scorciatoie da Mac |
| `--themes`  | Catppuccin per bat, btop, eza, lazygit + config di fastfetch |
| `--git`     | delta come pager di git + impostazioni di default sensate (in un include, il tuo `~/.gitconfig` resta tuo) |
| `--ghostty` | configurazione del terminale Ghostty |
| `--macos`   | `defaults write` per Finder, Dock, tastiera, screenshot ([macos/defaults.sh](macos/defaults.sh)) |
| `--all`     | tutto tranne `--macos` (equivale a lanciarlo senza opzioni) |

## Cosa c'è dentro

```
Brewfile                 pacchetti e app
mac_setup.sh             installer (bash 3.2, nessuna dipendenza)
zsh/.zshrc               → ~/.zshrc
zsh/aliases.zsh          → ~/.config/zsh/aliases.zsh
zsh/functions.zsh        → ~/.config/zsh/functions.zsh
starship/starship.toml   → ~/.config/starship.toml
tmux/.tmux.conf          → ~/.tmux.conf
tmux/scripts/            → ~/.config/tmux/scripts (branch git, batteria)
vim/.vimrc               → ~/.vimrc
nano/nanorc              → ~/.config/nano/nanorc
ghostty/config           → ~/.config/ghostty/config
bat/config               → ~/.config/bat/config
fastfetch/config.jsonc   → ~/.config/fastfetch/config.jsonc
git/delta.gitconfig      → ~/.config/git/delta.gitconfig (incluso da ~/.gitconfig)
macos/defaults.sh        preferenze di sistema
```

### Zsh
- **Starship** al posto di p10k, con il colore solo sul testo (niente sfondi). A sinistra: utente, cartella, linguaggi del progetto, contesto Docker/OrbStack, spazio libero, ora e durata dei comandi lenti (con una notifica oltre i 45 secondi). A destra: branch e stato git, versione di Python **solo con un venv attivo**, **IP della macchina** (in blu; se c'è una VPN attiva viene sostituito dall'IP della VPN, in verde con la scritta `vpn`) e codice d'uscita. L'IP si ottiene anche con `net-ip` / `localip`.
- **fzf-tab**: TAB apre un menu fuzzy con anteprime (eza per le cartelle, bat per i file, delta per `git diff`).
- **fzf**: `⌃T` cerca file, `⌃R` cerca nella cronologia, `⌥C` entra in una cartella. **zoxide**: `z proj`, `zi`.
- Autosuggestions (`⌃Space` per accettare), syntax highlighting Catppuccin, history-substring-search su ↑/↓.
- **Spazio libero su disco** in GB e in percentuale (`󰋊 156 GB · 32%`), **lo stesso numero di Finder**: spazio libero + spazio eliminabile (snapshot di Time Machine, cache, file iCloud già caricati), che macOS libera da solo quando serve. Compare nel prompt e nella status bar di tmux (azzurro, arancione sotto il 20%, rosso sotto il 10%). Da terminale: `disk`, `disk-free --real` per lo spazio libero effettivo (come `df`), `disk-free /Volumes/USB` per un altro disco. Il valore resta in cache per 60 s e viene aggiornato in background, quindi il prompt non rallenta.
- Pagine `man` colorate con bat, `LS_COLORS` generati da vivid, saluto con fastfetch solo nelle nuove finestre (disattivabile con `NO_FETCH=1`).
- Ogni sessione mantiene la propria cronologia (`nosharehistory`), ma la scrive subito su disco.
- Le impostazioni private o specifiche di questa macchina vanno in `~/.zshrc.local`, che non è nel repo.

**`bigfiles`**: analizza l'intero disco (circa 15 s) e mostra i 30 file più pesanti con percorso, barra proporzionale, tipo e totale per categoria. Conta lo spazio occupato davvero: per le immagini *sparse* (es. il disco di OrbStack) indica anche la dimensione nominale. Opzioni: `-n 50`, `-m 1G`, `bigfiles ~/Library`; `sudo bigfiles` per includere le cartelle protette.

**Funzioni:** `fcd` · `fe` · `frg <testo>` · `fkill` · `fbr` · `mkcd` · `port 8080` · `weather [città]` · `cheat tar` · `bak file` · `ql file` · `palette` · `truecolor`

**Alias:** `ls/ll/la/lt/lS/lm` (eza con icone e git) · `cat`→bat · `du`→dust · `df`→duf · `top`→btop · `lg` lazygit · `brewup` · `flushdns` · `showfiles/hidefiles` · `ports` · `myip/localip` · `reload`

### OrbStack (al posto di Docker Desktop)
OrbStack fornisce `docker`, `docker compose` e `orb`. `.zshrc` carica `~/.orbstack/shell/init.zsh` e attiva i plugin Oh My Zsh `docker` e `docker-compose`, che generano i completamenti dalla CLI di OrbStack.
Alias: `dps`, `dpsa`, `dimg`, `dlogs`, `dsh <container>`, `dprune`, `ostart/ostop/ostatus/omachines`.

### tmux (prefisso `Ctrl-z`)
| Tasti | Azione |
|---|---|
| `\|` / `-` | split verticale / orizzontale (nella cartella corrente) |
| `⌥ + frecce` | cambia pannello (senza prefisso) |
| `⇧ + ←/→` | finestra precedente / successiva (senza prefisso) |
| `H J K L` | ridimensiona il pannello |
| `g` · `t` · `p` · `f` | popup: lazygit · btop · shell temporanea · cambio sessione |
| `S` | sincronizza i pannelli |
| `r` · `?` | ricarica la config · elenco dei tasti |
| `Enter`, `v`, `y` | copy mode in stile vi, copia negli appunti di macOS |

La status bar mostra la sessione (rossa mentre il prefisso è attivo, gialla in copy mode), le finestre a pillole, la cartella, il branch git, il carico, la batteria, data e ora e l'host.
Le sessioni vengono salvate ogni 15 minuti e ripristinate in automatico (resurrect + continuum).

### Vim (leader = `Space`)
Catppuccin, lightline, startify, gitgutter, fugitive, fzf.vim, NERDTree, devicons, polyglot.
`⌃P` file · `␣/` ripgrep · `␣b` buffer · `␣e` albero dei file · `␣g` git · `]h`/`[h` hunk · `]b`/`[b` buffer · `:Trim`

### nano
Il `nano` di macOS è in realtà *pico* e ignora ogni configurazione: il Brewfile installa GNU nano 9 (in `/opt/homebrew/bin`, che nel PATH viene prima di `/usr/bin`).
Tema Catppuccin, numeri di riga, minibar, barra di scorrimento, mouse, a capo visivo, autoindent, tab → 4 spazi (2 per YAML/JSON/JS/HTML/CSS, tab veri nei Makefile), riapre i file nell'ultima posizione e ha l'evidenziazione della sintassi per tutti i linguaggi inclusi in nano.
Scorciatoie da Mac: `^S` salva · `^Q` esci · `^F` cerca · `^G`/`^B` successivo/precedente · `^R` sostituisci · `^Z`/`^Y` annulla/ripeti · `^C`/`^X`/`^V` copia/taglia/incolla · `^A` seleziona · `^L` vai alla riga · `M-/` commenta · `F1` aiuto.

### Ghostty
Mocha con lo sfondo scuro, Latte con quello chiaro (segue il sistema), sfondo semitrasparente con blur, FiraCode Nerd Font con legature.
Terminale a discesa con `` ⌘` `` da qualunque app, split con `⌘D` / `⌘⇧D`, `⌘⌥ + frecce` per spostarsi tra gli split.

### Preferenze macOS (`--macos`)
- **Finder**: estensioni sempre visibili, barra del percorso e di stato, vista a elenco, cartelle in cima, ricerca nella cartella corrente, `~/Library` visibile, niente `.DS_Store` su dischi di rete e USB.
- **Dimensione di ogni cartella** nella vista a elenco ("Calcola tutte le dimensioni"), sia nelle finestre normali sia nei risultati di ricerca.
  Le cartelle che hanno già una vista personalizzata la mantengono: aprile, premi `⌘J` e attiva *Calcola tutte le dimensioni* (oppure *Usa come predefinite*).
- **Tastiera**: ripetizione dei tasti veloce, niente virgolette "intelligenti" né trattini automatici.
- **Screenshot** in `~/Pictures/Screenshots`, in PNG e senza ombra. Dock più reattivo, Activity Monitor con tutti i processi, TextEdit in testo semplice.

## Dopo l'installazione
- Apri **Ghostty** (oppure imposta *FiraCode Nerd Font* nel tuo terminale: senza, le icone non si vedono).
- Prova `palette` e `truecolor` per controllare i colori.
- Il vecchio p10k resta installato (`~/.p10k.zsh`); per tornarci basta ripristinare la `.zshrc` salvata in `~/.dotfiles_backup/`.
