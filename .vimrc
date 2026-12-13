set makeencoding=char
scriptencoding utf-8

let $VIMRC_VIM = expand(expand('<sfile>:h') .. '/.vim')
if !exists('s:is_windowsterminal')
  let s:is_windowsterminal = v:false
  if filereadable('/proc/version')
    let s:is_windowsterminal = !empty(matchstr(readfile('/proc/version')[0], 'microsoft.*-WSL'))
  endif
endif

language messages C

if has('win32')
  set winaltkeys=yes
  set guioptions=M
else
  set mouse=a
endif

set belloff=all
set clipboard=unnamed
set expandtab shiftwidth=2 tabstop=2
set grepprg=internal
set hlsearch
set ignorecase
set keywordprg=:help
set laststatus=2
set list listchars=tab:-->
set nobackup
set noswapfile
set nowrap
set pumheight=10
set tags=./tags;
set termguicolors
set wildmenu
set wildoptions=pum

if has('tabpanel')
  set fillchars+=tpl_vert:\|
  set tabpanel=%#WarningMsg#%m%#Question#%r%#TabPanel#%f
  set showtabpanel=1 tabpanelopt=vert,columns:20
endif

let &cedit = "\<C-q>"

if $TERM =~# 'xterm-'
  " Insert Mode: change to a steady bar
  if s:is_windowsterminal
    let &t_SI = "\e[6 q"
  else
    let &t_SI = "\e[5 q"
  endif
  " Normal Mode: change to a steady block
  let &t_EI = "\e[2 q"
endif

let g:vim_indent_cont = &g:shiftwidth
let g:netrw_menu = 0
let g:molder_show_hidden = 1
let g:molokai_italic = 0
let g:ambiwidth_add_list = [[0xe0b0, 0xe0b2, 1]]
let g:lightline = {
  \ 'colorscheme': 'molokai',
  \ 'separator': { 'left': nr2char(0xe0b0), 'right': nr2char(0xe0b2) },
  \ }

if has('vim_starting')
  set packpath=$VIMRC_VIM/github
  set runtimepath=$VIMRUNTIME,$VIMRC_VIM/github
  silent! source ~/.vimrc.local
  filetype plugin indent on
  syntax enable
  packloadall
  try
    colorscheme molokai
  catch
  endtry
endif

if executable('git')
  function! s:vimrc_setup_plugins() abort
    call s:vimrc_git_clone_or_pull('edentsai', 'extended-molokai')
    call s:vimrc_git_clone_or_pull('haya14busa', 'vim-operator-flashy')
    call s:vimrc_git_clone_or_pull('itchyny', 'lightline.vim')
    call s:vimrc_git_clone_or_pull('kana', 'vim-operator-replace')
    call s:vimrc_git_clone_or_pull('kana', 'vim-operator-user')
    call s:vimrc_git_clone_or_pull('mattn', 'vim-molder')
    call s:vimrc_git_clone_or_pull('rbtnn', 'vim-ambiwidth')
    call s:vimrc_git_clone_or_pull('rbtnn', 'vim-gitdiff')
    call s:vimrc_git_clone_or_pull('rbtnn', 'vim-gloaded')
    call s:vimrc_git_clone_or_pull('thinca', 'vim-qfreplace')
    call s:vimrc_git_clone_or_pull('tyru', 'restart.vim')
  endfunction

  function! s:vimrc_git_clone_or_pull(user, name) abort
    let path = expand('$VIMRC_VIM/github/pack/my/start/')
    let opt = { 'term_finish': 'close', }
    silent! call mkdir(path, 'p')
    if isdirectory(expand(path .. '/' .. a:name))
      call term_start(['git', '-C', path .. '/' .. a:name, 'pull'], opt)
    else
      call term_start(['git', '-C', path, 'clone', '--depth', '1', 'https://github.com/' .. a:user .. '/' .. a:name .. '.git'], opt)
    endif
  endfunction

  command! -nargs=0 SetupPlugins :call s:vimrc_setup_plugins()
endif

if executable('terraform')
  command! -nargs=0 TerraformInit    :terminal terraform init
  command! -nargs=0 TerraformPlan    :terminal terraform plan
  command! -nargs=0 TerraformApply   :terminal terraform apply
  command! -nargs=0 TerraformDestroy :terminal terraform destroy
endif

if get(g:, 'loaded_gitdiff', v:false)
  nnoremap s                <Cmd>GitUnifiedDiff<cr>
endif

" Can't use <S-space> at :terminal
" https://github.com/vim/vim/issues/6040
tnoremap <silent><S-space>           <space>

nnoremap <silent><C-p>    <Cmd>cprevious<cr>zz
nnoremap <silent><C-n>    <Cmd>cnext<cr>zz

" Windows OS treats Ctrl-v as Paste.
nnoremap         V        <C-v>

if get(g:, 'loaded_operator_replace', v:false)
  nmap     <silent>x        <Plug>(operator-replace)
endif

if get(g:, 'loaded_operator_flashy', v:false)
  map              y        <Plug>(operator-flashy)
  nmap             Y        <Plug>(operator-flashy)$
else
  nnoremap         Y        y$
endif
