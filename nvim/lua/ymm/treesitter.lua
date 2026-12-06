-- Builds the y-- tree-sitter parser shipped as C source in tree-sitter-ymm/src. Neovim uses it to color y-- code
-- inside hover and completion documentation (```ymm blocks); buffers keep syntax/ymm.vim and the server's semantic tokens.
local M = {}

local root = debug.getinfo(1, "S").source:sub(2):match("(.*)/lua/ymm/treesitter%.lua$")

local function compiler()
  for _, c in ipairs({ vim.env.CC or "", "cc", "gcc", "clang" }) do
    if c and c ~= "" and vim.fn.executable(c) == 1 then return c end
  end
end

--- Compiles parser/ymm.so when it is missing or older than the C source (asynchronously).
function M.ensure()
  if not root then return end
  local src = root .. "/tree-sitter-ymm/src/parser.c"
  local so = root .. "/parser/ymm.so"
  local s_src, s_so = vim.uv.fs_stat(src), vim.uv.fs_stat(so)
  if not s_src or (s_so and s_so.mtime.sec >= s_src.mtime.sec) then return end
  local cc = compiler()
  if not cc then return end
  vim.fn.mkdir(root .. "/parser", "p")
  local tmp = so .. ".tmp"
  vim.system({ cc, "-O2", "-shared", "-fPIC", "-I", root .. "/tree-sitter-ymm/src", src, "-o", tmp }, {}, function(r)
    if r.code == 0 then
      vim.uv.fs_rename(tmp, so)
    else
      vim.schedule(function() vim.notify("y--: building the tree-sitter parser failed: " .. (r.stderr or ""), vim.log.levels.WARN) end)
    end
  end)
end

return M
