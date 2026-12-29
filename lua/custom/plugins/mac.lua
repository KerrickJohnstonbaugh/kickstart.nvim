-- Plugin settings kept from this Mac's old config. This file sorts after format.lua,
-- so its format_on_save wins. Other settings are in plugin/mac.lua.
return {
  {
    'stevearc/conform.nvim',
    opts = {
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
        return { timeout_ms = 500, lsp_format = 'fallback' }
      end,
      formatters_by_ft = {
        python = { 'ruff_fix', 'ruff_format', 'ruff_organize_imports' },
      },
    },
  },
  {
    'nvim-treesitter/nvim-treesitter',
    -- Python folds need a parser, and init.lua's list doesn't include one
    init = function()
      vim.api.nvim_create_autocmd('VimEnter', {
        once = true,
        callback = function() require('nvim-treesitter').install { 'python' } end,
      })
    end,
  },
}
