;;; ymm-mode.el --- Major mode for y-- (.ymm) files  -*- lexical-binding: t; -*-

;; Version: 1.5.0
;; Package-Requires: ((emacs "27.1"))
;; Keywords: languages
;; URL: https://github.com/phdgamer0/vscode-support-for-y--

;;; Commentary:

;; Syntax highlighting, indentation for { } blocks and language-server
;; support (eglot or lsp-mode, through ymm-lsp) for the y-- language.
;;
;; Install: copy this folder to ~/.emacs.d/ymm/ and add
;;   (add-to-list 'load-path "~/.emacs.d/ymm")
;;   (require 'ymm-mode)

;;; Code:

(require 'cl-lib)

(defgroup ymm nil "y-- language support." :group 'languages)

(defcustom ymm-indent-offset 4
  "Number of columns for one level of indentation in y--."
  :type 'integer :safe #'integerp :group 'ymm)

(defcustom ymm-lsp-path ""
  "Path of the ymm-lsp language server.
Empty means: search `exec-path', then ~/.yenv/bin/ymm-lsp."
  :type 'string :group 'ymm)

(defcustom ymm-compiler-path ""
  "Path of the ymm compiler, passed to the server as ymm.path."
  :type 'string :group 'ymm)

(defcustom ymm-library-paths nil
  "List of folders searched for y-- libraries (ymm.libraryPaths)."
  :type '(repeat directory) :group 'ymm)

(defcustom ymm-diagnostics-on-type t
  "Non-nil means the server checks the file while typing (ymm.diagnostics.onType)."
  :type 'boolean :group 'ymm)

;;;; Syntax table

(defvar ymm-mode-syntax-table
  (let ((st (make-syntax-table)))
    (modify-syntax-entry ?~ "<" st)     ; line comment to end of line
    (modify-syntax-entry ?\n ">" st)
    (modify-syntax-entry ?` "\"" st)    ; `block comment`, faced as a comment below
    (modify-syntax-entry ?\" "\"" st)
    (modify-syntax-entry ?' "\"" st)
    (modify-syntax-entry ?\\ "\\" st)
    (modify-syntax-entry ?_ "_" st)
    (dolist (c '(?+ ?- ?* ?/ ?% ?= ?& ?| ?^ ?! ?< ?> ?@ ?$))
      (modify-syntax-entry c "." st))
    st)
  "Syntax table for `ymm-mode'.")

;;;; Font lock

(defconst ymm--keywords
  '("if" "elif" "else" "switch" "case" "then" "default" "do" "for" "while" "skip"
    "try" "catch" "finally" "throw" "return" "break" "continue" "omit" "assert"
    "import" "from" "as"))

(defconst ymm--word-operators
  '("and" "or" "not" "nand" "nor" "xor" "nxor" "is" "in"))

(defconst ymm--storage
  '("let" "define" "class" "function" "lambda" "const" "cached" "inherits"
    "public" "private" "protected" "delete"))

(defconst ymm--constants '("true" "false" "None" "NoType"))

(defconst ymm--types
  '("int" "float" "str" "string" "bool" "bigint" "list" "set" "dict" "dictionary"
    "tuple" "vector" "range" "pair" "object" "file" "any" "bytes" "class" "byte"
    "int8" "int16" "int32" "int64" "uint8" "uint16" "uint32" "uint64" "float32" "float64"
    "stack_array" "span" "bitset" "ordered_map" "ptr" "owned_str" "callback" "num" "json" "iter"
    "c_char" "c_uchar" "c_short" "c_ushort" "c_int" "c_uint" "c_long" "c_ulong" "c_longlong"
    "c_ulonglong" "c_size" "c_ssize" "c_wchar" "c_float" "c_double"
    "Channel" "Mutex" "RwLock" "Atomic" "Task" "Thread"))

(defconst ymm--concurrency '("spawn" "select" "when" "after" "detached"))

(defconst ymm--ffi '("extern" "has" "errno" "retained" "packed" "align"))

(defconst ymm--builtins
  '("print" "println" "input" "range" "length" "typeof" "max" "min" "sum" "swap"
    "exit" "zip" "eprint" "eprintln" "abs" "round" "clamp" "divmod" "all" "any"
    "chr" "ord" "enumerate" "repr" "reversed" "sorted" "cppCompile" "isConst" "isLocked" "int" "float" "string" "bool"
    "bigint" "list" "set" "dict" "tuple" "vector" "pair" "bytes" "byte"
    "int8" "int16" "int32" "int64" "uint8" "uint16" "uint32" "uint64" "float32" "float64"))

(defconst ymm--stdlib
  '("Math" "Os" "Time" "Random" "Regex" "Serial" "System" "Events" "FileStream" "Enum"
    "Process" "Hash" "Encoding" "Csv" "Json" "Itertools" "Collections" "Ffi" "Socket"
    "Deque" "DefaultDict" "OrderedMap" "CappedList" "BitSet" "FixedArray" "Date" "DateTime"
    "TimeDelta" "Generator"))

(defconst ymm--ident "[A-Za-z_][A-Za-z0-9_]*")

(defun ymm--in-f-string-p ()
  "Non-nil when point is inside an f-string."
  (let ((state (syntax-ppss)))
    (and (memq (nth 3 state) '(?\" ?'))
         (let ((start (nth 8 state)))
           (and (> start (point-min))
                (memq (char-before start) '(?f ?F))
                (or (= (1- start) (point-min))
                    (not (memq (char-syntax (char-before (1- start))) '(?w ?_)))))))))

(defun ymm--match-interpolation (limit)
  "Font-lock matcher: the next {expr} inside an f-string, before LIMIT.
Group 0 is the whole {...}, group 2 an optional :format-spec."
  (let (found)
    (while (and (not found) (re-search-forward "\\({\\)[^{}\n]*?\\(:[^{}\"'\n]*\\)?}" limit t))
      (let ((open (match-beginning 1)))
        (when (and (ymm--in-f-string-p)
                   (not (eq (char-before open) ?{))
                   (not (eq (char-after (1+ open)) ?{)))
          (setq found t))))
    found))

(defvar ymm-font-lock-keywords
  `(;; #mode=strict and the access sections
    ("^[ \t]*\\(#mode\\)[ \t]*\\(=\\)[ \t]*\\(strict\\|dynamic\\)\\_>"
     (1 font-lock-preprocessor-face) (2 font-lock-keyword-face) (3 font-lock-constant-face))
    ("^[ \t]*\\(#module\\)\\(?:[ \t]+\\([A-Za-z_][A-Za-z0-9_]*\\)\\)?"
     (1 font-lock-preprocessor-face) (2 font-lock-type-face nil t))
    ("^[ \t]*\\(#constraint\\)[ \t]+\\([A-Za-z_][A-Za-z0-9_]*\\)"
     (1 font-lock-preprocessor-face) (2 font-lock-type-face))
    ("#[ \t]*\\(public\\|private\\|protected\\)[ \t]*:" 0 font-lock-builtin-face)
    ;; <<replace>> "a" with "b"
    ("\\(<<replace>>\\)[ \t]*\"[^\"\n]*\"[ \t]*\\(with\\)" (1 font-lock-preprocessor-face) (2 font-lock-preprocessor-face))
    ;; <<import>> <<if>> ... and closure captures <<@a, @const b, $c, d>> (no space after <<)
    ("<<\\(?:import\\|if\\|elif\\|else\\|endif\\|ifdef\\|ifndef\\|endifdef\\|engrave\\)>>" 0 font-lock-preprocessor-face)
    ("\\w\\(<<[@$*[:alnum:]_][ \t@$*[:alnum:]_,]*>>\\)" 1 font-lock-preprocessor-face)
    ;; reflection members
    ("\\_<__\\(?:var_names\\|ordered_var_names\\|ordered_var_pairs\\|var_reverse_pairs\\|var_values\\|var_pairs\\|var_count\\|variable_names\\|variable_pairs\\|function_names\\|function_count\\|all_names\\|all_count\\|class_name\\|parents\\|mro\\|super\\|fields\\)__\\_>" 0 font-lock-variable-name-face)
    ;; f-string interpolation (on top of the string face)
    (ymm--match-interpolation (0 font-lock-variable-name-face t) (2 font-lock-constant-face t t))
    ;; definitions
    (,(concat "\\_<define[ \t]+class[ \t]+\\(" ymm--ident "\\)") 1 font-lock-type-face)
    (,(concat "\\_<inherits[ \t]+\\(" ymm--ident "\\)") 1 font-lock-type-face)
    (,(concat "\\_<define[ \t]+\\(?:\\(?:cached\\|lambda\\|const\\)[ \t]+\\)*function[ \t]+\\(" ymm--ident "\\)")
     1 font-lock-function-name-face)
    ;; `let weak self.x` / `let acyclic obj.x`: modifiers only here; elsewhere ordinary names
    ("\\_<let[ \t]+\\(?:const[ \t]+\\)?\\(weak\\|acyclic\\)[ \t]+\\(?:self\\|obj\\)\\." 1 font-lock-keyword-face)
    ;; named argument `f(%name = value)`: the % counts at the start of an argument (after ( or , or at a line start); a % between operands is modulo
    ("\\(?:^\\|[(,]\\)[ \t]*\\(%\\)\\([A-Za-z_][A-Za-z0-9_]*\\)[ \t]*=[^=]" (1 font-lock-negation-char-face) (2 font-lock-variable-name-face))
    (,(concat "\\_<let[ \t]+\\(?:const[ \t]+\\)?\\(?:\\(?:self\\|obj\\)\\.\\)?\\(" ymm--ident "\\)")
     1 font-lock-variable-name-face)
    ;; keywords, constants, types
    ("\\(?:^\\|[^.[:alnum:]_]\\)\\(at\\)[ \t]+\\(low\\|normal\\|high\\)\\_>" (1 font-lock-keyword-face) (2 font-lock-constant-face))
    ("\\_<extern[ \t]+\\(struct\\)\\(?:[ \t]+\\([A-Za-z_][A-Za-z0-9_]*\\)\\)?" (1 font-lock-keyword-face) (2 font-lock-type-face nil t))
    (,(concat "\\(?:^\\|[^.[:alnum:]_]\\)" (regexp-opt (append ymm--concurrency ymm--ffi) 'symbols)) 1 font-lock-keyword-face)
    (,(regexp-opt ymm--keywords 'symbols) . font-lock-keyword-face)
    (,(regexp-opt ymm--word-operators 'symbols) . font-lock-keyword-face)
    (,(regexp-opt ymm--storage 'symbols) . font-lock-keyword-face)
    (,(regexp-opt ymm--constants 'symbols) . font-lock-constant-face)
    (,(regexp-opt '("self" "super" "obj") 'symbols) . font-lock-builtin-face)
    (,(concat (regexp-opt ymm--builtins 'symbols) "[ \t]*(") 1 font-lock-builtin-face)
    (,(regexp-opt ymm--types 'symbols) . font-lock-type-face)
    (,(regexp-opt ymm--stdlib 'symbols) . font-lock-type-face)
    ("\\_<[A-Z][A-Za-z0-9_]*Error\\_>" . font-lock-type-face)
    ("\\_<__[A-Za-z0-9_]+__\\_>" . font-lock-builtin-face)
    ("\\_<[A-Z][A-Z0-9_]+\\_>" . font-lock-constant-face)
    ("\\_<[A-Z][A-Za-z0-9_]*[a-z][A-Za-z0-9_]*\\_>" . font-lock-type-face)
    (,(concat "\\(" ymm--ident "\\)[ \t]*(") 1 font-lock-function-name-face)
    ;; numbers: hex, binary, octal, decimal with _, exponent, f suffix, leading dot
    ("\\_<0[xX][0-9a-fA-F_]+\\(?:[iu]\\(?:8\\|16\\|32\\|64\\)\\|f\\(?:32\\|64\\)\\)?\\_>" . font-lock-constant-face)
    ("\\_<0[bB][01_]+\\(?:[iu]\\(?:8\\|16\\|32\\|64\\)\\|f\\(?:32\\|64\\)\\)?\\_>" . font-lock-constant-face)
    ("\\_<0[oO][0-7_]+\\(?:[iu]\\(?:8\\|16\\|32\\|64\\)\\|f\\(?:32\\|64\\)\\)?\\_>" . font-lock-constant-face)
    ("\\_<[0-9][0-9_]*\\(?:\\.[0-9_]*\\)?\\(?:[eE][-+]?[0-9]+\\)?\\(?:\\(?:[iu]\\(?:8\\|16\\|32\\|64\\)\\|f\\(?:32\\|64\\)\\)\\|[fF]\\)?\\_>" . font-lock-constant-face)
    ("\\(?:^\\|[^.[:alnum:]_)]\\)\\(\\.[0-9][0-9_]*\\(?:[eE][-+]?[0-9]+\\)?[fF]?\\)\\_>" 1 font-lock-constant-face)
    ;; references @x and $x
    ("[@$]\\(?:[A-Za-z_([{]\\)" 0 font-lock-negation-char-face)
    ;; operators
    ("[@$]\\(const\\)\\_>" 1 font-lock-keyword-face)
    ("->\\|\\.\\.\\.?\\|&&=\\|||=\\|\\^\\^=\\|!!=\\|<<=\\|>>=\\|&&\\|||\\|\\^\\^\\|!!\\|<<\\|>>\\|:=\\|\\*\\*=\\|//=\\|===\\|!=="
     . font-lock-keyword-face))
  "Font-lock keywords for `ymm-mode'.")

(defun ymm--syntactic-face (state)
  "Face for the string or comment described by syntax STATE.
A backtick string is a block comment."
  (let ((delim (nth 3 state)))
    (cond ((null delim) font-lock-comment-face)
          ((eq delim ?`) font-lock-comment-face)
          (t font-lock-string-face))))

;;;; Indentation

(defun ymm--code-of-line ()
  "Text of the current line without strings and `~' comments."
  (let ((s (buffer-substring-no-properties (line-beginning-position) (line-end-position))))
    (setq s (replace-regexp-in-string "\"[^\"]*\"\\|'[^']*'" "" s))
    (replace-regexp-in-string "~.*\\'" "" s)))

(defun ymm--section-line-p ()
  "Non-nil when the current line is #public:, #private: or #protected:."
  (string-match-p "\\`[ \t]*#[ \t]*\\(?:public\\|private\\|protected\\)[ \t]*:[ \t]*\\'"
                  (ymm--code-of-line)))

(defun ymm--calculate-indent ()
  "Indentation column for the current line."
  (save-excursion
    (beginning-of-line)
    (let ((cur-closer (looking-at "[ \t]*[]})]"))
          (cur-section (ymm--section-line-p)))
      (if (not (re-search-backward "[^ \t\n]" nil t))
          0
        (beginning-of-line)
        (while (and (looking-at "[ \t]*\\(?:~.*\\)?$") (not (bobp)))
          (forward-line -1))
        (let* ((ind (current-indentation))
               (opens (string-match-p "[{[(][ \t]*\\'" (ymm--code-of-line)))
               (prev-section (ymm--section-line-p)))
          (when (or opens prev-section) (setq ind (+ ind ymm-indent-offset)))
          (cond (cur-section
                 (cond (prev-section (setq ind (current-indentation)))
                       ((not opens) (setq ind (- ind ymm-indent-offset)))))
                (cur-closer
                 (setq ind (- (if prev-section (current-indentation) ind) ymm-indent-offset))))
          (max ind 0))))))

(defun ymm-indent-line ()
  "Indent the current line for y--."
  (interactive)
  (let ((target (ymm--calculate-indent))
        (offset (- (current-column) (current-indentation))))
    (indent-line-to target)
    (when (> offset 0) (forward-char offset))))

;;;; Mode

;;;###autoload
(define-derived-mode ymm-mode prog-mode "y--"
  "Major mode for editing y-- source files."
  :syntax-table ymm-mode-syntax-table
  (setq-local comment-start "~ ")
  (setq-local comment-start-skip "~+[ \t]*")
  (setq-local comment-end "")
  (setq-local font-lock-defaults
              '(ymm-font-lock-keywords nil nil nil nil
                (font-lock-syntactic-face-function . ymm--syntactic-face)))
  (setq-local indent-line-function #'ymm-indent-line)
  (setq-local electric-indent-chars (append "{}[]()" electric-indent-chars))
  (setq-local indent-tabs-mode nil)
  (setq-local tab-width ymm-indent-offset))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.ymm\\'" . ymm-mode))

;;;; Language server

(defun ymm--server-path ()
  "Path of ymm-lsp, or nil when it is not installed."
  (let ((home (expand-file-name "~/.yenv/bin/ymm-lsp")))
    (cond ((not (equal ymm-lsp-path ""))
           (or (and (file-executable-p ymm-lsp-path) ymm-lsp-path)
               (executable-find ymm-lsp-path)))
          ((executable-find "ymm-lsp"))
          ((file-executable-p home) home))))

(defun ymm--settings ()
  "Server settings as a plist (eglot)."
  (list :path ymm-compiler-path
        :libraryPaths (vconcat ymm-library-paths)
        :diagnostics (list :onType (if ymm-diagnostics-on-type t :json-false))))

(defun ymm--settings-hash ()
  "Server settings as a hash table (lsp-mode)."
  (let ((h (make-hash-table :test #'equal))
        (d (make-hash-table :test #'equal)))
    (puthash "onType" (if ymm-diagnostics-on-type t :json-false) d)
    (puthash "path" ymm-compiler-path h)
    (puthash "libraryPaths" (vconcat ymm-library-paths) h)
    (puthash "diagnostics" d h)
    h))

(defvar eglot-server-programs)
(defvar lsp-language-id-configuration)
(declare-function lsp-register-client "lsp-mode")
(declare-function make-lsp-client "lsp-mode")
(declare-function lsp-stdio-connection "lsp-mode")
(declare-function lsp-activate-on "lsp-mode")

(defun ymm--eglot-contact (&optional _interactive)
  "Contact for eglot: ymm-lsp with the ymm settings as initialization options."
  (let ((bin (ymm--server-path)))
    (unless bin
      (user-error "ymm-lsp not found; install it (yenv install editors) or set `ymm-lsp-path'"))
    (list bin :initializationOptions (ymm--settings))))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs '(ymm-mode . ymm--eglot-contact)))

(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-language-id-configuration '(ymm-mode . "ymm"))
  (lsp-register-client
   (make-lsp-client
    :new-connection (lsp-stdio-connection (lambda () (list (or (ymm--server-path) "ymm-lsp"))))
    :activation-fn (lsp-activate-on "ymm")
    :initialization-options #'ymm--settings-hash
    :server-id 'ymm-lsp)))

(provide 'ymm-mode)

;;; ymm-mode.el ends here
