-- [[ Custom Keymaps ]]

-- Clear highlights on search when pressing <Esc> in normal mode
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode easily
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Split navigation
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- ZenMode
vim.keymap.set('n', '<M-z>', ':ZenMode<CR>', { desc = 'Enable ZenMode' })

-- Quickfix navigation
vim.keymap.set('n', '<M-j>', '<cmd>cnext<CR>', { desc = 'Next in quickfix list' })
vim.keymap.set('n', '<M-k>', '<cmd>cprev<CR>', { desc = 'Prev in quickfix list' })

-- jk/kj to exit insert mode
vim.keymap.set('i', 'jk', '<ESC>')
vim.keymap.set('i', 'kj', '<ESC>')

-- Auto-close brackets/quotes
vim.keymap.set('i', '(', '()<Left>')
vim.keymap.set('i', '[', '[]<Left>')
vim.keymap.set('i', '{', '{}<Left>')
vim.keymap.set('i', '\"', '\"\"<Left>')
vim.keymap.set('i', '\'', '\'\'<Left>')
