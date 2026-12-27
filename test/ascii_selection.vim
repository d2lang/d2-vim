" Run from the project root with vim -Nu NONE -n -i NONE -es -S test/ascii_selection.vim
set nocompatible
set runtimepath^=.
runtime plugin/d2.vim

" Capture the D2 source and return a recognizable replacement.
let s:mock = tempname()
call writefile(['cat "$1" > "$D2_INPUT" && echo rendered > "$2"'], s:mock)
let g:d2_ascii_command = 'sh ' . shellescape(s:mock)

function! s:check(lines, input, output) abort
  let l:source = ['before'] + a:lines + ['after']
  call setline(1, l:source)
  let l:range = '2,' . (len(a:lines) + 1)

  let $D2_INPUT = tempname()
  execute l:range . 'D2PreviewSelection'
  call assert_equal(a:input, readfile($D2_INPUT), 'preview')
  call assert_equal(l:source, getline(1, '$'))

  let $D2_INPUT = tempname()
  execute l:range . 'D2ReplaceSelection'
  call assert_equal(a:input, readfile($D2_INPUT), 'replace')
  call assert_equal(['before', a:output, 'after'], getline(1, '$'))
endfunction

let &l:commentstring = '/* %s */'
call s:check(['  // a -> b', '  // b -> c'], ['a -> b', 'b -> c'], '  // rendered')
let &l:commentstring = ';; %s'
call s:check([';; a -> b'], ['a -> b'], ';; rendered')
call s:check(['"a" -> b'], ['"a" -> b'], 'rendered')
call s:check(['# note', 'a -> b'], ['# note', 'a -> b'], 'rendered')

setlocal filetype=d2
let &l:commentstring = '# %s'
call s:check(['# note'], ['# note'], 'rendered')
call s:check(['*.style.fill: red'], ['*.style.fill: red'], 'rendered')

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr', 'a')
  cquit!
endif
qall!
