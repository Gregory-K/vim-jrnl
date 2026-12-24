" Vim autoload file
" Language: jrnl
" Maintainer: Gregory.K
" Credits: C. Morgan Hamill
" Description: Sets the 'jrnl' filetype for the listed journal files.
" Version: 0.1.261224-a

if exists('g:loaded_jrnl') | finish | endif | let g:loaded_jrnl = 1

" Vim itself expands '~', '$VAR' and wildcards in an autocmd pattern.
" A space would end the pattern. A comma would split it, unless it is inside
" braces, e.g. '*.{txt,md}'. '\,' is not portable to Windows, but '?' is.
function! s:to_pattern(path) abort
    let l:path = a:path =~# '{' ? a:path : substitute(a:path, ',', '?', 'g')
    " On Windows '/' matches both separators, but '\' can act as an escape.
    if has('win32')
        let l:path = tr(l:path, '\', '/')
    endif
    return escape(l:path, ' ')
endfunction

function! jrnl#journal_files(...) abort
    if a:0
        augroup jrnl_journal_files
            autocmd!
            execute 'autocmd BufRead,BufNewFile '
                \ . join(map(copy(a:000), 's:to_pattern(v:val)'), ',')
                \ . ' set ft=jrnl'
        augroup END
    endif
endfunction
