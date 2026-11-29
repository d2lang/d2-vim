" Run from the project root with vim -Nu NONE -n -es -S test/validate.vim
set nocompatible
set runtimepath^=.
let s:dir = tempname() . ' D2 fixtures'
call mkdir(s:dir, 'p')
let s:mock = s:dir . '/fake d2'
call writefile([
      \ 'if [ "$1" = "--json" ]; then',
      \ '  if [ "$D2_VIM_LEGACY" = 1 ]; then echo "err: unknown flag: --json" >&2; exit 1; fi',
      \ '  cat > "$D2_VIM_CAPTURE"',
      \ '  echo "$D2_VIM_REPORT"; exit "$D2_VIM_STATUS"',
      \ 'fi',
      \ 'echo "err: github.com/d2lang/d2/d2cli.validateCmd: $1:3:8: old error" >&2',
      \ 'echo "err: 5:2: error without a filename" >&2',
      \ 'exit 1'], s:mock)
let g:d2_validate_command = 'sh ' . shellescape(s:mock)
let g:d2_validate_fail_silently = 1
let $D2_VIM_CAPTURE = s:dir . '/input'
let $D2_VIM_LEGACY = '0'
let $D2_VIM_STATUS = '0'
let s:source = s:dir . '/unsaved file.d2'
let s:import = s:dir . '/imported file.d2'
try
  execute 'edit ' . fnameescape(s:source)
  let s:buffer = bufnr('%')
  call setline(1, '界; diagram')
  let s:code = 'grid-gap-without-grid'
  let s:warning = {'severity': 'warning', 'file': '-', 'line': 1, 'column': 6,
        \ 'code': s:code, 'message': 'unused gap'}
  let $D2_VIM_REPORT = json_encode({'format_version': '1.0', 'diagnostics': [s:warning]})
  call d2#validate#Validate()
  let s:qf = getqflist()
  call assert_equal(1, len(s:qf))
  call assert_equal([s:buffer, 1, 6, 'W', '[grid-gap-without-grid] unused gap'],
        \ [s:qf[0].bufnr, s:qf[0].lnum, s:qf[0].col, s:qf[0].type, s:qf[0].text])
  call assert_equal(getline(1, '$'), readfile($D2_VIM_CAPTURE))
  call assert_false(filereadable(s:source))
  call assert_true(&modified)

  let g:d2_list_type = 'locationlist'
  let $D2_VIM_STATUS = '1'
  let $D2_VIM_REPORT = json_encode({'format_version': '1.0', 'diagnostics': [
        \ s:warning, {'severity': 'error', 'file': 'imported file.d2', 'line': 2, 'column': 9, 'message': 'invalid shape'},
        \ {'severity': 'error', 'message': 'resource limit reached'}]})
  call d2#validate#Validate()
  let s:loc = getloclist(0)
  call assert_equal(3, len(s:loc))
  call assert_equal([s:import, 2, 9, 'E'], [fnamemodify(bufname(s:loc[1].bufnr), ':p'), s:loc[1].lnum, s:loc[1].col, s:loc[1].type])
  call assert_equal(['E', 'resource limit reached', 0], [s:loc[2].type, s:loc[2].text, s:loc[2].lnum])

  let $D2_VIM_STATUS = '0'
  let $D2_VIM_REPORT = json_encode({'format_version': '1.0', 'diagnostics': []})
  call d2#validate#Validate()
  call assert_equal([], getloclist(0))
  call assert_equal(s:qf, getqflist())

  let $D2_VIM_LEGACY = '1'
  call d2#validate#Validate()
  call assert_equal(2, len(getloclist(0)))
  call assert_equal([s:buffer, 5, 2], [getloclist(0)[1].bufnr, getloclist(0)[1].lnum, getloclist(0)[1].col])
  let s:old = getloclist(0)[0]
  call assert_equal([s:buffer, 3, 8, 'E', 'old error'], [s:old.bufnr, s:old.lnum, s:old.col, s:old.type, s:old.text])
finally
  call delete(s:dir, 'rf')
endtry
if !empty(v:errors)
  for s:error in v:errors
    echomsg s:error
  endfor
  cquit
endif
qa!
