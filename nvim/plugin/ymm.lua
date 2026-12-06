if vim.g.loaded_ymm then return end
vim.g.loaded_ymm = true

require("ymm.treesitter").ensure()

-- indentation from the "format" object of the project's ymm.json (the settings ymm-lsp formats with);
-- scheduled so it wins over ftplugin and after/ftplugin settings
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ymm_project_format", { clear = true }),
  pattern = "ymm",
  callback = function(ev)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then require("ymm").apply_project_format(ev.buf) end
    end)
  end,
})
