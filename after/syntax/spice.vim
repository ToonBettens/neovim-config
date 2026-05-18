" Vim/Neovim syntax file
" Language: SPICE / HSPICE / CDL Netlist (experimental)

if exists('b:current_syntax')
  finish
endif

" SPICE is case-insensitive
syntax case ignore

" ============================================================================
" Synchronization
" ============================================================================
syntax sync minlines=200
syntax sync match spiceSync grouphere NONE /^\.ends\>/

" ============================================================================
" Strings
" ============================================================================
syntax region spiceString start=/"/ skip=/\\./ end=/"/ contains=@Spell
syntax region spiceString start=/'/ skip=/\\./ end=/'/ contains=@Spell

" ============================================================================
" Numbers
" ============================================================================
syntax match spiceNumber /\<\d\+\.\?\d*\%([eE][+-]\?\d\+\)\?\%(meg\|mil\|[TGKMkunpfac]\)\?\>/
syntax match spiceNumber /\.\d\+\%([eE][+-]\?\d\+\)\?\%(meg\|mil\|[TGKMkunpfac]\)\?\>/

" ============================================================================
" Operators & Delimiters
" ============================================================================
syntax match spiceOperator  /[-+*\/<>?~^&|!]/
syntax match spiceOperator  /\*\*/
syntax match spiceAssign    /=/
syntax match spiceDelimiter /[{}\[\](),;:]/

" ============================================================================
" Mathematical functions
" ============================================================================
syntax keyword spiceMathFunc
      \ abs acos acosh asin asinh atan atan2 atanh
      \ ceil cos cosh exp floor fmod hypot int
      \ log log10 max min pow pwr real
      \ sin sinh sqrt tan tanh

" ============================================================================
" Conditionals
" ============================================================================
syntax keyword spiceConditional if elseif else endif

" ============================================================================
" Dot-commands
" ============================================================================

" Structural
syntax match spiceStructure /\.subckt\>/  nextgroup=spiceSubcktName skipwhite
syntax match spiceStructure /\.ends\>/    nextgroup=spiceSubcktName skipwhite
syntax match spiceStructure /\.eom\>/
syntax match spiceStructure /\.model\>/   nextgroup=spiceModelName  skipwhite
syntax match spiceStructure /\.malias\>/
syntax match spiceStructure /\.macro\>/
syntax match spiceStructure /\.include\>/
syntax match spiceStructure /\.lib\>/
syntax match spiceStructure /\.endl\>/
syntax match spiceStructure /\.del\s\+lib\>/

" Model type keywords (appear after .model <name>)
syntax keyword spiceModelType
      \ nmos pmos npn pnp d njf pjf
      \ nmos1 pmos1 bsim1 bsim2 bsim3 bsim4
      \ r c l

syntax match spiceSubcktName /\<[A-Za-z_][A-Za-z0-9_]*\>/ contained
syntax match spiceModelName  /\<[A-Za-z_][A-Za-z0-9_]*\>/
      \ contained nextgroup=spiceModelType skipwhite

" Analysis
syntax match spiceAnalysis /\.ac\>/
syntax match spiceAnalysis /\.dc\>/
syntax match spiceAnalysis /\.dcmatch\>/
syntax match spiceAnalysis /\.disto\>/
syntax match spiceAnalysis /\.fft\>/
syntax match spiceAnalysis /\.four\>/
syntax match spiceAnalysis /\.lin\>/
syntax match spiceAnalysis /\.net\>/
syntax match spiceAnalysis /\.noise\>/
syntax match spiceAnalysis /\.op\>/
syntax match spiceAnalysis /\.pat\>/
syntax match spiceAnalysis /\.pz\>/
syntax match spiceAnalysis /\.sp\>/
syntax match spiceAnalysis /\.ss\>/
syntax match spiceAnalysis /\.tran\>/
syntax match spiceAnalysis /\.tf\>/
syntax match spiceAnalysis /\.sens\>/
syntax match spiceAnalysis /\.pss\>/
syntax match spiceAnalysis /\.pac\>/
syntax match spiceAnalysis /\.pnoise\>/
syntax match spiceAnalysis /\.hb\>/
syntax match spiceAnalysis /\.xf\>/
syntax match spiceAnalysis /\.stb\>/
syntax match spiceAnalysis /\.montecarlo\>/

" Setup & control
syntax match spiceSetup /\.data\>/
syntax match spiceSetup /\.enddata\>/
syntax match spiceSetup /\.global\>/
syntax match spiceSetup /\.ic\>/
syntax match spiceSetup /\.nodeset\>/
syntax match spiceSetup /\.option\>/
syntax match spiceSetup /\.options\>/
syntax match spiceSetup /\.param\>/
syntax match spiceSetup /\.parameters\>/
syntax match spiceSetup /\.temp\>/
syntax match spiceSetup /\.load\>/
syntax match spiceSetup /\.dcvolt\>/
syntax match spiceSetup /\.connect\>/
syntax match spiceSetup /\.alter\>/
syntax match spiceSetup /\.altergroup\>/
syntax match spiceSetup /\.vary\>/

" Output
syntax match spiceOutput /\.biaschk\>/
syntax match spiceOutput /\.dout\>/
syntax match spiceOutput /\.graph\>/
syntax match spiceOutput /\.measure\>/
syntax match spiceOutput /\.meas\>/
syntax match spiceOutput /\.plot\>/
syntax match spiceOutput /\.print\>/
syntax match spiceOutput /\.probe\>/
syntax match spiceOutput /\.save\>/
syntax match spiceOutput /\.stim\>/
syntax match spiceOutput /\.width\>/

" Library management
syntax match spiceLibMgmt /\.protect\>/
syntax match spiceLibMgmt /\.unprotect\>/
syntax match spiceLibMgmt /\.prot\>/
syntax match spiceLibMgmt /\.unprot\>/

" ============================================================================
" Source functions (appear inside element value expressions)
" ============================================================================
syntax keyword spiceSourceFunc
      \ sin pulse pwl exp sffm am
      \ r d s port

" ============================================================================
" Statements  (element / instance lines)
" ============================================================================

" Body cluster — everything that may appear inside a statement
syntax cluster spiceStmtBody
      \ contains=spiceStmtPortList,spiceModelRef,
               \spiceParam,spiceNumber,spiceString,
               \spiceOperator,spiceAssign,spiceDelimiter,
               \spiceMathFunc,spiceSourceFunc,spiceConditional,
               \spiceComment

" Element statement regions — one per element class so each gets its own
" highlight group. matchgroup= colours only the opening label token.
"
" Passive elements: R, C, L, K
syntax region spiceElemPassive
      \ matchgroup=spiceElemPassiveLabel
      \ start=/^\s*[rclkRCLK]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" Independent sources: V, I
syntax region spiceElemSource
      \ matchgroup=spiceElemSourceLabel
      \ start=/^\s*[viVI]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" Controlled sources: E, F, G, H
syntax region spiceElemControlled
      \ matchgroup=spiceElemControlledLabel
      \ start=/^\s*[efghEFGH]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" Semiconductors: M (MOSFET), Q (BJT), D (diode), J (JFET)
syntax region spiceElemSemi
      \ matchgroup=spiceElemSemiLabel
      \ start=/^\s*[mqdjMQDJ]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" Subcircuit instances: X
syntax region spiceElemInst
      \ matchgroup=spiceElemInstLabel
      \ start=/^\s*[xX]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" Catch-all for any other element letters (T, U, W, Y, Z, ...)
syntax region spiceElemOther
      \ matchgroup=spiceElemOtherLabel
      \ start=/^\s*[a-zA-Z]\S*/
      \ end=/$/
      \ contains=@spiceStmtBody

" '+' continuation line — same body, matchgroup colours the '+' marker
syntax region spiceStmtPlus
      \ matchgroup=spiceContinuation
      \ start=/^\s*+/
      \ end=/$/
      \ contains=@spiceStmtBody

" ============================================================================
" Inside a statement
" ============================================================================

" Port / net list in parentheses (CDL style subcircuit calls use parens)
" skip handles + continuation splitting across the port list
syntax region spiceStmtPortList matchgroup=spicePortBrackets
      \ start="(" end=")"
      \ skip=/\n\s*+/
      \ contained
      \ nextgroup=spiceModelRef skipwhite
      \ contains=spiceNet,spiceNumber,spiceContinuation

" Model / master reference — the non-prefixed name token after nets
syntax match spiceModelRef /\<[A-Za-z_][A-Za-z0-9_]*\>/ contained

" Parameter assignment LHS   name=
syntax match spiceParam /\<[A-Za-z_][A-Za-z0-9_]*\ze\s*=/ contained

" Net names — leading digit allowed (0 = gnd is universal in SPICE)
syntax match spiceNet /\<[A-Za-z0-9_][A-Za-z0-9_!#$%.]*\>/ contained

" ============================================================================
" Comments
" ============================================================================
syntax match spiceComment       /^\s*\*.*/     contains=@Spell,spiceTodo
syntax match spiceComment       /\$.*/         contains=@Spell,spiceTodo

" ============================================================================
" Highlighting Links
" ============================================================================
highlight default link spiceString          String
highlight default link spiceNumber          Number

highlight default link spiceOperator        Operator
highlight default link spiceAssign          Operator
highlight default link spiceDelimiter       Delimiter

highlight default link spiceConditional     Conditional
highlight default link spiceMathFunc        Function
highlight default link spiceSourceFunc      Function

highlight default link spiceStructure       Keyword
highlight default link spiceAnalysis        Type
highlight default link spiceSetup           Keyword
highlight default link spiceOutput          Statement
highlight default link spiceLibMgmt         Keyword

highlight default link spiceSubcktName      Identifier
highlight default link spiceModelName       Identifier
highlight default link spiceModelType       StorageClass

highlight default link spiceElemPassiveLabel    Define
highlight default link spiceElemSourceLabel     Define
highlight default link spiceElemControlledLabel Define
highlight default link spiceElemSemiLabel       Define
highlight default link spiceElemInstLabel       Define
highlight default link spiceElemOtherLabel      Define

highlight default link spiceContinuation    Special
highlight default link spicePortBrackets    PreProc
highlight default link spiceNet             PreProc
highlight default link spiceModelRef        Function
highlight default link spiceParam           Special

highlight default link spiceHeaderComment   SpecialComment
highlight default link spiceComment         Comment


let b:current_syntax = 'spice'
