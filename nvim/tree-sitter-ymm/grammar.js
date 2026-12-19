// A token-level grammar for y-- (.ymm): enough for coloring code in hover and completion documentation.
// It does not parse statements; every token is a child of source_file, so queries match neighbours.
module.exports = grammar({
  name: 'ymm',
  extras: _ => [/\s/],
  word: $ => $.identifier,
  rules: {
    source_file: $ => repeat($._token),
    _token: $ => choice(
      $.comment, $.string, $.number, $.section, $.macro, $.capture_list, $.pragma, $.identifier, $.operator, $.other,
      'if', 'elif', 'else', 'switch', 'case', 'then', 'default', 'do', 'for', 'while', 'skip', 'try', 'catch',
      'finally', 'throw', 'return', 'break', 'continue', 'omit', 'assert',
      'import', 'from', 'as',
      'and', 'or', 'not', 'nand', 'nor', 'xor', 'nxor', 'is', 'in',
      'let', 'define', 'class', 'const', 'cached', 'inherits', 'public', 'private', 'protected', 'delete',
      'function', 'lambda',
      'true', 'false', 'None', 'NoType', 'self', 'super',
      '(', ')', '[', ']', '{', '}', ',', ':', '.', ';', '#',
    ),
    identifier: _ => /[A-Za-z_][A-Za-z0-9_]*/,
    comment: _ => token(choice(seq('~', /.*/), /#!.*/, seq('`', /[^`]*/, '`'))),
    string: _ => token(choice(
      seq(optional(/[fFb]/), '"', repeat(choice(/[^"\\]/, /\\./)), '"'),
      seq(optional(/[fFb]/), "'", repeat(choice(/[^'\\]/, /\\./)), "'"),
    )),
    number: _ => token(choice(
      /0[xX][0-9a-fA-F_]+([iu](8|16|32|64))?/, /0[bB][01_]+([iu](8|16|32|64))?/, /0[oO][0-7_]+([iu](8|16|32|64))?/,
      /\d[\d_]*(\.\d[\d_]*)?([eE][+-]?\d+)?([iu](8|16|32|64)|f(32|64)|[fF])?/,
    )),
    macro: _ => token(choice(
      /<<(import|if|elif|else|endif|ifdef|ifndef|endifdef|engrave)>>/,
      /<<replace>>[ \t]*"[^"\n]*"[ \t]*with[ \t]*"[^"\n]*"/,
    )),
    // closure captures `<<@a, @const b, $c, d, *>>`; the first character after << is not a space, so `x << n >> 2` stays a shift
    capture_list: _ => token(choice('<<>>', /<<[@$*\w][ \t@$*\w,]*>>/)),
    pragma: _ => token(/#mode[ \t]*=[ \t]*(strict|dynamic)/),
    section: _ => token(seq('#', /[ \t]*/, choice('public', 'private', 'protected'), /[ \t]*/, ':')),
    operator: _ => token(choice(
      '->', '...', '..', '===', '!==', '==', '!=', '<=', '>=', '<<=', '>>=', '&&=', '||=', '^^=', '!!=', '**=', '//=', '&=', '|=', '^=', '&&', '||', '^^', '!!', '<<', '>>', '**', '//',
      '+=', '-=', '*=', '/=', '%=', ':=', '++', '--', '+', '-', '*', '/', '%', '<', '>', '=', '&', '|', '^', '!', '@', '$', '?',
    )),
    other: _ => token(prec(-10, /[^\s]/)),
  },
});
