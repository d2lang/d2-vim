" Run from the project root with vim -Nu NONE -n -es -S test/block_string.vim
set nocompatible
set runtimepath^=.
syntax enable
filetype plugin indent on

let s:file = tempname() . '.d2'
call writefile([
      \ 'a: {',
      \ '  note: |md',
      \ '    # Title',
      \ '    | Col A | Col B |',
      \ '    | --- | --- |',
      \ '  |',
      \ '}',
      \ 'after_indented -> ok',
      \ 'b: {',
      \ '  doc: ||md',
      \ '    | Col A | Col B |',
      \ '  ||',
      \ '}',
      \ 'after_double -> ok',
      \ 'title: |md',
      \ '  # Header',
      \ '| {near: top-center}',
      \ 'after_map -> ok',
      \ ], s:file)

try
  execute 'edit ' . fnameescape(s:file)
  set filetype=d2
  call assert_equal('d2BlockString', synIDattr(synID(4, 5, 1), 'name'))
  call assert_equal('d2BlockStringDelimiter', synIDattr(synID(6, 3, 1), 'name'))
  call assert_equal('d2KeyUnquoted', synIDattr(synID(8, 1, 1), 'name'))
  call assert_equal('d2BlockString', synIDattr(synID(11, 5, 1), 'name'))
  call assert_equal('d2BlockStringDelimiter', synIDattr(synID(12, 3, 1), 'name'))
  call assert_equal('d2KeyUnquoted', synIDattr(synID(14, 1, 1), 'name'))
  call assert_equal('d2BlockStringDelimiter', synIDattr(synID(17, 1, 1), 'name'))
  call assert_equal('d2KeyReserved', synIDattr(synID(17, 4, 1), 'name'))
  call assert_equal('d2KeyUnquoted', synIDattr(synID(18, 1, 1), 'name'))
finally
  call delete(s:file)
endtry

if !empty(v:errors)
  for s:err in v:errors
    call writefile([s:err], '/dev/stderr', 'a')
  endfor
  cquit!
endif
qall!
