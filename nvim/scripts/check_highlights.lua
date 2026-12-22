-- Spot check of syntax/ymm.vim and queries/ymm/highlights.scm on tests/sample.ymm.
-- usage: nvim --headless -u NONE -l nvim/scripts/check_highlights.lua <parser.so>   (run from the repo root)
local root = vim.fn.getcwd()
vim.opt.rtp:prepend(root .. "/nvim")
vim.treesitter.language.add("ymm", { path = arg[1] })
local sample = root .. "/tests/sample.ymm"
local bad = 0
local function check(ok, what) if not ok then bad = bad + 1; print("FAIL " .. what) end end

vim.cmd("syntax on"); vim.cmd("edit " .. sample); vim.bo.filetype = "ymm"
local vimwant = { { 1, "#mode", "ymmPragma" }, { 2, "ifdef", "ymmMacroKw" }, { 3, "int8", "ymmType" }, { 3, "255u8", "ymmNumber" },
  { 4, 'b"', "ymmBytes" }, { 5, "<<@a", "ymmCapture" }, { 5, "<< 2", "ymmOperator" }, { 6, "__ordered_var_pairs__", "ymmReflect" },
  { 7, "===", "ymmOperator" }, { 7, "&&", "ymmOperator" },
  { 9, "#module", "ymmPragma" }, { 11, "struct", "ymmFfi" }, { 12, "extern", "ymmFfi" }, { 13, "spawn", "ymmConcurrency" },
  { 14, "select", "ymmConcurrency" }, { 15, "stack_array", "ymmType" }, { 16, "after", "ymmCall" } }
for _, w in ipairs(vimwant) do
  local c = vim.fn.getline(w[1]):find(w[2], 1, true)
  check(c and vim.fn.synIDattr(vim.fn.synID(w[1], c, 1), "name") == w[3], "vim syntax " .. w[2])
end

local text = table.concat(vim.fn.readfile(sample), "\n")
local node = vim.treesitter.get_string_parser(text, "ymm"):parse()[1]:root()
local q = vim.treesitter.query.parse("ymm", table.concat(vim.fn.readfile(root .. "/nvim/queries/ymm/highlights.scm"), "\n"))
local want = { ["#mode=strict"] = "keyword.directive", ["<<ifdef>>"] = "keyword.directive", int8 = "type.builtin", ["255u8"] = "number",
  ['b"ab"'] = "string", ["<<@a, @const c>>"] = "keyword.directive", __ordered_var_pairs__ = "variable.builtin", ["==="] = "operator",
  ["&&"] = "operator", const = "keyword", spawn = "keyword", select = "keyword", extern = "keyword", stack_array = "type.builtin" }
local got = {}
for id, n in q:iter_captures(node, text) do got[vim.treesitter.get_node_text(n, text)] = q.captures[id] end
for k, v in pairs(want) do check(got[k] == v, "tree-sitter " .. k .. " want " .. v .. " got " .. tostring(got[k])) end
print(bad == 0 and "highlight checks ok" or (bad .. " highlight checks failed"))
vim.cmd(bad == 0 and "qa!" or "cq")
