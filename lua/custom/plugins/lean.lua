-- Lean 4: infoview, unicode abbreviations, highlighting and the language server.
-- Don't add leanls to custom/lsp.lua: this plugin starts it with elan's lean.
return {
  'Julian/lean.nvim',
  event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },
  dependencies = { 'nvim-telescope/telescope.nvim' }, -- for :Telescope loogle
  init = function()
    ---@type lean.Config
    vim.g.lean_config = { mappings = true }
  end,
}
