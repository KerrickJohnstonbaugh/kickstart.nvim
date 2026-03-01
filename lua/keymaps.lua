-- auto close parentheses
vim.keymap.set('i', '(', '()<Left>')
vim.keymap.set('i', '[', '[]<Left>')
vim.keymap.set('i', '{', '{}<Left>')
vim.keymap.set('i', '"', '""<Left>')
vim.keymap.set('i', "'", "''<Left>")

-- quickfix naviation
vim.keymap.set('n', '<M-j>', '<cmd>cnext<CR>', { desc = 'Next in quickfix list' })
vim.keymap.set('n', '<M-k>', '<cmd>cprev<CR>', { desc = 'Prev in quickfix list' })
-- jk/kj simultaneously to exit insert mode
vim.keymap.set('i', 'jk', '<ESC>')
vim.keymap.set('i', 'kj', '<ESC>')

-- ZenMode
vim.keymap.set('n', '<M-z>', ':ZenMode<CR>', { desc = 'Enable ZenMode' })
