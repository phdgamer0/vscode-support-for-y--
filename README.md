# y-- Language Support

Official Visual Studio Code extension for the **y--** programming language. This extension provides full language support, bringing a premium IDE experience to your `.ymm` files.

## ✨ Features

* **Advanced Syntax Highlighting:** Carefully tuned color mapping for keywords, functions, primitive types, classes, and variables.
* **Smart Typing:** Native auto-closing pairs for brackets `{}`, `[]`, `()`, vectors `<>`, and custom `y--` block comments.
* **Auto-Indentation:** Automatically handles indentation for control flow and access modifiers (`#public:`, `#private:`, `#protected:`).
* **Code Snippets:** Instantly generate boilerplate code using built-in Tab snippets.

## 🚀 Snippets Included

Type a prefix and press **Tab**:

| Prefix | Inserts |
| --- | --- |
| `main` | `define function main()` |
| `strict` | a `#mode=strict` file with a typed `main` |
| `fn`, `fnt` | a function; a function with parameter and result types |
| `lambda` | `define lambda function(...)` |
| `class`, `enum` | a class with the three access sections; an enum (`inherits Enum`) |
| `if`, `for`, `fori`, `while` | conditions and loops |
| `try`, `switch` | `try / catch / finally`; `switch` with `case` and `default` |
| `import`, `pl` | `import Name from Library`; `println(...)` |

## 📂 Examples

The `examples/` folder holds small programs that run on the current `ymm`:

* `hello.ymm`: the smallest program.
* `control_flow.ymm`: loops, conditions, `switch`.
* `collections.ymm`: lists, dicts, sets, tuples, comprehensions, lambdas.
* `classes.ymm`: access sections, inheritance, static fields, operators, errors.
* `enums_and_imports.ymm`: enums and library imports.
* `strict.ymm`: a `#mode=strict` program with types.
* `narrowing_and_macros.ymm`: unions and `is T as @const v` narrowing, `<<ifdef>>`/`<<replace>>` macros, closure captures, fixed-width numbers, bytes literals, reflection members.

## Editors and install

One repository, three editors. `VERSION` (one line) is shared by all of them.

| Editor | Folder | Gets |
| --- | --- | --- |
| VS Code | repo root | grammar, snippets, language configuration, `ymm-lsp` client |
| Neovim 0.10+ | `nvim/` | filetype, syntax, indent, `ymm-lsp` setup |
| Emacs 27+ | `emacs/` | `ymm-mode` (font-lock, indent), eglot and lsp-mode registration |

### With Yenv

```
yenv install editors
```

### By hand

**VS Code.** Build the package (needs node and npm) and install it:

```
npm install && npx tsc -p . && npx @vscode/vsce package
code --install-extension y-minus-minus-1.5.0.vsix
```

If packaging is not possible, run `npm install --omit=dev && npx tsc -p .` and copy the whole folder to `~/.vscode/extensions/y-minus-minus-1.5.0/`.

**Neovim.** Copy `nvim/` to `~/.local/share/nvim/site/pack/ymm/start/ymm/`. Optional, in `init.lua`:

```lua
require("ymm").setup({ path = "", libraryPaths = { "~/ylibs" }, diagnostics = { onType = true }, inlayHints = true, folds = true })
```

The plugin also builds a small tree-sitter parser (`nvim/tree-sitter-ymm`, compiled with `cc` into `parser/ymm.so`
on first start and after updates) so y-- code in hover and completion documentation is colored; buffers keep
`syntax/ymm.vim` plus the server's semantic tokens. `shiftwidth`/`expandtab` follow the `"format"` object of the
project's `ymm.json` (`indent_size`, `use_tabs`), the same settings `ymm-lsp` formats with (`vim.lsp.buf.format()`,
`gq`, or format on save in LazyVim).

`folds` (default on) folds blocks with the server's folding ranges (`za`, `zc`, `zR`, ...).

`inlayHints` (default on) shows inferred types and parameter names in gray; `:lua vim.lsp.inlay_hint.enable(false)` hides them.

On 0.11+ the folder also holds `lsp/ymm.lua`, so `vim.lsp.enable("ymm")` works without `setup`. `setup` starts the server only if `ymm-lsp` exists.

**Emacs.** Copy `emacs/` to `~/.emacs.d/ymm/` and add to the init file:

```elisp
(add-to-list 'load-path "~/.emacs.d/ymm")
(require 'ymm-mode)
```

Start the server with `M-x eglot` or `M-x lsp`. (This mode has not been run on a real Emacs yet.)

### Language server and settings

All three editors start `ymm-lsp` (stdio, no arguments), found on `PATH` and then at `~/.yenv/bin/ymm-lsp`. Without it, highlighting still works.

| Setting (VS Code) | Neovim `setup` key | Emacs variable | Meaning |
| --- | --- | --- | --- |
| `ymm.lsp.path` | `cmd` | `ymm-lsp-path` | the server binary |
| `ymm.path` | `path` | `ymm-compiler-path` | the `ymm` compiler |
| `ymm.libraryPaths` | `libraryPaths` | `ymm-library-paths` | library folders |
| `ymm.diagnostics.onType` | `diagnostics.onType` | `ymm-diagnostics-on-type` | check while typing |

## Highlighting covers

Comments (`~` and `` `block` ``, shebang), strings and f-strings with `{expr}` and `:format` parts and `{{ }}` escapes, bytes literals `b"..."`, escapes (`\n`, `\x41`, `\033`), numbers (hex, binary, octal, `_`, exponent, `f` suffix, fixed-width suffixes `255u8` `1.5f32` `0xFFu8`, leading dot), every keyword of the lexer (`skip`, `switch`, `case`, `cached`, `omit`, `as`, `and or not nand nor xor nxor is in`, ...), `true false None NoType`, `self super obj`, built-ins and library names, type names (`int float bool str bigint any bytes`, `int8` to `int64`, `uint8` to `uint64`, `byte`, `float32`, `float64`, `list set dict tuple vector function class object`), `===` `!==` `:=` `->` `..` `...` `?`, the bitwise `&& || ^^ !! << >>` and their assignments, the single logical `& | ^ !`, binding modes `@x` `$x` `@const x` (also in `as @const n`), `#mode=strict|dynamic`, `#public:` sections, macros (`<<import>> <<if>> <<elif>> <<else>> <<endif>> <<ifdef>> <<ifndef>> <<endifdef>> <<engrave>> <<replace>> "a" with "b"`), closure capture lists `<<@a, @const b, $c, d>>` (written right after `function`, no space before `<<`), reflection members (`__var_names__`, `__ordered_var_pairs__`, `__super__`, `__mro__`, ...), other dunder hooks, and the names after `define function`, `define class`, `inherits` and `let`.

Limit: Emacs cannot highlight a string quote nested inside an f-string `{...}`; Vim and VS Code can.

## Usage

Open any `.ymm` file. To run it, install `ymm` and call `ymm file.ymm`.

## 📝 Release Notes

### 1.5.0
* `let weak self.parent: Node | None = None` and `let acyclic self.next: ...`: `weak` / `acyclic` are colored as modifiers only after `let` (or `let const`) and before `self.` / `obj.`; `let weak = 3` and `weak + 1` stay ordinary names.
* Named arguments `f(%name = value)`: the `%` and the name (a parameter) are colored at the start of an argument (after `(` or `,` or at a line start). `a % b`, `x %y`, `x %= 2` and `%` inside strings and format strings stay as they were. (Neovim tree-sitter: only after `(` or `,` on the same line; a name at a line start is not colored there.)
* The built-ins `eprint` and `eprintln` (and `abs round clamp divmod all any chr ord enumerate repr reversed sorted`) are colored as functions.
* Snippets `weak`, `acyclic`, `named`. Same for the Neovim syntax file and highlight queries and the Emacs mode (the Emacs part is untested: no Emacs where it was written). Checks and the example `examples/weak_and_named.ymm` extended.
### 1.4.0
* Grammar for the syntax added since 1.3.0: `#module [name]`, `#constraint Name = has ...`, top-level `#public:` / `#private:`; generics words (`has`); concurrency (`spawn`, `detached`, `select` / `when` / `after`, `at low|normal|high`, `Channel Mutex RwLock Atomic Task Thread`); FFI (`extern "lib" | "alt":`, `extern struct`, `errno`, `retained`, `packed`, `align`, `owned_str`, `ptr`, `callback`, `c_char` .. `c_double`, `Ffi`); native types (`stack_array span bitset ordered_map`); stdlib modules (`Process Hash Encoding Csv Json Itertools Collections Socket`, `Deque DefaultDict OrderedMap CappedList BitSet FixedArray Date DateTime TimeDelta Generator`). A keyword after a dot (`s.after(x)`) stays a method name.
* Same for the Neovim syntax file and highlight queries (the tree-sitter parser is unchanged: the new words are identifiers there, matched by name) and the Emacs mode.
* `npm test` runs the scope assertions; examples `new_syntax.ymm` and `module_geometry.ymm`.

### 1.3.0
* Grammar brought up to the current language: strict-mode types (fixed-width, `any`, `bytes`, `class`), fixed-width number suffixes, bytes literals, macros and closure capture lists, `@const` / `as @const`, reflection members, `?`. Same for the Neovim syntax file and tree-sitter grammar (multi-line strings, `macro`, `capture_list`, `pragma` tokens) and the Emacs mode.
* Checks: `tests/tm_test.js` (TextMate scopes), `nvim/scripts/check_corpus.lua` (tree-sitter over a corpus: ERROR nodes, unclassified tokens), `nvim/scripts/check_highlights.lua` (Vim syntax and tree-sitter captures).

### 1.2.0
* Language server client for VS Code; new Neovim plugin (`nvim/`) and Emacs mode (`emacs/`).
* Grammar: bitwise operators and assignments, ranges, `<<replace>>`, `{{ }}` and format specs in f-strings, number forms, library names.

### 1.1.0
* Grammar rewritten for the current language: `#mode=strict`, type annotations (`x: int`, `-> int`, `function[(int) -> int]`), f-strings with `{...}`, `:=`, `===`, `None`, `bigint`, `str`, octal and `_` in numbers, `as`, magic methods, error classes.
* 15 snippets (was 3), all checked against the compiler.
* Example programs added.

### 1.0.0
* Initial release.

---
*Build with y--*
## Checking the grammars

    npm install && npm test        # or: NODE_PATH=<dir with vscode-textmate and vscode-oniguruma> node tests/tm_test.js [dir-with-.ymm-files ...]
    cc -shared -fPIC -I nvim/tree-sitter-ymm/src nvim/tree-sitter-ymm/src/parser.c -o /tmp/ymm.so
    nvim --headless -u NONE -l nvim/scripts/check_corpus.lua /tmp/ymm.so <dir|file>...
    nvim --headless -u NONE -l nvim/scripts/check_highlights.lua /tmp/ymm.so      # from the repo root

After editing `nvim/tree-sitter-ymm/grammar.js` run `tree-sitter generate` in that folder and commit `src/`.
