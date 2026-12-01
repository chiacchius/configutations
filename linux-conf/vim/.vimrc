" ╭──────────────────────────────────────────────────────────────────────╮
" │  ~/.vimrc  ·  vim-plug  ·  Catppuccin Mocha  ·  leader = <Space>     │
" ╰──────────────────────────────────────────────────────────────────────╯

set nocompatible
let mapleader = " "
augroup vimrc | autocmd! | augroup END    " re-sourcing never duplicates autocmds

" ── Bootstrap vim-plug on first start ───────────────────────────────────
let s:plug = expand('~/.vim/autoload/plug.vim')
if empty(glob(s:plug))
  silent execute '!curl -fsLo ' . s:plug . ' --create-dirs '
        \ . 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd vimrc VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin('~/.vim/plugged')
Plug 'catppuccin/vim', { 'as': 'catppuccin' }   " colours
Plug 'itchyny/lightline.vim'                    " status line
Plug 'mhinz/vim-startify'                       " start screen
Plug 'airblade/vim-gitgutter'                   " git signs in the gutter
Plug 'tpope/vim-fugitive'                       " :Git
Plug 'tpope/vim-commentary'                     " gcc / gc{motion}
Plug 'tpope/vim-surround'                       " cs"' ds( ysiw]
Plug 'jiangmiao/auto-pairs'                     " auto-close brackets
Plug 'sheerun/vim-polyglot'                     " syntax for everything
Plug 'junegunn/fzf'                             " fuzzy finder
Plug 'junegunn/fzf.vim'
Plug 'preservim/nerdtree'                       " file tree
Plug 'ryanoasis/vim-devicons'                   " icons (load last)
call plug#end()

" ── Colours ─────────────────────────────────────────────────────────────
syntax on
filetype plugin indent on
if has('termguicolors')
  let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
  let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
  set termguicolors
endif
set background=dark
silent! colorscheme catppuccin_mocha

" ── Editing ─────────────────────────────────────────────────────────────
set encoding=utf-8
set number relativenumber
set cursorline
set signcolumn=yes
set showcmd showmatch
set noshowmode                          " lightline shows the mode
set laststatus=2
set mouse=a
" yank to the system clipboard (needs vim with +clipboard: vim-gtk3 / vim-X11)
if has('unnamedplus')
  set clipboard=unnamedplus
elseif has('clipboard')
  set clipboard=unnamed
endif
set backspace=indent,eol,start
set hidden
set scrolloff=8 sidescrolloff=8
set splitright splitbelow
set wrap linebreak breakindent
set expandtab tabstop=4 shiftwidth=4 softtabstop=4 smartindent
set ignorecase smartcase incsearch hlsearch
set wildmenu wildmode=longest:full,full
set updatetime=250
set timeoutlen=500 ttimeoutlen=10
set list listchars=tab:»\ ,trail:·,extends:›,precedes:‹,nbsp:␣
set fillchars=vert:│,eob:\
set shortmess+=c
set belloff=all

" persistent undo, no swap clutter
set undofile undodir=~/.vim/undodir
set noswapfile nobackup nowritebackup
if !isdirectory(expand('~/.vim/undodir')) | call mkdir(expand('~/.vim/undodir'), 'p') | endif

" bar cursor in insert mode, block in normal mode (works in tmux too)
let &t_SI = "\e[6 q"
let &t_SR = "\e[4 q"
let &t_EI = "\e[2 q"

" filetype tweaks
autocmd vimrc FileType yaml,json,javascript,typescript,html,css,lua,dart setlocal ts=2 sw=2 sts=2
autocmd vimrc FileType make setlocal noexpandtab
autocmd vimrc FileType gitcommit setlocal spell textwidth=72 colorcolumn=73

" reopen files at the last cursor position
autocmd vimrc BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

" briefly highlight yanked text
if exists('##TextYankPost')
  autocmd vimrc TextYankPost * silent! call matchaddpos('IncSearch', [[line("'["), col("'["), max([1, col("']") - col("'[") + 1])]])
        \ | call timer_start(200, {-> clearmatches()})
endif

" ── Key maps ────────────────────────────────────────────────────────────
nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <leader><space> :nohlsearch<CR>
nnoremap <leader>e :NERDTreeToggle<CR>
nnoremap <leader>E :NERDTreeFind<CR>
nnoremap <C-p> :Files<CR>
nnoremap <leader>f :Files<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>/ :Rg<CR>
nnoremap <leader>h :History<CR>
nnoremap <leader>g :Git<CR>
nnoremap <leader>s :Startify<CR>
" move between splits with Ctrl+h/j/k/l
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
" buffers
nnoremap ]b :bnext<CR>
nnoremap [b :bprevious<CR>
" keep the selection when indenting, move selected lines with J / K
vnoremap < <gv
vnoremap > >gv
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv
" jump between git hunks
nmap ]h <Plug>(GitGutterNextHunk)
nmap [h <Plug>(GitGutterPrevHunk)
" strip trailing whitespace
command! Trim keeppatterns %s/\s\+$//e

" ── Lightline ───────────────────────────────────────────────────────────
let g:lightline = {
      \ 'colorscheme': 'catppuccin_mocha',
      \ 'active': {
      \   'left':  [ ['mode', 'paste'], ['gitbranch', 'readonly', 'filename', 'modified'] ],
      \   'right': [ ['lineinfo'], ['percent'], ['filetype', 'fileencoding'] ] },
      \ 'component_function': {
      \   'gitbranch': 'LightlineGit',
      \   'filetype':  'LightlineFiletype' },
      \ 'separator':    { 'left': "", 'right': "" },
      \ 'subseparator': { 'left': "", 'right': "" },
      \ }
function! LightlineGit() abort
  let l:b = exists('*FugitiveHead') ? FugitiveHead() : ''
  return l:b ==# '' ? '' : " " . l:b
endfunction
function! LightlineFiletype() abort
  if &filetype ==# '' | return 'no ft' | endif
  return exists('*WebDevIconsGetFileTypeSymbol') ? WebDevIconsGetFileTypeSymbol() . ' ' . &filetype : &filetype
endfunction

" ── Plugin settings ─────────────────────────────────────────────────────
let g:NERDTreeShowHidden = 1
let g:NERDTreeMinimalUI = 1
let g:NERDTreeIgnore = ['\.git$', '\.DS_Store$', '__pycache__', 'node_modules']
" close vim if NERDTree is the last window
autocmd vimrc BufEnter * if winnr('$') == 1 && exists('b:NERDTree') && b:NERDTree.isTabTree() | quit | endif

let g:gitgutter_sign_added = '▎'
let g:gitgutter_sign_modified = '▎'
let g:gitgutter_sign_removed = '▁'
let g:gitgutter_sign_modified_removed = '▎'

let g:fzf_layout = { 'window': { 'width': 0.9, 'height': 0.8, 'border': 'rounded' } }
let g:fzf_preview_window = ['right,55%', 'ctrl-/']

let g:startify_change_to_vcs_root = 1
let g:startify_fortune_use_unicode = 1
let g:startify_lists = [
      \ { 'type': 'files',     'header': ['   Recent files'] },
      \ { 'type': 'dir',       'header': ['   Recent in ' . getcwd()] },
      \ { 'type': 'bookmarks', 'header': ['   Bookmarks'] },
      \ ]
let g:startify_bookmarks = [ {'z': '~/.zshrc'}, {'v': '~/.vimrc'}, {'t': '~/.tmux.conf'} ]
