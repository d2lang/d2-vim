function! s:Item(file, line, col, type, text, dir, input) abort
  let item = {'text': a:text, 'type': a:type, 'lnum': a:line, 'col': a:col}
  if a:file ==# a:input || a:file ==# '-'
    let item.bufnr = bufnr('%')
  elseif !empty(a:file)
    " Imports can be reported relative to the file or stdin working directory.
    let item.filename = a:file =~# '^\%(/\|\a:[/\\]\|\\\\\)' ? a:file : a:dir . '/' . a:file
  elseif a:line > 0
    let item.bufnr = bufnr('%')
  endif
  return item
endfunction

function! s:ReadReport(output) abort
  " d2 emits one JSON object on stdout. system() can also include stderr,
  " for instance when a configured --max-warnings limit was exceeded.
  for line in split(a:output, "\n")
    if line !~# '^\s*{'
      continue
    endif
    try
      let report = json_decode(line)
      if type(report) == type({}) && get(report, 'format_version', '') =~# '^1\.' && type(get(report, 'diagnostics', 0)) == type([])
        return report
      endif
    catch /^Vim\%((\a\+)\)\=:E/
    endtry
  endfor
  return {}
endfunction

function! s:LegacyItems(output, status, dir, input) abort
  let items = []
  for line in split(a:output, "\n")
    " Older releases prefix the first error with the Go function name.
    let line = substitute(line, '^err:\s*\S\+\.validateCmd:\s*', 'err: ', '')
    let parts = matchlist(line, '^\(err\|warn\):\s*\%(\(.\{-}\):\s*\)\?\(\d\+\):\(\d\+\):\s*\(.*\)$')
    if !empty(parts)
      call add(items, s:Item(parts[2], str2nr(parts[3]), str2nr(parts[4]),
            \ parts[1] ==# 'warn' ? 'W' : 'E', parts[5], a:dir, a:input))
    elseif line =~# '^\%(err\|warn\):'
      call add(items, {'type': line =~# '^warn:' ? 'W' : 'E', 'text': substitute(line, '^\w\+:\s*', '', '')})
    endif
  endfor
  if empty(items) && a:status != 0
    call add(items, {'type': 'E', 'text': empty(a:output) ? 'D2 validation failed' : trim(a:output)})
  endif
  return items
endfunction

function! d2#validate#Validate() abort
  let cmd = get(g:, 'd2_validate_command', 'd2 validate')
  let file = expand('%:p')
  let dir = empty(file) ? getcwd() : fnamemodify(file, ':h')
  let items = []
  let report = {}
  if exists('*json_decode')
    " Send the live buffer without saving it. D2 resolves imports from the
    " containing directory when its input is stdin.
    let cwd = isdirectory(dir) ? dir : getcwd()
    let cd = has('win32') && &shell =~? 'cmd\%(.exe\)\?$' ? 'cd /d ' : 'cd '
    let output = system(cd . shellescape(cwd) . ' && ' . cmd . ' --json -', getline(1, '$'))
    let report = s:ReadReport(output)
    for d in get(report, 'diagnostics', [])
      let code = get(d, 'code', '')
      let text = (empty(code) ? '' : '[' . code . '] ') . d.message
      call add(items, s:Item(get(d, 'file', ''), get(d, 'line', 0), get(d, 'column', 0),
            \ d.severity ==# 'warning' ? 'W' : 'E', text, cwd, '-'))
    endfor
  endif
  if empty(report)
    " Older d2 binaries and custom commands may accept only an input file.
    let tmp = ''
    let input = file
    try
      if &modified || !filereadable(file)
        let tmp = tempname() . '.d2'
        let input = tmp
        call writefile(getline(1, '$'), tmp)
      endif
      let output = system(cmd . ' ' . shellescape(input))
      let items = s:LegacyItems(output, v:shell_error, getcwd(), input)
    finally
      if !empty(tmp)
        call delete(tmp)
      endif
    endtry
  endif
  let loclist = get(g:, 'd2_list_type', 'quickfix') ==# 'locationlist'
  if loclist
    call setloclist(0, items, 'r')
  else
    call setqflist(items, 'r')
  endif
  if empty(items)
    echo 'D2 validation passed'
  elseif !get(g:, 'd2_validate_fail_silently', 0)
    execute loclist ? 'lopen' : 'copen'
  endif
endfunction

" d2#validate#ToggleAutoValidate toggles the auto validate on save setting
function! d2#validate#ToggleAutoValidate() abort
  let g:d2_validate_autosave = !get(g:, 'd2_validate_autosave', 0)
  if g:d2_validate_autosave
    echo "D2 auto validate on save: enabled"
  else
    echo "D2 auto validate on save: disabled"
  endif
endfunction
