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

-- Move between nvim splits and Rex panes, as vim-tmux-navigator does with tmux.
-- Only when nvim runs directly in Rex; inside tmux the plugin's own maps apply.
-- The other half (Rex passing these keys to nvim) is in Rex's own init.lua.
local rex_cmd = vim.fn.executable 'rex.exe' == 1 and 'rex.exe' or 'rex' -- rex.exe from WSL
if vim.env.REX_BLOCK and not vim.env.TMUX and vim.fn.executable(rex_cmd) == 1 then
  vim.g.tmux_navigator_no_mappings = 1 -- read when the plugin loads, after this file

  -- Whether the last move left nvim, so that <C-\> goes back to that pane
  local left_nvim = false
  vim.api.nvim_create_autocmd('WinEnter', {
    group = vim.api.nvim_create_augroup('rex-navigator', { clear = true }),
    callback = function() left_nvim = false end,
  })

  local function rex(...)
    vim.fn.jobstart { rex_cmd, ... }
    left_nvim = true
  end

  local function navigate(wincmd, leave)
    return function()
      local before = vim.api.nvim_get_current_win()
      if not (wincmd == 'p' and left_nvim) then vim.cmd.wincmd(wincmd) end
      if vim.api.nvim_get_current_win() == before then leave() end
    end
  end

  for key, direction in pairs { h = 'left', j = 'down', k = 'up', l = 'right' } do
    vim.keymap.set('n', '<C-' .. key .. '>', navigate(key, function()
      local args = vim.json.encode { direction = direction, wrap = true }
      rex('api', 'call', '-s', vim.env.REX_BLOCK, 'session.focus_direction', args)
    end), { desc = 'Move focus ' .. direction .. ' (nvim split or Rex pane)' })
  end

  vim.keymap.set('n', '<C-\\>', navigate('p', function()
    rex('do', '-s', vim.env.REX_BLOCK, 'last_pane')
  end), { desc = 'Move focus to the last nvim split or Rex pane' })
end
