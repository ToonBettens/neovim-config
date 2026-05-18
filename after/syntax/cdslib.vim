" Vim syntax file
" Language: Cadence cds.lib

if exists("b:current_syntax")
  finish
endif

" Case sensitivity
syn case ignore

" Keywords & Statements
syn keyword cdslibStatement DEFINE SOFTDEFINE UNDEFINE INCLUDE SOFTINCLUDE ASSIGN COMBINE DISPLAY

" Expressions & Operators
syn match cdslibWrapLineOperator "\\$"
syn match cdslibIgnore           "\ \ \ "
syn match cdslibStatement        "^ \=\.\I\+"
syn match cdslibParenError       ")"

" Strings & Comments
syn region cdslibString  start=+L\="+ skip=+\\\\\|\\"+ end=+"+
syn region cdslibComment start="--" end="$"
syn region cdslibComment start="#" end="$"

" Matching pairs of parentheses and quotes
syn region cdslibParen transparent matchgroup=cdslibOperator start="(" end=")" contains=ALLBUT,cdslibParenError
syn region cdslibSinglequote matchgroup=cdslibOperator start=+'+ end=+'+ oneline

" Performance Syncing
syn sync minlines=50

" Highlight Link Mapping
hi def link cdslibWrapLineOperator cdslibOperator
hi def link cdslibSinglequote      cdslibExpr
hi def link cdslibExpr             Function
hi def link cdslibParenError       Error
hi def link cdslibStatement        Statement
hi def link cdslibNumber           Number
hi def link cdslibComment          Comment
hi def link cdslibOperator         Operator
hi def link cdslibString           String
hi def link cdslibKeyword          Type
hi def link cdslibIgnore           Ignore

let b:current_syntax = "cdslib"
