; y-- highlights for the token-level grammar in tree-sitter-ymm (used for code in hover and completion docs).
; Later patterns win over earlier ones on the same text.

(identifier) @variable
((identifier) @type (#match? @type "^[A-Z]"))
((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))
((identifier) @type.builtin
  (#any-of? @type.builtin "int" "float" "str" "string" "bool" "bigint" "list" "set" "dict" "tuple" "vector" "range" "pair" "object" "num" "any" "bytes" "byte" "float32" "float64"
    "int8" "int16" "int32" "int64" "uint8" "uint16" "uint32" "uint64" "NoType"
    "stack_array" "span" "bitset" "ordered_map" "ptr" "owned_str" "callback" "json" "iter"
    "c_char" "c_uchar" "c_short" "c_ushort" "c_int" "c_uint" "c_long" "c_ulong" "c_longlong" "c_ulonglong" "c_size" "c_ssize" "c_wchar" "c_float" "c_double"))
((identifier) @function.call . "(")
((identifier) @function.builtin . "("
  (#any-of? @function.builtin "print" "println" "input" "range" "length" "typeof" "max" "min" "sum" "swap" "exit" "zip" "eprint" "eprintln" "abs" "round" "clamp" "divmod" "all" "any" "chr" "ord" "enumerate" "repr" "reversed" "sorted"))
((identifier) @module . "." (#match? @module "^[A-Z]"))
("." . (identifier) @property)
("." . (identifier) @function.method.call . "(")
; concurrency and FFI words are plain identifiers in the generated parser (no regeneration needed)
((identifier) @keyword (#any-of? @keyword "spawn" "select" "when" "after" "detached" "extern" "has" "errno" "retained" "packed" "align" "struct"))
((identifier) @keyword . (identifier) @constant.builtin (#eq? @keyword "at") (#any-of? @constant.builtin "low" "normal" "high"))
((identifier) @type.builtin (#any-of? @type.builtin "Channel" "Mutex" "RwLock" "Atomic" "Task" "Thread"))
("#" . (identifier) @keyword.directive (#any-of? @keyword.directive "module" "constraint"))
; a method or field named like a keyword (`s.after("x")`, `xs.select(f)`) stays a property
("." . (identifier) @property)
("." . (identifier) @function.method.call . "(")
((identifier) @constant.builtin (#match? @constant.builtin "^__[a-z_]+__$"))
((identifier) @variable.builtin
  (#match? @variable.builtin "^__(var_names|ordered_var_names|ordered_var_pairs|var_reverse_pairs|var_values|var_pairs|var_count|variable_names|variable_pairs|function_names|function_count|all_names|all_count|class_name|parents|mro|super|fields)__$"))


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
(macro) @keyword.directive
(capture_list) @keyword.directive
(pragma) @keyword.directive
(comment) @comment @spell
(string) @string
(number) @number
(operator) @operator
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["," ":" "." ";"] @punctuation.delimiter
; `let weak self.x` / `let acyclic obj.x`: modifiers only here, elsewhere ordinary names
("let" . (identifier) @keyword.modifier . "self" (#any-of? @keyword.modifier "weak" "acyclic"))
("const" . (identifier) @keyword.modifier . "self" (#any-of? @keyword.modifier "weak" "acyclic"))
("let" . (identifier) @keyword.modifier . (identifier) @_o (#any-of? @keyword.modifier "weak" "acyclic") (#eq? @_o "obj"))
("const" . (identifier) @keyword.modifier . (identifier) @_o (#any-of? @keyword.modifier "weak" "acyclic") (#eq? @_o "obj"))
; named argument `f(%name = value)`: the % right after ( or , and a name and =; `a %b` stays modulo
(["(" ","] . (operator) @operator . (identifier) @variable.parameter . (operator) @_eq (#eq? @operator "%") (#eq? @_eq "="))
