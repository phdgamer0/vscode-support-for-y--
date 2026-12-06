; y-- highlights for the token-level grammar in tree-sitter-ymm (used for code in hover and completion docs).
; Later patterns win over earlier ones on the same text.

(identifier) @variable
((identifier) @type (#match? @type "^[A-Z]"))
((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))
((identifier) @type.builtin
  (#any-of? @type.builtin "int" "float" "str" "string" "bool" "bigint" "list" "set" "dict" "tuple" "vector" "range" "pair" "object" "num" "any"))
((identifier) @function.call . "(")
((identifier) @function.builtin . "("
  (#any-of? @function.builtin "print" "println" "input" "range" "length" "typeof" "max" "min" "sum" "swap" "exit" "zip"))
((identifier) @module . "." (#match? @module "^[A-Z]"))
("." . (identifier) @property)
("." . (identifier) @function.method.call . "(")
((identifier) @constant.builtin (#match? @constant.builtin "^__[a-z_]+__$"))

["function" "lambda"] @keyword.function
["define" "let" "class" "const" "cached" "inherits" "public" "private" "protected" "delete"] @keyword
["if" "elif" "else" "switch" "case" "then" "default"] @keyword.conditional
["for" "while" "do" "skip" "break" "continue" "omit"] @keyword.repeat
["try" "catch" "finally" "throw" "assert"] @keyword.exception
"return" @keyword.return
["import" "from" "as"] @keyword.import
["and" "or" "not" "nand" "nor" "xor" "nxor" "is" "in"] @keyword.operator
["true" "false"] @boolean
["None" "NoType"] @constant.builtin
["self" "super"] @variable.builtin

(section) @keyword.modifier
(comment) @comment @spell
(string) @string
(number) @number
(operator) @operator
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["," ":" "." ";"] @punctuation.delimiter
