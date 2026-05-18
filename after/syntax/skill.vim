" Vim syntax file
" Language: Cadence SKILL / SKILL++

if exists("b:current_syntax")
    finish
endif

" 1. Constants & Booleans
syntax keyword skillBoolean      t nil
syntax keyword skillConstants    unbound
hi def link skillBoolean         Boolean
hi def link skillConstants       Constant

" 2. Keywords & Control Flow
syntax keyword skillConditional  case caseq cond if then else when unless
syntax keyword skillRepeat       go for forall foreach while
syntax keyword skillKeywords     begin declare declareN declareSQN declareLambda
            \ defmacro defprop defstruct defun define defUserInitProc defvar
            \ editor lambda let letseq letrec list procedure prog return
hi def link skillConditional     Conditional
hi def link skillRepeat          Repeat
hi def link skillKeywords        Keyword

" 3. Numbers
syntax match skillNumber "\v(\w)@<!%(\d+\.?\d*|\.\d+)%([eE][-+]?\d+|M)?>"
syntax match skillNumber "\v(\w)@<!%(0\o*|0x\x+|[1-9]\d*)N?>"
syntax match skillNumber "\v(\w)@<!%(0|[1-9]\d*)/%(0|[1-9]\d*)>"
syntax match skillNumber "\v(\d)@<![-+]%(\d)%(\d+\.?\d*|\.\d+)%([eE][-+]?\d+|M)?>"
hi def link skillNumber Number

" 4. Operators & Delimiters
syntax match skillOperator       "\v[-+*/%<>=!&|?^]+"
syntax match skillDelimiter      "[()\[\]{}]"
syntax match skillArrow          "->\(\w\+\)\@="
syntax match skillSquiggle       "\~>\(\w\+\)\@="
syntax match skillProperty       "\(->\|\~>\)\@<=\(\w\+\)"

hi def link skillOperator        Operator
hi def link skillDelimiter       Delimiter
hi def link skillArrow           Delimiter
hi def link skillSquiggle        Delimiter
hi def link skillProperty        Identifier

" 5. Function Definitions (Highlights the name after 'procedure' or 'defun')
syntax match skillFunctionDef    "\v(procedure|defun|defmacro)\s+\zs\w+"
hi def link skillFunctionDef     Function

" 6. Strings & Escape Characters
syntax match skillSpecialChar    contained "\\\v[\"\\ntr]"
syntax region skillString        start=+"+ skip=+\\"+ end=+"+ contains=skillSpecialChar
hi def link skillString          String
hi def link skillSpecialChar     SpecialChar

" 7. Comments & Documentation
syntax region skillComment       start="/\*" end="\*/"
syntax match skillComment        ";.*"
syntax match skillCommentError   "\*/"
hi def link skillComment         Comment
hi def link skillCommentError    Error

" 8. Symbols & Variables
syntax match skillVarArg         "\c@\{1,2}[a-z0-9?!\-_+*.=<>#$]\+"
syntax match skillSymbol         "\c['`]\{1,2}[a-z0-9?!\-_+*.=<>#$]\+"
hi def link skillVarArg          Special
hi def link skillSymbol          Special

" 9. Predefined Functions (DFII & Built-ins)
syntax match skillFunction       "\<[a-z][a-zA-Z0-9_]*(\@="
syntax match skillDFIIFunction "\<\%(awv\|cdf\|ccp\|db\|dd\|de\|df\|dr\|fam\|gdm\|ge\|hi\|le\|pc\|tc\|tech\)[A-Z]\w*(\@="
hi def link skillFunction        Function
hi def link skillDFIIFunction    Identifier

let b:current_syntax = "skill"
