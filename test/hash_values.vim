" Run from the project root with vim -Nu NONE -n -es -S test/hash_values.vim
set nocompatible
set runtimepath^=.
syntax enable
filetype plugin indent on

let s:file = tempname() . '.d2'
call writefile([
      \ 'notice: #oncall',
      \ 'box.style.fill: #abc',
      \ '# ordinary comment',
      \ 'ticket:#42 # trailing comment',
      \ 'plain: label #compact-comment',
      \ 'empty: # comment after a colon',
      \ 'parent: {label: #nested}',
      \ ], s:file)

try
  execute 'edit ' . fnameescape(s:file)
  call assert_equal('d2', &filetype)
  call assert_equal('d2HashValue', synIDattr(synID(1, 9, 1), 'name'))
  call assert_equal('d2HashValue', synIDattr(synID(1, 15, 1), 'name'))
  call assert_equal('d2HashValue', synIDattr(synID(2, 17, 1), 'name'))
  call assert_equal('d2Comment', synIDattr(synID(3, 2, 1), 'name'))
  call assert_equal('d2HashValue', synIDattr(synID(4, 8, 1), 'name'))
  call assert_equal('d2Comment', synIDattr(synID(4, 12, 1), 'name'))
  call assert_equal('d2Comment', synIDattr(synID(5, 14, 1), 'name'))
  call assert_equal('d2Comment', synIDattr(synID(6, 8, 1), 'name'))
  call assert_equal('d2HashValue', synIDattr(synID(7, 17, 1), 'name'))
  call assert_equal('d2Delimiter', synIDattr(synID(7, 24, 1), 'name'))
finally
  call delete(s:file)
endtry

if !empty(v:errors)
  call writefile(v:errors, '/dev/stderr', 'a')
  cquit!
endif
qall!
