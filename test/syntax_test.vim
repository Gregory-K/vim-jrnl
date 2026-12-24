" Tests for the syntax highlighting
" Language: jrnl
" Maintainer: Gregory.K
" Description: Run them with test/run.vim.

scriptencoding utf-8

" Return the syntax group at the first match of a text on a line.
function! s:GroupAt(line, text) abort
    " synID() does not see a change on a line it was asked for before, so each
    " text gets a line of its own
    call append('$', a:line)
    let column = stridx(a:line, a:text) + 1
    return synIDattr(synID(line('$'), column, 1), 'name')
endfunc

function! s:LoadSyntax() abort
    " also removes the tag symbols of an earlier load
    syntax clear
    unlet! b:current_syntax
    runtime syntax/jrnl.vim
endfunc

function! Test_syntax_sets_current_syntax() abort
    call s:LoadSyntax()
    call assert_equal('jrnl', get(b:, 'current_syntax', ''))
endfunc

function! Test_syntax_entry_header() abort
    call s:LoadSyntax()
    let line = '[2024-01-02 10:30:45] Title @tag'
    call assert_equal('', s:GroupAt(line, '['))
    call assert_equal('jrnlDate', s:GroupAt(line, '2024'))
    call assert_equal('jrnlTime', s:GroupAt(line, '10:30'))
    call assert_equal('jrnlTimeSec', s:GroupAt(line, ':45'))
    call assert_equal('', s:GroupAt(line, ']'))
    call assert_equal('', s:GroupAt(line, 'Title'))
    call assert_equal('jrnlTag', s:GroupAt(line, '@tag'))
endfunc

function! Test_syntax_other_time_formats() abort
    call s:LoadSyntax()
    call assert_equal('jrnlDate', s:GroupAt('2024-01-02T10:30', '2024'))
    call assert_equal('jrnlTime', s:GroupAt('2024-01-02T10:30', '10:30'))
    call assert_equal('jrnlTime', s:GroupAt('10:30am', '10:30'))
    call assert_equal('', s:GroupAt('10:30am', 'am'))
endfunc

function! Test_syntax_not_date_or_time() abort
    call s:LoadSyntax()
    for text in ['foo:12', '1:30', '123:4567', '12024-01-02', '2024-01-023']
        for column in range(1, strlen(text))
            call assert_equal('',
                \ s:GroupAt(text, strpart(text, column - 1)), text)
        endfor
    endfor
    call assert_equal('', s:GroupAt('10:30:456', ':456'))
endfunc

function! Test_syntax_tags() abort
    call s:LoadSyntax()
    for line in ['@a-b/c', 'one @a-b/c two', "\t@a-b/c"]
        call assert_equal('jrnlTag', s:GroupAt(line, '@'), line)
        call assert_equal('jrnlTag', s:GroupAt(line, '/c'), line)
    endfor
    call assert_equal('', s:GroupAt('one @a-b/c two', ' two'))
    call assert_equal('', s:GroupAt('bob@example.com', '@example'))
endfunc

" Every symbol is literal text, even if it is special in a pattern.
function! Test_syntax_tag_symbols() abort
    try
        for symbol in ['#', '~', '"', '\', '[', '.', '*', '$', '^', '@@']
            let g:jrnl_tagsymbols = [symbol]
            call s:LoadSyntax()
            let line = 'one ' . symbol . 'tag'
            call assert_equal('', s:GroupAt(line, 'one'), line)
            call assert_equal('jrnlTag', s:GroupAt(line, symbol), line)
            call assert_equal('jrnlTag', s:GroupAt(line, 'tag'), line)
        endfor

        let g:jrnl_tagsymbols = ['@', '#']
        call s:LoadSyntax()
        call assert_equal('jrnlTag', s:GroupAt('one @tag', '@tag'))
        call assert_equal('jrnlTag', s:GroupAt('one #tag', '#tag'))
    finally
        unlet! g:jrnl_tagsymbols
    endtry
endfunc
