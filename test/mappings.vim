" Run from the project root with vim -Nu NONE -n -es -S test/mappings.vim
set nocompatible
set runtimepath^=.
let mapleader = ','

" Opting out should leave user mappings alone and keep the commands available.
let g:d2_default_mappings = 0
vnoremap ,d2 :echo 'visual'<CR>
nnoremap <buffer> ,d2 :echo 'normal'<CR>
runtime plugin/d2.vim
runtime ftplugin/d2.vim

call assert_equal(":echo 'visual'<CR>", maparg(',d2', 'x'))
call assert_equal(":echo 'normal'<CR>", maparg(',d2', 'n'))
call assert_equal('', maparg(',rd2', 'x'))
call assert_equal('', maparg(',yd2', 'n'))
for s:command in ['D2PreviewSelection', 'D2ReplaceSelection', 'D2PreviewCopy', 'D2Preview']
  call assert_equal(2, exists(':' . s:command), s:command)
endfor

" Load with the defaults in a fresh buffer. Only normal-mode ,d2 is local.
vunmap ,d2
new
unlet g:loaded_d2 g:d2_default_mappings
runtime plugin/d2.vim
call assert_equal(':D2PreviewSelection<CR>', maparg(',d2', 'x'))
call assert_equal(':D2ReplaceSelection<CR>', maparg(',rd2', 'x'))
call assert_equal(':D2PreviewCopy<CR>', maparg(',yd2', 'n'))
call assert_equal('', maparg(',d2', 'n'))
runtime ftplugin/d2.vim
call assert_equal(':D2Preview<CR>', maparg(',d2', 'n'))
call assert_equal(1, maparg(',d2', 'n', 0, 1).buffer)

if !empty(v:errors)
  for s:error in v:errors
    echomsg s:error
  endfor
  cquit
endif
qa!
