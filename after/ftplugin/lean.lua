-- Richer Lean colours on top of what the language server provides
local hl = vim.api.nvim_set_hl
hl(0, '@lsp.type.variable.lean', { link = '@variable.parameter' }) -- variables and hypotheses
hl(0, 'leanTactic', { link = 'String' }) -- green, to stand apart from purple commands

-- Lean marks commands and tactics alike as "keyword"; recolour the indented ones
vim.api.nvim_create_autocmd('LspTokenUpdate', {
  group = vim.api.nvim_create_augroup('lean-tactics', { clear = true }),
  callback = function(args)
    local token = args.data.token
    if vim.bo[args.buf].filetype == 'lean' and token.type == 'keyword' and token.start_col > 0 then
      vim.lsp.semantic_tokens.highlight_token(token, args.buf, args.data.client_id, 'leanTactic')
    end
  end,
})
