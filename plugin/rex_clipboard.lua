-- In Rex on a machine with no clipboard tool, such as a server, send yanks through
-- the terminal (OSC 52) to the clipboard of the computer Rex is viewed from.
-- Machines where Neovim finds a clipboard tool are left as they are.
if not vim.env.REX_BLOCK or vim.fn['provider#clipboard#Executable']() ~= '' then return end

local osc52 = require 'vim.ui.clipboard.osc52'
local last = {} -- the last yank to each register: { lines, type }

local function copy(reg)
  local send = osc52.copy(reg)
  return function(lines, regtype)
    last[reg] = { lines, regtype }
    send(lines)
  end
end

-- p puts nvim's own last yank. Reading the real clipboard through the terminal can
-- prompt or wait 10 seconds; use the terminal's paste (cmd+v) for that.
local function paste(reg)
  return function() return last[reg] or { vim.fn.getreg('0', 1, true), vim.fn.getregtype '0' } end
end

vim.g.clipboard = {
  name = 'OSC 52 (copy only)',
  copy = { ['+'] = copy '+', ['*'] = copy '*' },
  paste = { ['+'] = paste '+', ['*'] = paste '*' },
}

-- The check above loaded the provider without a tool, so load it again
vim.g.loaded_clipboard_provider = nil
vim.cmd.runtime 'autoload/provider/clipboard.vim'
