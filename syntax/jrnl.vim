" Vim syntax file
" Language: jrnl
" Maintainer: Gregory.K
" Credits: C. Morgan Hamill
" Filenames: *.jrnl
" Description: Syntax highlighting for jrnl files.
" Version: 0.1.261224-a

if exists('b:current_syntax') | finish | endif

if !exists('g:jrnl_tagsymbols')
    let g:jrnl_tagsymbols = ['@']
endif

syntax match jrnlDate '\d\@<!\d\{4\}-\d\{2\}-\d\{2\}\d\@!'
syntax match jrnlTime '\d\@<!\d\{2\}:\d\{2\}\d\@!'
syntax match jrnlTimeSec '\(\d\@<!\d\{2\}:\d\{2\}\)\@<=:\d\{2\}\d\@!'

" The symbols are literal text. A tag starts a line or follows whitespace.
let s:tagsymbols = map(copy(g:jrnl_tagsymbols), 'escape(v:val, ''\.*$^~["'')')
execute 'syntax match jrnlTag "\S\@<!\('. join(s:tagsymbols, '\|') . '\)\(\w\|-\|+\|*\|#\|/\)\+"'

highlight def link jrnlDate Keyword
highlight def link jrnlTag Identifier
highlight def link jrnlTime SpecialComment
highlight def link jrnlTimeSec Comment

let b:current_syntax = 'jrnl'
