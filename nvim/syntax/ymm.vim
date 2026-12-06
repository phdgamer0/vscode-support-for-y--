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
syn match ymmSection /#\s*\(public\|private\|protected\)\s*:/

" ---- generic names first (later definitions win at the same position) ----
syn match ymmIdent /\<\h\w*\>/
syn match ymmCall  /\<\h\w*\ze\s*(/
syn match ymmTypeName /\<\u\w*\l\w*\>/
syn match ymmConstCaps /\<\u[A-Z0-9_]\+\>/
syn match ymmError /\<\u\w*Error\>/

" ---- numbers ----
syn match ymmNumber /\(\w\)\@<!\(\d[0-9_]*\(\.\.\@!\d*[0-9_]*\)\=\|\(\.\|\w\)\@<!\.\d[0-9_]*\)\([eE][+-]\=\d\+\)\=[fF]\=\w\@!/
syn match ymmNumber /\<0[xX][0-9a-fA-F_]\+\>/
syn match ymmNumber /\<0[bB][01_]\+\>/
syn match ymmNumber /\<0[oO][0-7_]\+\>/

" ---- keywords ----
syn keyword ymmKeyword if elif else switch case then default do for while skip try catch finally throw return break continue omit assert
syn keyword ymmImport import from as
syn keyword ymmWordOp and or not nand nor xor nxor is in
syn keyword ymmStorage let define class const cached inherits public private protected delete
syn keyword ymmFunctionKw function lambda
syn keyword ymmConstant true false None NoType
syn keyword ymmSelf self super obj

" ---- types and built-ins ----
syn match ymmType /\<\(int\|float\|str\|string\|bool\|bigint\|list\|set\|dict\|dictionary\|tuple\|vector\|range\|pair\|object\|file\|function\|lambda\)\>\(\s*(\)\@!/
syn match ymmBuiltin /\<\(print\|println\|input\|range\|length\|typeof\|max\|min\|sum\|swap\|exit\|zip\|cppCompile\|isConst\|isLocked\|int\|float\|string\|bool\|bigint\|list\|set\|dict\|tuple\|vector\|pair\)\>\ze\s*(/
syn keyword ymmStdlib Math Os Time Random Regex Serial System Events FileStream Enum

" ---- definition names ----
syn match ymmClassDef /\(\<define\s\+class\s\+\)\@<=\h\w*/
syn match ymmInherited /\(\<inherits\s\+\)\@<=\h\w*/
syn match ymmFuncDef /\(\<define\s\+\%(\%(cached\|lambda\|const\)\s\+\)*function\s\+\)\@<=\h\w*/
syn match ymmVarDecl /\(\<let\s\+\%(const\s\+\)\=\%(\%(self\|obj\)\.\)\=\)\@<=\h\w*/

syn match ymmMagic /\<__\w\+__\>/

" ---- operators ----
syn match ymmOperator /->\|\.\.\.\=\|&&=\|||=\|\^\^=\|!!=\|<<=\|>>=\|:=\|+=\|-=\|\*\*=\|\/\/=\|\*=\|\/=\|%=\|&=\||=\|\^=\|===\|!==\|==\|!=\|<=\|>=\|&&\|||\|\^\^\|!!\|<<\|>>\|++\|--\|\*\*\|\/\/\|[-+*/%<>=&|^!]/
syn match ymmRef /[@$]\ze[A-Za-z_(\[{]/

" ---- macros: after the operators, which would otherwise take the leading << ----
syn match ymmMacro /<<replace>>\s*"[^"]*"\s*with\s*"[^"]*"/ contains=ymmMacroKw,ymmStringPlain
syn match ymmMacroKw /<<replace>>\|\<with\>/ contained
syn region ymmStringPlain start=/"/ end=/"/ contained

" ---- strings (after identifiers: the f prefix is not an identifier) ----
syn match  ymmEscape /\\\(x\x\x\|\o\{1,3}\|.\)/ contained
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
hi def link ymmSection      StorageClass
hi def link ymmMacro        PreProc
hi def link ymmMacroKw      PreProc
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
hi def link ymmEscape       SpecialChar
hi def link ymmBraceEsc     SpecialChar
hi def link ymmString       String
hi def link ymmFString      String
hi def link ymmInterpDelim  Delimiter
hi def link ymmFormatSpec   Special

let b:current_syntax = "ymm"
