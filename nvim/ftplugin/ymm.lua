if vim.b.did_ftplugin then
  return
end
vim.b.did_ftplugin = true

local bo = vim.bo
bo.commentstring = "~ %s"
bo.comments = ":~"
bo.expandtab = true
bo.shiftwidth = 4
bo.softtabstop = 4
bo.tabstop = 4
bo.formatoptions = bo.formatoptions:gsub("[cro]", "") .. "ro"
bo.smartindent = false
bo.indentexpr = "v:lua.require'ymm.indent'.get(v:lnum)"
bo.indentkeys = "0{,0},0),0],!^F,o,O,e,0#"
vim.b.undo_ftplugin = "setl cms< com< et< sw< sts< ts< fo< si< inde< indk<"
