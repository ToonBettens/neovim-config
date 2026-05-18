" Vim syntax file
" Language: SVRF decks

if exists("b:current_syntax")
  finish
endif

" -----------------
" 1) Comments
" -----------------
syntax match svrfComment "//.*$"
syntax region svrfComment start="/\*" end="\*/"
highlight link svrfComment Comment

" -----------------
" 2) Preprocessor (#DEFINE, etc.)
" -----------------
syntax match svrfPreproc /^\s*#\s*\h\w*\>/
highlight link svrfPreproc PreProc

" -----------------
" 3) INCLUDE statements
" -----------------
syntax keyword svrfInclude INCLUDE
highlight link svrfInclude Include
syntax match svrfIncludeFile "\vINCLUDE\s+\zs\S+"
highlight link svrfIncludeFile String

let b:current_syntax = "svrf"
