" Helpers for following the system light/dark setting (g:blade_runner_follow_background).

" Parse an OSC 11 reply; return 'dark', 'light', or '' when unrecognised.
function! blade_runner#bg_from_osc(resp) abort
  let l:m = matchlist(a:resp, '\]11;rgba\=:\(\x\+\)/\(\x\+\)/\(\x\+\)')
  if empty(l:m)
    return ''
  endif
  let l:c = []
  for l:h in l:m[1:3]
    call add(l:c, str2nr(l:h, 16) / (pow(16, len(l:h)) - 1.0))
  endfor
  let l:lum = 0.299 * l:c[0] + 0.587 * l:c[1] + 0.114 * l:c[2]
  return l:lum < 0.5 ? 'dark' : 'light'
endfunction

" Set 'background' when a blade-runner scheme is active and following is on.
function! blade_runner#set_bg(bg) abort
  if !empty(a:bg) && get(g:, 'colors_name', '') =~# '^blade-runner\%(-light\)\=$' && get(g:, 'blade_runner_follow_background', 0) && &background !=# a:bg
    let &background = a:bg
  endif
endfunction
