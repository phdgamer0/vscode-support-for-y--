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

## 🛠️ Usage

Open any `.ymm` file. To run it, install `ymm` and call `ymm file.ymm`.

## 📝 Release Notes

### 1.1.0
* Grammar rewritten for the current language: `#mode=strict`, type annotations (`x: int`, `-> int`, `function[(int) -> int]`), f-strings with `{...}`, `:=`, `===`, `None`, `bigint`, `str`, octal and `_` in numbers, `as`, magic methods, error classes.
* 15 snippets (was 3), all checked against the compiler.
* Example programs added.

### 1.0.0
* Initial release.

---
*Build with y--*