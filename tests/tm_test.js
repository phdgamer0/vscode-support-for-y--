// TextMate grammar check. usage: NODE_PATH=<dir with node_modules of vscode-textmate, vscode-oniguruma> node tests/tm_test.js [corpus dir|file ...]
// No arguments: scope assertions only. With paths: also tokenizes every .ymm file and reports files that end inside an open region.
const fs = require('fs'), path = require('path');
const vt = require('vscode-textmate'), onig = require('vscode-oniguruma');
const wasm = fs.readFileSync(require.resolve('vscode-oniguruma/release/onig.wasm')).buffer;
const lib = onig.loadWASM(wasm).then(() => ({
  createOnigScanner: p => new onig.OnigScanner(p), createOnigString: s => new onig.OnigString(s) }));
const reg = new vt.Registry({ onigLib: lib, loadGrammar: async () => vt.parseRawGrammar(
  fs.readFileSync(path.join(__dirname, '..', 'ymm.tmLanguage.json'), 'utf8'), 'g.json') });

// [source line, token text, scope fragment the token must have]
const CASES = [
  ['#mode=strict', '#mode', 'keyword.control.directive'], ['#mode=strict', 'strict', 'constant.language.mode'],
  ['let x: int8 = 255u8', 'int8', 'support.type'], ['let x: int8 = 255u8', '255u8', 'constant.numeric'],
  ['let f: float32 = 1.5f32', '1.5f32', 'constant.numeric'], ['let b: byte = 0xFFu8', '0xFFu8', 'constant.numeric.hex'],
  ['let n: bytes = b"ab\\x00"', 'b"', 'string.quoted.bytes'], ['let u: any | bytes', 'bytes', 'support.type'],
  ['let u: int | str?', 'str', 'support.type'], ['let c: class[Dog]', 'class', 'storage.type'],
  ['if a === b: {', '===', 'keyword.operator.comparison'], ['if a !== b: {', '!==', 'keyword.operator.comparison'],
  ['x = a && b', '&&', 'keyword.operator.bitwise'], ['x ^^= 1', '^^=', 'keyword.operator.assignment.bitwise'],
  ['x = !!a', '!!', 'keyword.operator.bitwise'], ['x = a & b', '&', 'keyword.operator.logical'],
  ['for i in 0..5: {', '..', 'keyword.operator.range'], ['for i in 0...5: {', '...', 'keyword.operator.range'],
  ['x := 3', ':=', 'keyword.operator.assignment'], ['define function f() -> int: {', '->', 'keyword.operator.arrow'],
  ['<<import>> "a.ymm"', 'import', 'keyword.control.directive'], ['<<ifdef>> DEBUG', 'ifdef', 'keyword.control.directive'],
  ['<<endifdef>>', 'endifdef', 'keyword.control.directive'], ['<<engrave>> "a.bin" as "data"', 'engrave', 'keyword.control.directive'],
  ['<<replace>> "A" with "B"', 'with', 'keyword.control.directive'],
  ['define lambda function<<@a, @const b, $c, d>>(x: int) -> int: {', 'b', 'variable.parameter.capture'],
  ['define lambda function<<@a, @const b, $c, d>>(x: int) -> int: {', 'const', 'storage.modifier'],
  ['define lambda function<<@a, @const b, $c, d>>(x: int) -> int: {', '@', 'keyword.operator.reference'],
  ['let y = x << n >> 2', '<<', 'keyword.operator.bitwise'],
  ['if v is int as @const n: {', '@', 'keyword.operator.reference'], ['if v is int as @const n: {', 'as', 'keyword.control.import'],
  ['let const k = 1', 'const', 'storage.modifier'], ['skip 2', 'skip', 'keyword.control'],
  ['x.__ordered_var_pairs__', '__ordered_var_pairs__', 'support.variable.reflection'],
  ['x.__super__', '__super__', 'support.variable.reflection'], ['x.__to_string__()', '__to_string__', 'support.function.magic'],
  ['#module geometry', '#module', 'keyword.control.directive'], ['#module geometry', 'geometry', 'entity.name.namespace'],
  ['#constraint Num = has __plus__', '#constraint', 'keyword.control.directive'], ['#constraint Num = has __plus__', 'has', 'storage.modifier'],
  ['let t = spawn work(5) at low', 'spawn', 'keyword.control.concurrency'], ['let t = spawn work(5) at low', 'low', 'constant.language.priority'],
  ['select: {', 'select', 'keyword.control.concurrency'], ['when ch.recv() as job: {', 'when', 'keyword.control.concurrency'],
  ['after 2.5: {', 'after', 'keyword.control.concurrency'], ['let s = x.after("k")', 'after', 'entity.name.function.call'],
  ['spawn detached<<@log>>: {', 'detached', 'keyword.control.concurrency'],
  ['extern "m" | "alt": {', 'extern', 'storage.modifier.ffi'], ['extern struct Vec2: {', 'struct', 'storage.type.struct'],
  ['extern struct Vec2: {', 'Vec2', 'entity.name.type.struct'], ['define function f() -> int32 errno', 'errno', 'storage.modifier.ffi'],
  ['let a: stack_array[int, 4] = [1]', 'stack_array', 'support.type'], ['x: span[int]', 'span', 'support.type'],
  ['x: c_size', 'c_size', 'support.type'], ['x: owned_str', 'owned_str', 'support.type'], ['let m: ordered_map[str, int]', 'ordered_map', 'support.type'],
  ['let c = Channel[int](8)', 'Channel', 'support.class.generic'], ['let a = Atomic[int8](1)', 'Atomic', 'support.class.generic'],
  ['import Process, Json from Collections', 'Process', 'support.class.stdlib'], ['let d = Deque[int]()', 'Deque', 'support.class.stdlib'],
  ['let weak self.parent: Node | None = None', 'weak', 'storage.modifier.field'], ['let acyclic self.next: Node | None = None', 'acyclic', 'storage.modifier.field'],
  ['let const weak self.p: N | None = None', 'weak', 'storage.modifier.field'], ['let acyclic obj.next: N | None = None', 'acyclic', 'storage.modifier.field'],
  ['let weak = 3', 'weak', 'variable.other.declaration'], ['x = weak + acyclic', 'weak', 'variable'],
  ['eprint("a")', 'eprint', 'support.function.builtin'], ['eprintln("a")', 'eprintln', 'support.function.builtin'],
  ['f(%size = 3)', 'size', 'variable.parameter.named'], ['f(a, %size = 3)', 'size', 'variable.parameter.named'], ['f(%size = 3)', '%', 'keyword.operator.named-argument'],
  ['"a,b".replace(%old = ",", %new = ";")', 'new', 'variable.parameter.named'], ['    %depth = 2, %x = 1)', 'depth', 'variable.parameter.named'],
  ['let z = a % b', '%', 'keyword.operator.arithmetic'], ['let z = a %b', '%', 'keyword.operator.arithmetic'], ['let z = f(a %b)', '%', 'keyword.operator.arithmetic'],
  ['let z = f(a, b %c)', '%', 'keyword.operator.arithmetic'], ['x %= 3', '%=', 'keyword.operator.assignment'],
  ['f"{a %b} %c = 1"', 'b', 'variable'], ['let s = "%size = 3"', '%size = 3', 'string'],
  ['~ a comment', '~ a comment', 'comment.line'], ['f"v={x:>5}"', 'x', 'variable'],
];

async function main() {
  const g = await reg.loadGrammar('source.ymm');
  let bad = 0;
  for (const [line, text, want] of CASES) {
    const { tokens } = g.tokenizeLine(line, vt.INITIAL);
    const t = tokens.find(k => line.slice(k.startIndex, k.endIndex) === text) ||
      tokens.find(k => line.slice(k.startIndex, k.endIndex).includes(text));
    const ok = t && (want === null || t.scopes.some(s => s.includes(want)));
    if (!ok) { bad++; console.log('FAIL', JSON.stringify(line), text, 'want', want, 'got', t && t.scopes.join(' ')); }
  }
  console.log(`${CASES.length - bad}/${CASES.length} scope assertions ok`);
  const files = [];
  const walk = p => { const s = fs.statSync(p); if (s.isDirectory()) fs.readdirSync(p).forEach(f => walk(path.join(p, f))); else if (p.endsWith('.ymm')) files.push(p); };
  process.argv.slice(2).forEach(walk);
  let open = 0;
  for (const f of files) {
    let st = vt.INITIAL;
    for (const line of fs.readFileSync(f, 'utf8').split('\n')) st = g.tokenizeLine(line, st).ruleStack;
    if (st.depth > 1) { open++; if (open <= 20) console.log('ends inside an open region:', f); }
  }
  if (files.length) console.log(`${files.length} files tokenized, ${open} end inside an open region`);
  process.exit(bad ? 1 : 0);
}
main();
