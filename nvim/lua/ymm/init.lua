local M = {}

local defaults = {
  cmd = nil, -- default: ymm-lsp from PATH, then ~/.yenv/bin/ymm-lsp
  path = "", -- ymm compiler
  libraryPaths = {},
  diagnostics = { onType = true },
  autostart = true,
  inlayHints = true, -- types after `let name` and parameter names before arguments, in light gray
}

M.options = vim.deepcopy(defaults)

--- Path of the language server, or nil when it is not installed.
function M.server(cmd)
  if cmd then
    if type(cmd) == "table" then cmd = cmd[1] end
    return vim.fn.executable(cmd) == 1 and vim.fn.exepath(cmd) or nil
  end
  if vim.fn.executable("ymm-lsp") == 1 then return vim.fn.exepath("ymm-lsp") end
  local home = vim.fn.expand("~/.yenv/bin/ymm-lsp")
  if vim.fn.executable(home) == 1 then return home end
  return nil
end

--- The settings the server reads (initialization options and workspace configuration).
function M.settings()
  local o = M.options
  return { path = o.path, libraryPaths = o.libraryPaths, diagnostics = o.diagnostics }
end

--- LSP config table, shared with lsp/ymm.lua.
function M.config()
  local bin = M.server(M.options.cmd)
  if not bin then return nil end
  return {
    cmd = { bin },
    filetypes = { "ymm" },
    root_markers = { ".git" },
    init_options = M.settings(),
    settings = { ymm = M.settings() },
  }
end

local warned = false

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", defaults, opts or {})
  if not M.options.autostart then return end
  if M.options.inlayHints and vim.lsp.inlay_hint then
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("ymm_inlay_hints", { clear = true }),
      callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == "ymm" then vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf }) end
      end,
    })
  end
  local cfg = M.config()
  if not cfg then
    if not warned then
      warned = true
      vim.notify("y--: ymm-lsp not found; highlighting works, diagnostics and completion are off", vim.log.levels.INFO)
    end
    return
  end
  if vim.lsp.config and vim.lsp.enable then -- Neovim 0.11+
    vim.lsp.config("ymm", cfg)
    vim.lsp.enable("ymm")
  else -- 0.10
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("ymm_lsp", { clear = true }),
      pattern = "ymm",
      callback = function(ev)
        local root = vim.fs.root and vim.fs.root(ev.buf, { ".git" }) or vim.fn.getcwd()
        vim.lsp.start(vim.tbl_extend("force", cfg, { name = "ymm", root_dir = root }), { bufnr = ev.buf })
      end,
    })
  end
end

return M
