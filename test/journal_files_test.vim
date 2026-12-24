" Tests for jrnl#journal_files()
" Language: jrnl
" Maintainer: Gregory.K
" Description: Run them with test/run.vim.

scriptencoding utf-8

let s:dir = expand('<sfile>:p:h')

" Return the filetype that a file gets when it is opened. It may not exist.
function! s:FiletypeOf(path) abort
    execute 'edit ' . fnameescape(a:path)
    let filetype = &filetype
    " a buffer that is opened again would keep its filetype
    bwipeout!
    return filetype
endfunc

function! Test_files_special_characters() abort
    call jrnl#journal_files(s:dir . '/my notes.txt', s:dir . '/a,b.txt')
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/my notes.txt'))
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/a,b.txt'))
    for name in ['my', 'notes.txt', 'a', 'b.txt']
        call assert_notequal('jrnl', s:FiletypeOf(s:dir . '/' . name), name)
    endfor
endfunc

" The pattern has to match existing files, and also files created later.
function! Test_files_wildcards() abort
    call jrnl#journal_files(s:dir . '/*_test.vim')
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/syntax_test.vim'))
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/new_test.vim'))
    call assert_equal('vim', s:FiletypeOf(s:dir . '/run.vim'))
endfunc

function! Test_files_braces() abort
    call jrnl#journal_files(s:dir . '/*.{one,two}')
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/a.one'))
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/a.two'))
    call assert_notequal('jrnl', s:FiletypeOf(s:dir . '/a.three'))
endfunc

function! Test_files_home_and_variables() abort
    let $JRNL_TEST_DIR = s:dir
    try
        call jrnl#journal_files('~/jrnl test.txt', '$JRNL_TEST_DIR/a b.txt')
        call assert_equal('jrnl', s:FiletypeOf(expand('~') . '/jrnl test.txt'))
        call assert_equal('jrnl', s:FiletypeOf(s:dir . '/a b.txt'))
    finally
        let $JRNL_TEST_DIR = ''
    endtry
endfunc

" '\1' would be a back reference in a pattern.
function! Test_files_windows_backslashes() abort
    if !has('win32')
        return
    endif
    call jrnl#journal_files('C:\jrnl\1\my notes.txt')
    call assert_equal('jrnl', s:FiletypeOf('C:\jrnl\1\my notes.txt'))
endfunc

function! Test_files_second_call_replaces_the_first() abort
    call jrnl#journal_files(s:dir . '/one.txt')
    call jrnl#journal_files(s:dir . '/two.txt')
    call assert_notequal('jrnl', s:FiletypeOf(s:dir . '/one.txt'))
    call assert_equal('jrnl', s:FiletypeOf(s:dir . '/two.txt'))
endfunc
