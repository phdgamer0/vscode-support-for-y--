# y-- Language Support

Official Visual Studio Code extension for the **y--** programming language. This extension provides full language support, bringing a premium IDE experience to your `.ymm` files.

## ✨ Features

* **Advanced Syntax Highlighting:** Carefully tuned color mapping for keywords, functions, primitive types, classes, and variables.
* **Smart Typing:** Native auto-closing pairs for brackets `{}`, `[]`, `()`, vectors `<>`, and custom `y--` block comments.
* **Auto-Indentation:** Automatically handles indentation for control flow and access modifiers (`#public:`, `#private:`, `#protected:`).
* **Code Snippets:** Instantly generate boilerplate code using built-in Tab snippets.

## 🚀 Snippets Included

Type the following prefixes and press **Tab** to instantly generate code structures:

* `class` - Generates a complete `define class` template with mandatory access modifiers.
* `try` - Generates a full `try / catch / else / finally` block.
* `switch` - Generates a `switch` statement template with cases and a default fallback.

## 🛠️ Usage

Simply create or open any file with the `.ymm` extension. The language server will automatically activate and apply the syntax rules and icon. 

To run your code, ensure you have the official `y--` C++ compiler/VM installed and linked on your system. Always select **Option 1 (VM)** when executing your scripts!

## 📝 Release Notes

### 1.0.0
* Initial release.
* Added core syntax highlighting for all standard tokens.
* Added native bracket matching and smart auto-indentation.
* Added foundational code snippets.

---
*Build with y--*