" Follow the system light/dark setting in Vim / MacVim (opt-in through
" g:blade_runner_follow_background). Neovim uses lua/blade-runner/features/follow.lua.
if has('nvim') || exists('g:loaded_blade_runner') | finish | endif
let g:loaded_blade_runner = 1
augroup BladeRunnerFollow
  autocmd!
  if exists('##TermResponseAll')
    autocmd TermResponseAll background call blade_runner#set_bg(blade_runner#bg_from_osc(v:termrbgresp))
  endif
  autocmd FocusGained * if !has('gui_running') && get(g:, 'blade_runner_follow_background', 0) && !empty(&t_RB) && exists('*echoraw') | call echoraw(&t_RB) | endif
  if exists('##OSAppearanceChanged')
    autocmd OSAppearanceChanged * call blade_runner#set_bg(v:os_appearance % 2 ? 'dark' : 'light')
  endif
  if exists('v:os_appearance')
    autocmd VimEnter * if has('gui_running') | call blade_runner#set_bg(v:os_appearance % 2 ? 'dark' : 'light') | endif
  endif
augroup END
