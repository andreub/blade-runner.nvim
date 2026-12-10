" Tests for g:blade_runner_follow_background (Vim 9).
" Run from the repo root:
"   vim -Nu NONE -i NONE -es --cmd 'set rtp^=.' -S scripts/test_follow.vim

set termguicolors
syntax on

function! s:NormalBg() abort
  return toupper(hlget('Normal')[0].guibg)
endfunction

" Follow off: unchanged behaviour.
set background=light
colorscheme blade-runner
call assert_equal('blade-runner', g:colors_name, 'off: colors_name')
call assert_equal('dark', &background, 'off: background')
call assert_equal('#141A28', s:NormalBg(), 'off: dark Normal bg')
colorscheme blade-runner-light
call assert_equal('blade-runner-light', g:colors_name, 'off: light colors_name')
call assert_equal('light', &background, 'off: light background')
call assert_equal('#F3F1EC', s:NormalBg(), 'off: light Normal bg')

" Follow on.
let g:blade_runner_follow_background = 1
set background=light
colorscheme blade-runner
call assert_equal('blade-runner-light', g:colors_name, 'follow: dark request -> light')
call assert_equal('#F3F1EC', s:NormalBg(), 'follow: light Normal bg')
set background=dark
call assert_equal('blade-runner', g:colors_name, 'follow: background=dark')
call assert_equal('#141A28', s:NormalBg(), 'follow: dark Normal bg')
set background=light
call assert_equal('blade-runner-light', g:colors_name, 'follow: background=light')
colorscheme blade-runner-light
set background=dark
call assert_equal('blade-runner', g:colors_name, 'follow: light request, background=dark')

" bg_from_osc.
call assert_equal('light', blade_runner#bg_from_osc("\<Esc>]11;rgb:f3f3/f1f1/ecec\<C-G>"), 'osc light')
call assert_equal('dark', blade_runner#bg_from_osc("\<Esc>]11;rgb:1414/1a1a/2828\<Esc>\\"), 'osc dark')
call assert_equal('light', blade_runner#bg_from_osc("\<Esc>]11;rgb:f3/f1/ec\<C-G>"), 'osc 2-digit light')
call assert_equal('dark', blade_runner#bg_from_osc("\<Esc>]11;rgba:1414/1a1a/2828/ffff\<C-G>"), 'osc rgba dark')
call assert_equal('', blade_runner#bg_from_osc('garbage'), 'osc garbage')

" set_bg switches the scheme (only while following and a blade-runner scheme is active).
call blade_runner#set_bg('light')
call assert_equal('light', &background, 'set_bg: background')
call assert_equal('blade-runner-light', g:colors_name, 'set_bg: light scheme')
call blade_runner#set_bg('')
call assert_equal('blade-runner-light', g:colors_name, 'set_bg: empty is a no-op')
call blade_runner#set_bg('dark')
call assert_equal('blade-runner', g:colors_name, 'set_bg: dark scheme')
call assert_equal('#141A28', s:NormalBg(), 'set_bg: dark Normal bg')

let g:blade_runner_follow_background = 0
call blade_runner#set_bg('light')
call assert_equal('dark', &background, 'set_bg: ignored when follow is off')
let g:blade_runner_follow_background = 1
colorscheme desert
call blade_runner#set_bg('light')
call assert_equal('desert', g:colors_name, 'set_bg: ignored for other schemes')

" plugin/ defines the autocmds.
runtime plugin/blade-runner.vim
call assert_equal(1, exists('g:loaded_blade_runner'), 'plugin loaded')
call assert_equal(1, exists('#BladeRunnerFollow#FocusGained'), 'plugin: FocusGained')
if exists('##TermResponseAll')
  call assert_equal(1, exists('#BladeRunnerFollow#TermResponseAll'), 'plugin: TermResponseAll')
endif

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr')
  cquit 1
endif
qall!
