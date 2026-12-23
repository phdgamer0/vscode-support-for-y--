" Vim syntax file for y-- (.ymm). Mirrors ymm.tmLanguage.json of the VS Code extension.
if exists("b:current_syntax")
  finish
endif

syn case match

" ---- comments: ~ to end of line, `block`, shebang ----
syn keyword ymmTodo contained TODO FIXME XXX NOTE
syn match   ymmComment /\~.*$/ contains=ymmTodo
syn region  ymmComment start=/`/ end=/`/ contains=ymmTodo
syn match   ymmShebang /\%^#!.*$/

" ---- pragmas, access sections, macros ----
syn match ymmPragma /^\s*#mode\s*=\s*\(strict\|dynamic\)\>/ contains=ymmPragmaMode
syn match ymmPragmaMode /\(=\s*\)\@<=\(strict\|dynamic\)/ contained
syn match ymmPragma /^\s*#module\>\(\s\+\h\w*\)\=/ contains=ymmModuleName
syn match ymmModuleName /\(#module\s\+\)\@<=\h\w*/ contained
syn match ymmPragma /^\s*#constraint\s\+\h\w*/ contains=ymmModuleName
syn match ymmSection /#\s*\(public\|private\|protected\)\s*:/

" ---- generic names first (later definitions win at the same position) ----
syn match ymmIdent /\<\h\w*\>/
syn match ymmCall  /\<\h\w*\ze\s*(/
syn match ymmTypeName /\<\u\w*\l\w*\>/
syn match ymmConstCaps /\<\u[A-Z0-9_]\+\>/
syn match ymmError /\<\u\w*Error\>/

" ---- numbers ----
syn match ymmNumber /\(\w\)\@<!\(\d[0-9_]*\(\.\.\@!\d*[0-9_]*\)\=\|\(\.\|\w\)\@<!\.\d[0-9_]*\)\([eE][+-]\=\d\+\)\=\(\([iu]\(8\|16\|32\|64\)\|f\(32\|64\)\)\|[fF]\)\=\w\@!/
syn match ymmNumber /\<0[xX][0-9a-fA-F_]\+\([iu]\(8\|16\|32\|64\)\|f\(32\|64\)\)\=\>/
syn match ymmNumber /\<0[bB][01_]\+\([iu]\(8\|16\|32\|64\)\|f\(32\|64\)\)\=\>/
syn match ymmNumber /\<0[oO][0-7_]\+\([iu]\(8\|16\|32\|64\)\|f\(32\|64\)\)\=\>/

" ---- keywords ----
syn keyword ymmKeyword if elif else switch case then default do for while skip try catch finally throw return break continue omit assert
syn keyword ymmImport import from as
syn keyword ymmWordOp and or not nand nor xor nxor is in
syn keyword ymmStorage let define class const cached inherits public private protected delete
syn keyword ymmFunctionKw function lambda
syn keyword ymmConstant true false None NoType
syn match   ymmConcurrency /\(\.\s*\)\@<!\<\(spawn\|select\|when\|after\|detached\)\>/
syn match   ymmConcurrency /\(\.\s*\)\@<!\<at\ze\s\+\(low\|normal\|high\)\>/
syn keyword ymmPriority low normal high contained
syn match   ymmPrioWord /\<at\s\+\zs\(low\|normal\|high\)\>/
syn match   ymmFfi /\(\.\s*\)\@<!\<\(extern\|has\|errno\|retained\|packed\|align\)\>/
syn match   ymmFfi /\(\<extern\s\+\)\@<=struct\>/
syn keyword ymmSelf self super obj

" ---- types and built-ins ----
syn match ymmType /\<\(int\|float\|str\|string\|bool\|bigint\|any\|bytes\|class\|int8\|int16\|int32\|int64\|uint8\|uint16\|uint32\|uint64\|byte\|float32\|float64\|stack_array\|span\|bitset\|ordered_map\|ptr\|owned_str\|callback\|num\|json\|iter\|c_char\|c_uchar\|c_short\|c_ushort\|c_int\|c_uint\|c_long\|c_ulong\|c_longlong\|c_ulonglong\|c_size\|c_ssize\|c_wchar\|c_float\|c_double\|list\|set\|dict\|dictionary\|tuple\|vector\|range\|pair\|object\|file\|function\|lambda\)\>\(\s*(\)\@!/
syn match ymmBuiltin /\<\(bytes\|int8\|int16\|int32\|int64\|uint8\|uint16\|uint32\|uint64\|byte\|float32\|float64\|print\|println\|input\|range\|length\|typeof\|max\|min\|sum\|swap\|exit\|zip\|eprint\|eprintln\|abs\|round\|clamp\|divmod\|all\|any\|chr\|ord\|enumerate\|repr\|reversed\|sorted\|cppCompile\|isConst\|isLocked\|int\|float\|string\|bool\|bigint\|list\|set\|dict\|tuple\|vector\|pair\)\>\ze\s*(/
syn keyword ymmStdlib Math Os Time Random Regex Serial System Events FileStream Enum Process Hash Encoding Csv Json Itertools Collections Ffi Socket
syn keyword ymmStdlib Deque DefaultDict OrderedMap CappedList BitSet FixedArray Date DateTime TimeDelta Generator Channel Mutex RwLock Atomic Task Thread
syn match ymmBuiltin /\<\(yield\|sleep\|current_task\|datetime_now\|datetime_at\|datetime_parse\|datetime_parse_iso\)\>\ze\s*(/

" ---- definition names ----
syn match ymmClassDef /\(\<define\s\+class\s\+\)\@<=\h\w*/
syn match ymmInherited /\(\<inherits\s\+\)\@<=\h\w*/
syn match ymmFuncDef /\(\<define\s\+\%(\%(cached\|lambda\|const\)\s\+\)*function\s\+\)\@<=\h\w*/
syn match ymmVarDecl /\(\<let\s\+\%(const\s\+\)\=\%(\%(self\|obj\)\.\)\=\)\@<=\h\w*/

syn match ymmMagic /\<__\w\+__\>/
syn match ymmReflect /\<__\(var_names\|ordered_var_names\|ordered_var_pairs\|var_reverse_pairs\|var_values\|var_pairs\|var_count\|variable_names\|variable_pairs\|function_names\|function_count\|all_names\|all_count\|class_name\|parents\|mro\|super\|fields\)__\>/

" ---- field modifiers: `let weak self.x`, `let acyclic obj.x`; anywhere else these are ordinary names ----
syn match ymmFieldMod /\(\<let\s\+\%(const\s\+\)\=\)\@<=\(weak\|acyclic\)\>\ze\s\+\(self\|obj\)\s*\./

" ---- operators ----
syn match ymmOperator /->\|\.\.\.\=\|&&=\|||=\|\^\^=\|!!=\|<<=\|>>=\|:=\|+=\|-=\|\*\*=\|\/\/=\|\*=\|\/=\|%=\|&=\||=\|\^=\|===\|!==\|==\|!=\|<=\|>=\|&&\|||\|\^\^\|!!\|<<\|>>\|++\|--\|\*\*\|\/\/\|[-+*/%<>=&|^!]/
" named argument `f(%name = value)`: the % counts only at the start of an argument (after ( or , or at a line start), a % between operands is modulo
syn match ymmNamedArg /\%(^\|[(,]\)\s*\zs%\h\w*\ze\s*=\%(=\)\@!/
syn match ymmRef /[@$]\ze[A-Za-z_(\[{]/
syn match ymmConstMode /[@$]\zsconst\>/

" ---- macros: after the operators, which would otherwise take the leading << ----
syn match ymmMacroKw /<<\(import\|if\|elif\|else\|endif\|ifdef\|ifndef\|endifdef\|engrave\)>>/
syn match ymmCapture /\w\@<=<<[ \t@$*[:alnum:]_,]*>>/ contains=ymmRef,ymmConstMode
syn match ymmMacro /<<replace>>\s*"[^"]*"\s*with\s*"[^"]*"/ contains=ymmMacroKw,ymmStringPlain
syn match ymmMacroKw /<<replace>>\|\<with\>/ contained
syn region ymmStringPlain start=/"/ end=/"/ contained

" ---- strings (after identifiers: the f prefix is not an identifier) ----
syn match  ymmEscape /\\\(x\x\x\|\o\{1,3}\|.\)/ contained
syn region ymmBytes start=/\<b"/ end=/"/ contains=ymmEscape
syn region ymmBytes start=/\<b'/ end=/'/ contains=ymmEscape
syn region ymmString start=/"/ end=/"/ contains=ymmEscape
syn region ymmString start=/'/ end=/'/ contains=ymmEscape
syn region ymmFString start=/\<[fF]"/ end=/"/ contains=ymmEscape,ymmInterp,ymmBraceEsc
syn region ymmFString start=/\<[fF]'/ end=/'/ contains=ymmEscape,ymmInterp,ymmBraceEsc
syn region ymmInterp matchgroup=ymmInterpDelim start=/{/ end=/}/ contained contains=ymmInterp,ymmFormatSpec,ymmString,ymmFString,ymmCall,ymmIdent,ymmTypeName,ymmConstCaps,ymmError,ymmMagic,ymmNumber,ymmKeyword,ymmWordOp,ymmConstant,ymmSelf,ymmType,ymmBuiltin,ymmStdlib,ymmOperator,ymmRef,ymmImport,ymmStorage,ymmFunctionKw
syn match  ymmFormatSpec /:[^{}"'\[\]()]*\ze}/ contained
syn match  ymmBraceEsc /{{\|}}/ contained

hi def link ymmComment      Comment
hi def link ymmTodo         Todo
hi def link ymmShebang      PreProc
hi def link ymmPragma       PreProc
hi def link ymmPragmaMode   Constant
hi def link ymmModuleName Identifier
hi def link ymmConcurrency Keyword
hi def link ymmPrioWord Constant
hi def link ymmFfi StorageClass
hi def link ymmSection      StorageClass
hi def link ymmMacro        PreProc
hi def link ymmMacroKw      PreProc
hi def link ymmCapture      PreProc
hi def link ymmReflect      Special
hi def link ymmConstMode    StorageClass
hi def link ymmBytes        String
hi def link ymmStringPlain  String
hi def link ymmCall         Function
hi def link ymmTypeName     Type
hi def link ymmConstCaps    Constant
hi def link ymmError        Type
hi def link ymmMagic        Special
hi def link ymmNumber       Number
hi def link ymmKeyword      Keyword
hi def link ymmImport       Include
hi def link ymmWordOp       Operator
hi def link ymmStorage      StorageClass
hi def link ymmFunctionKw   Structure
hi def link ymmConstant     Boolean
hi def link ymmSelf         Identifier
hi def link ymmType         Type
hi def link ymmBuiltin      Function
hi def link ymmStdlib       Type
hi def link ymmClassDef     Typedef
hi def link ymmInherited    Typedef
hi def link ymmFuncDef      Function
hi def link ymmVarDecl      Identifier
hi def link ymmOperator     Operator
hi def link ymmRef          Operator
hi def link ymmFieldMod     StorageClass
hi def link ymmNamedArg     Special
hi def link ymmEscape       SpecialChar
hi def link ymmBraceEsc     SpecialChar
hi def link ymmString       String
hi def link ymmFString      String
hi def link ymmInterpDelim  Delimiter
hi def link ymmFormatSpec   Special

let b:current_syntax = "ymm"
