return {
  'saghen/blink.cmp',
  dependencies = { 'erooke/blink-cmp-latex' },
  opts = {
    sources = {
      -- This adds 'latex' to the list without overwriting lsp, path, etc.
      default = { 'lsp', 'path', 'snippets', 'latex' },
      providers = {
        latex = {
          name = 'Latex',
          module = 'blink-cmp-latex',
          opts = { insert_command = false },
        },
      },
    },
  },
}
