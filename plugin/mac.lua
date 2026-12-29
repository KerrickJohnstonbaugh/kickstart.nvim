-- Settings kept from this Mac's old config. Loaded after init.lua, so they win.
-- Plugin settings are in lua/custom/plugins/mac.lua and mac_git.lua.

-- Fold with treesitter, starting with every fold open
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevelstart = 99
vim.o.foldlevel = 99 -- for the first window, which exists before this file runs
-- Show a closed fold's first line with its normal colors, not a "+-- N lines" summary
vim.o.foldtext = ''
-- Don't open folds when a search or a { } ( ) [[ ]] motion lands on one
vim.opt.foldopen:remove { 'search', 'block' }

vim.keymap.set('n', ']f', 'zj', { desc = 'Next fold start' })
vim.keymap.set('n', '[f', 'zk', { desc = 'Previous fold start' })
-- Closes every window in the tab, such as both sides of a git diff
vim.keymap.set('n', '<leader><Esc>', '<cmd>tabclose<CR>', { desc = 'Close current tab' })

-- Format on save is off until :FormatEnable. See format_on_save in custom/plugins/mac.lua.
vim.g.disable_autoformat = true
vim.api.nvim_create_user_command('FormatDisable', function(args)
  if args.bang then
    vim.b.disable_autoformat = true -- only this buffer
  else
    vim.g.disable_autoformat = true
  end
end, { desc = 'Disable autoformat-on-save', bang = true })
vim.api.nvim_create_user_command('FormatEnable', function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, { desc = 'Re-enable autoformat-on-save' })

-- Merged with the pyright settings in custom/lsp.lua
vim.lsp.config('pyright', { settings = { python = { pythonVersion = '3.13' } } })
