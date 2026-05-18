" Vim/Neovim syntax file
" Language: Cadence Spectre Netlist

if exists('b:current_syntax')
  finish
endif

syntax case match

" ============================================================================
" Synchronization
" ============================================================================
syntax sync minlines=200
syntax sync match spectreSync grouphere NONE /^\s*ends\>/

" ============================================================================
" Strings
" ============================================================================
syntax region spectreString start=/"/ skip=/\\./ end=/"/ contains=@Spell
syntax region spectreString start=/'/ skip=/\\./ end=/'/ contains=@Spell

" ============================================================================
" Numbers
" ============================================================================
syntax match spectreNumber /\<\d\+\.\?\d*\%([eE][+-]\?\d\+\)\?\%(meg\|mil\|[TGMKkmunpfac]\)\?\>/
syntax match spectreNumber /\.\d\+\%([eE][+-]\?\d\+\)\?\%(meg\|mil\|[TGMKkmunpfac]\)\?\>/
syntax match spectreNumber /\<0x\x\+\>/
syntax match spectreNumber /\<0b[01]\+\>/
syntax match spectreNumber /\<0o\o\+\>/

" ============================================================================
" Operators & Delimiters
" ============================================================================
syntax match spectreOperator  /[-+*\/<>?~^&|!]/
syntax match spectreOperator  /\*\*/
syntax match spectreAssign    /=/
syntax match spectreDelimiter /[{}\[\](),;:]/

" ============================================================================
" Mathematical functions & Physical / Math constants
" ============================================================================
syntax keyword spectreMathFunc
      \ abs acos acosh asin asinh atan atan2 atanh
      \ ceil cos cosh exp floor fmod hypot int
      \ log log10 max min pow pwr real
      \ sin sinh sqrt tan tanh

syntax keyword spectreConstant
      \ M_1_PI M_2_PI M_2_SQRTPI M_DEGPERRAD
      \ M_E M_LN10 M_LN2 M_LOG10E M_LOG2E
      \ M_PI M_PI_2 M_PI_4 M_SQRT1_2 M_SQRT2 M_TWO_PI
      \ P_C P_CELSIUS0 P_EPS0 P_H P_K P_Q P_U0

" ============================================================================
" Control-flow
" ============================================================================
syntax keyword spectreConditional if then else for

" ============================================================================
" Statement-level keywords
" ============================================================================
syntax keyword spectreKeyword
      \ global
      \ statistics altergroup alter vary truncate correlate
      \ ic nodeset save sens plot print return
      \ export inline local march paramset
      \ simulator

" ============================================================================
" Structural block keywords
" ============================================================================
syntax keyword spectreStructureKw function include ahdl_include pspice_include

" subckt <name> ( <ports> )
syntax keyword spectreStructureKw subckt nextgroup=spectreSubcktName skipwhite
syntax match   spectreSubcktName  /\<[A-Za-z_][A-Za-z0-9_]*\>/
      \ contained nextgroup=spectreSubcktPorts skipwhite
syntax region  spectreSubcktPorts matchgroup=spectrePortBrackets
      \ start="(" end=")"
      \ skip=/\\\n\|\n\s*+/
      \ contained contains=spectrePort,spectreContinuation

" ends [name]
syntax keyword spectreStructureKw ends nextgroup=spectreSubcktName skipwhite

" model <name> <type>
syntax keyword spectreStructureKw model nextgroup=spectreModelName skipwhite
syntax match   spectreModelName   /\<[A-Za-z_][A-Za-z0-9_]*\>/
      \ contained nextgroup=spectreModelType skipwhite
syntax match   spectreModelType   /\<[A-Za-z_][A-Za-z0-9_]*\>/
      \ contained

" library / section ... endlibrary / endsection
syntax keyword spectreStructureKw library section nextgroup=spectreBlockName skipwhite
syntax keyword spectreStructureKw endlibrary endsection
syntax match   spectreBlockName   /\<[A-Za-z_][A-Za-z0-9_]*\>/ contained

" parameters <name>=<val> ...
syntax keyword spectreStructureKw parameters

" ============================================================================
" Statements (instance lines and analysis lines)
" ============================================================================

" Cluster of everything that may appear inside a statement body
syntax cluster spectreStmtBody
      \ contains=spectreStmtPortList,spectreMasterOrAnalysis,
               \spectreParameter,spectreNumber,spectreString,
               \spectreOperator,spectreAssign,spectreDelimiter,
               \spectreMathFunc,spectreConstant,spectreConditional,
               \spectreBackslashEsc,spectreComment

" The main statement region — covers backslash continuation transparently
syntax region spectreStmt
      \ matchgroup=spectreStmtLabel
      \ start=/^\s*\<[A-Za-z_][A-Za-z0-9_]*\>/
      \ skip=/\\\n/
      \ end=/$/
      \ contains=@spectreStmtBody

" '+' continuation opener — starts a continuation block on its own line
syntax region spectreStmtPlus
      \ matchgroup=spectreContinuation
      \ start=/^\s*+/
      \ skip=/\\\n/
      \ end=/$/
      \ contains=@spectreStmtBody

" Backslash at end-of-line (the continuation marker itself)
syntax match spectreBackslashEsc /\\$/ contained

" Port list inside a statement  ( net net ... )
syntax region spectreStmtPortList matchgroup=spectrePortBrackets
      \ start="(" end=")"
      \ skip=/\\\n\|\n\s*+/
      \ contained
      \ nextgroup=spectreMasterOrAnalysis skipwhite
      \ contains=spectrePort,spectreNumber,spectreContinuation

" Position-2 token: cell master name or analysis type
syntax match spectreMasterOrAnalysis /\<[A-Za-z_][A-Za-z0-9_]*\>/ contained

syntax keyword spectreAnalysisType contained
      \ dc ac tran noise xf stb sp tdr sweep
      \ pss qpss pac qpac pxf qpxf pnoise qpnoise psp qpsp pstb
      \ hb hbac hbsp hbnoise
      \ dcmatch montecarlo devchrz optimize thermal
      \ check checklimit info shell

" Parameter LHS  name=
syntax match spectreParameter /\<[A-Za-z_][A-Za-z0-9_]*\ze\s*=/ contained

" Net / port names inside parentheses — leading digit allowed (e.g. 0 = gnd)
syntax match spectrePort /\<[A-Za-z0-9_][A-Za-z0-9_!#$%.]*\>/ contained

" ============================================================================
" Comments
" ============================================================================
syntax match spectreHeaderComment /\%1l^.*/  contains=@Spell
syntax match spectreComment       /^\s*\*.*/ contains=@Spell
syntax match spectreComment       /\/\/.*/   contains=@Spell
syntax match spectreComment       /;.*/      contains=@Spell

" ============================================================================
" Highlighting Links
" ============================================================================
highlight default link spectreString           String
highlight default link spectreNumber           Number

highlight default link spectreOperator         Operator
highlight default link spectreAssign           Operator
highlight default link spectreDelimiter        Delimiter

highlight default link spectreConditional      Conditional
highlight default link spectreKeyword          Keyword
highlight default link spectreStructureKw      Keyword

highlight default link spectreMathFunc         Function
highlight default link spectreConstant         Constant

highlight default link spectreSubcktName       Identifier
highlight default link spectreModelName        Identifier
highlight default link spectreModelType        StorageClass
highlight default link spectreBlockName        Identifier

highlight default link spectreStmtLabel        Identifier
highlight default link spectreContinuation     Special
highlight default link spectreBackslashEsc     Special
highlight default link spectrePortBrackets     PreProc
highlight default link spectrePort             PreProc
highlight default link spectreMasterOrAnalysis Function
highlight default link spectreAnalysisType     Type
highlight default link spectreParameter        Special
highlight default link spectreHeaderComment    Comment
highlight default link spectreComment          Comment


let b:current_syntax = 'spectre'
