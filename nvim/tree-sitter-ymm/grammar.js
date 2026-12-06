// A token-level grammar for y-- (.ymm): enough for coloring code in hover and completion documentation.
// It does not parse statements; every token is a child of source_file, so queries match neighbours.
module.exports = grammar({
  name: 'ymm',
  extras: _ => [/\s/],
  word: $ => $.identifier,
  rules: {
    source_file: $ => repeat($._token),
    _token: $ => choice(
      $.comment, $.string, $.number, $.section, $.identifier, $.operator, $.other,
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
    comment: _ => token(choice(seq('~', /.*/), seq('`', /[^`]*/, '`'))),
    string: _ => token(choice(
      seq(optional(/[fF]/), '"', repeat(choice(/[^"\\\n]/, /\\./)), '"'),
      seq(optional(/[fF]/), "'", repeat(choice(/[^'\\\n]/, /\\./)), "'"),
    )),
    number: _ => token(choice(
      /0[xX][0-9a-fA-F_]+/, /0[bB][01_]+/, /0[oO][0-7_]+/,
      /\d[\d_]*(\.\d[\d_]*)?([eE][+-]?\d+)?[fF]?/,
    )),
    section: _ => token(seq('#', /[ \t]*/, choice('public', 'private', 'protected'), /[ \t]*/, ':')),
    operator: _ => token(choice(
      '->', '...', '..', '===', '!==', '==', '!=', '<=', '>=', '&&=', '||=', '&&', '||', '^^', '!!', '<<', '>>', '**', '//',
      '+=', '-=', '*=', '/=', '%=', ':=', '++', '--', '+', '-', '*', '/', '%', '<', '>', '=', '&', '|', '^', '!', '@', '$', '?',
    )),
    other: _ => token(prec(-10, /[^\s]/)),
  },
});
