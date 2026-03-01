-- lua/custom/lsp.lua
-- This file defines all your personal LSP server configurations.
-- We 'return' this table so init.lua can pick it up.

return {
  -- Python: Complex setup to use Pyright for logic and Ruff for linting
  pyright = {
    -- workarkound to avoid duplicating hints for unused variables
    -- spent way too much time, but found solution here: https://www.reddit.com/r/neovim/comments/11k5but/how_to_disable_pyright_diagnostics/
    capabilities = (function()
      local pyright_capabilities = vim.lsp.protocol.make_client_capabilities()
      pyright_capabilities.textDocument.publishDiagnostics.tagSupport.valueSet = { 2 }
      pyright_capabilities.workspace.didChangeWatchedFiles.dynamicRegistration = true -- https://www.reddit.com/r/neovim/comments/1ao6c5a/how_to_make_the_lsp_aware_of_changes_made_to/
      return pyright_capabilities
    end)(),
    settings = {
      pyright = {
        -- Using Ruff's import organizer
        disableOrganizeImports = true,
      },
      python = {
        analysis = {
          -- Ignore all files for analysis to exclusively use Ruff for linting
          ignore = { '*' },
          diagnosticSeverityOverrides = {
            reportUnusedVariable = 'warning', -- or anything
          },
        },
      },
    },
  },

  -- Ruff: Fast Python linter
  ruff = {
    settings = {},
  },

  -- Your other languages
  fortls = {},
  matlab_ls = {},
  yamlls = {},
  rust_analyzer = {},
  -- ty = {},
}
