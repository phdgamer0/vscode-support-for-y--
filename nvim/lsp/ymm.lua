-- Neovim 0.11+ discovers this file as the config of the "ymm" server (vim.lsp.enable("ymm")).
-- Without ymm-lsp installed the cmd points at a name that cannot run, so enabling it does nothing useful but never errors.
local ok, ymm = pcall(require, "ymm")
local bin = ok and ymm.server(ymm.options.cmd) or nil
return {
  cmd = { bin or "ymm-lsp" },
  filetypes = { "ymm" },
  root_markers = { ".git" },
  init_options = ok and ymm.settings() or nil,
  settings = ok and { ymm = ymm.settings() } or nil,
}
