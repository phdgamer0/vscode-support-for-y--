local M = {}

local defaults = {
  cmd = nil, -- default: ymm-lsp from PATH, then ~/.yenv/bin/ymm-lsp
  path = "", -- ymm compiler
  libraryPaths = {},
  diagnostics = { onType = true },
  autostart = true,
  inlayHints = true, -- types after `let name` and parameter names before arguments, in light gray
  folds = true, -- fold blocks with the server's folding ranges (za, zc, zo, ...)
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

--- The "format" object of the nearest ymm.json above the buffer's file, or nil.
function M.project_format(buf)
  local name = vim.api.nvim_buf_get_name(buf or 0)
  if name == "" then return nil end
  local file = vim.fs.find("ymm.json", { upward = true, path = vim.fs.dirname(name) })[1]
  if not file then return nil end
  local ok, j = pcall(vim.json.decode, table.concat(vim.fn.readfile(file), "\n"))
  if not ok or type(j) ~= "table" or type(j.format) ~= "table" then return nil end
  return j.format
end

--- Sets shiftwidth, expandtab and fixendofline of a y-- buffer from its project's ymm.json.
function M.apply_project_format(buf)
  local f = M.project_format(buf)
  if not f then return end
  local bo = vim.bo[buf]
  if f.use_tabs ~= nil then bo.expandtab = not f.use_tabs end
  local n = tonumber(f.indent_size)
  if n and n > 0 then
    bo.shiftwidth = n
    bo.softtabstop = n
    if bo.expandtab then bo.tabstop = n end
  end
  if f.insert_final_newline ~= nil then bo.fixendofline = f.insert_final_newline and true or false end
end

local warned = false

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", defaults, opts or {})
  if not M.options.autostart then return end
  local group = vim.api.nvim_create_augroup("ymm_lsp_features", { clear = true })
  local function use_folds(buf)
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
      vim.wo[win][0].foldmethod = "expr"
      vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
    end
  end
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client or client.name ~= "ymm" then return end
      if M.options.inlayHints and vim.lsp.inlay_hint then vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf }) end
      if M.options.folds and vim.lsp.foldexpr then
        use_folds(ev.buf)
        vim.b[ev.buf].ymm_folds = true
      end
    end,
  })
  -- a y-- buffer shown in another window later gets the same folding
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    callback = function(ev)
      if vim.b[ev.buf].ymm_folds then use_folds(ev.buf) end
    end,
  })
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
