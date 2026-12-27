if exists('g:loaded_d2')
  finish
endif
let g:loaded_d2 = 1

call d2#add_default_block_string_syntaxes()
call d2#sync_markdown_fenced_languages()

augroup d2_syntax_post
  autocmd!
  autocmd Syntax d2 call d2#syntax_post()
augroup END

" Global command for D2 selection preview (works in any file)
command! -range D2PreviewSelection <line1>,<line2>call d2#ascii#PreviewSelection()

" Global command for replacing D2 selection with ASCII render (works in any file)
command! -range D2ReplaceSelection <line1>,<line2>call d2#ascii#ReplaceSelection()

" Global command for copying ASCII preview (works in any file)
command! D2PreviewCopy call d2#ascii#CopyPreview()

if get(g:, "d2_default_mappings", 1)
  " Global mapping for D2 selection preview
  vnoremap <Leader>d2 :D2PreviewSelection<CR>

  " Global mapping for replacing D2 selection with ASCII render
  vnoremap <Leader>rd2 :D2ReplaceSelection<CR>

  " Global mapping for copying ASCII preview to clipboard and yank register
  nnoremap <Leader>yd2 :D2PreviewCopy<CR>
endif
