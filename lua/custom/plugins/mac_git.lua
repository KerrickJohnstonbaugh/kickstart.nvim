-- Git hunk keymaps and a commit diff viewer, kept from this Mac's old config.
-- init.lua sets up gitsigns itself, with only its signs.

-- Shared state + helpers for viewing a commit's diff, one file at a time, in a
-- dedicated tab. Module-scope (not defined inside on_attach) for two reasons:
-- it needs to survive across separate on_attach calls (one per buffer), and
-- <leader>gn/<leader>gp need to work from *inside* the diff tab itself, whose
-- scratch buffers aren't git-attached buffers gitsigns would normally map on.
local commit_diff = { root = nil, sha = nil, files = nil, idx = nil, tabpage = nil, win_before = nil, win_after = nil }

local function git_root(dir) return vim.fn.systemlist({ 'git', '-C', dir, 'rev-parse', '--show-toplevel' })[1] end

-- Read-only scratch buffer holding `relpath` as of `rev`. Errors (file didn't exist
-- yet, or was deleted) become an empty buffer, which reads as all-additions/all-deletions
-- in the diff, same as `git show`.
local function show_file_at_rev(root, rev, relpath)
  local lines = vim.fn.systemlist { 'git', '-C', root, 'show', rev .. ':' .. relpath }
  if vim.v.shell_error ~= 0 then lines = {} end
  local b = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(b, 0, -1, false, lines)
  vim.bo[b].filetype = vim.filetype.match { filename = relpath } or ''
  vim.bo[b].buftype = 'nofile'
  vim.bo[b].bufhidden = 'wipe'
  vim.bo[b].modifiable = false
  vim.api.nvim_buf_set_name(b, rev .. ':' .. relpath)
  return b
end

-- Open (or, if it's still around, reuse) a vertical diffsplit of `sha`'s own diff
-- (parent..commit) for one file, in a dedicated tab. `before_relpath` differs from
-- `after_relpath` only for renames -- the file lived at a different path pre-commit.
local function open_commit_file_diff(root, sha, before_relpath, after_relpath)
  local before = show_file_at_rev(root, sha .. '^', before_relpath)
  local after = show_file_at_rev(root, sha, after_relpath)

  local tab_valid = commit_diff.tabpage
    and vim.api.nvim_tabpage_is_valid(commit_diff.tabpage)
    and commit_diff.win_before
    and vim.api.nvim_win_is_valid(commit_diff.win_before)
    and commit_diff.win_after
    and vim.api.nvim_win_is_valid(commit_diff.win_after)

  if tab_valid then
    vim.api.nvim_set_current_tabpage(commit_diff.tabpage)
    vim.api.nvim_win_set_buf(commit_diff.win_before, before)
    vim.api.nvim_win_set_buf(commit_diff.win_after, after)
  else
    -- Fresh tab so this doesn't disturb whatever windows/layout you already had.
    vim.cmd 'tabnew'
    commit_diff.tabpage = vim.api.nvim_get_current_tabpage()
    commit_diff.win_before = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(0, before)
    vim.cmd 'vert new'
    commit_diff.win_after = vim.api.nvim_get_current_win()
    vim.api.nvim_win_set_buf(0, after)
  end

  vim.api.nvim_win_call(commit_diff.win_before, function() vim.cmd 'diffthis' end)
  vim.api.nvim_win_call(commit_diff.win_after, function() vim.cmd 'diffthis' end)
  -- The window that got :diffthis first ran it while it was the only diff window in
  -- the tab, so Vim had nothing to diff against yet and couldn't build real fold
  -- regions for it. `:diffupdate` refreshes the shared diff highlighting once both
  -- windows exist, but doesn't reliably rebuild the *fold tree* for a window that
  -- isn't currently focused -- so force it per window with `zx`.
  vim.cmd 'diffupdate'
  for _, win in ipairs { commit_diff.win_before, commit_diff.win_after } do
    vim.api.nvim_win_call(win, function() vim.cmd 'normal! zx' end)
  end
end

-- Jump `commit_diff.files` to `idx` (wrapping around at either end) and show that file's diff.
local function open_commit_diff_index(idx)
  local n = #commit_diff.files
  idx = ((idx - 1) % n) + 1
  commit_diff.idx = idx
  local f = commit_diff.files[idx]
  open_commit_file_diff(commit_diff.root, commit_diff.sha, f.before, f.after)
  pcall(vim.fn.setqflist, {}, 'a', { idx = idx }) -- keep :copen's cursor in sync
  vim.notify(string.format('[%d/%d] %s %s', idx, #commit_diff.files, f.status, f.after), vim.log.levels.INFO)
end

-- Global (not buffer-local): needs to work from inside the diff tab too.
vim.keymap.set('n', '<leader>gn', function()
  if not commit_diff.files then
    vim.notify('No commit file list active -- pick one with <leader>gL first', vim.log.levels.WARN)
    return
  end
  open_commit_diff_index(commit_diff.idx + 1)
end, { desc = 'git commit diff: next changed file' })

vim.keymap.set('n', '<leader>gp', function()
  if not commit_diff.files then
    vim.notify('No commit file list active -- pick one with <leader>gL first', vim.log.levels.WARN)
    return
  end
  open_commit_diff_index(commit_diff.idx - 1)
end, { desc = 'git commit diff: previous changed file' })

return {
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { desc = 'Jump to next git [c]hange' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { desc = 'Jump to previous git [c]hange' })

        -- Actions
        -- visual mode
        map('v', '<leader>hs', function() gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'stage git hunk' })
        map('v', '<leader>hr', function() gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, { desc = 'reset git hunk' })
        -- normal mode
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
        map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
        map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
        map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
        map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
        map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
        map('n', '<leader>hD', function() gitsigns.diffthis '@' end, { desc = 'git [D]iff against last commit' })
        map('n', '<leader>gf', function()
          require('telescope.builtin').git_bcommits {
            attach_mappings = function(prompt_bufnr, _)
              local actions = require 'telescope.actions'
              local action_state = require 'telescope.actions.state'
              actions.select_default:replace(function()
                local entry = action_state.get_selected_entry()
                actions.close(prompt_bufnr)

                local sha = entry.value
                local file = vim.api.nvim_buf_get_name(bufnr)
                local root = git_root(vim.fn.fnamemodify(file, ':h'))
                local relpath = file:sub(#root + 2)

                open_commit_file_diff(root, sha, relpath, relpath)
              end)
              return true
            end,
          }
        end, { desc = 'git [f]ile: commit diff (pick a commit touching this file, view its own diff)' })
        map('n', '<leader>hC', function()
          require('telescope.builtin').git_bcommits {
            attach_mappings = function(prompt_bufnr, _)
              local actions = require 'telescope.actions'
              local action_state = require 'telescope.actions.state'
              actions.select_default:replace(function()
                local entry = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                gitsigns.diffthis(entry.value)
              end)
              return true
            end,
          }
        end, { desc = 'git [C]ommit diffthis (pick via Telescope)' })
        map('n', '<leader>gL', function()
          require('telescope.builtin').git_commits {
            attach_mappings = function(prompt_bufnr, _)
              local actions = require 'telescope.actions'
              local action_state = require 'telescope.actions.state'
              actions.select_default:replace(function()
                local entry = action_state.get_selected_entry()
                actions.close(prompt_bufnr)

                local sha = entry.value
                local file = vim.api.nvim_buf_get_name(bufnr)
                local root = git_root(vim.fn.fnamemodify(file, ':h'))

                local status_lines = vim.fn.systemlist {
                  'git',
                  '-C',
                  root,
                  'diff-tree',
                  '--no-commit-id',
                  '--name-status',
                  '-r',
                  sha,
                }

                local files, qf = {}, {}
                for _, line in ipairs(status_lines) do
                  local parts = vim.split(line, '\t')
                  local status = parts[1]
                  -- Rename/copy entries are "R100\told\tnew" (3 fields); everything else
                  -- is "M\tpath" (2 fields). Last field is always the path at `sha`.
                  local before_path = parts[2]
                  local after_path = parts[#parts]
                  table.insert(files, { status = status, before = before_path, after = after_path })
                  local text = status
                  if before_path ~= after_path then
                    text = string.format('%s %s -> %s', status, before_path, after_path)
                  else
                    text = string.format('%s %s', status, after_path)
                  end
                  table.insert(qf, { filename = root .. '/' .. after_path, lnum = 1, text = text })
                end

                if #files == 0 then
                  vim.notify('No files found for ' .. sha, vim.log.levels.WARN)
                  return
                end

                vim.fn.setqflist({}, ' ', { title = 'Commit ' .. sha:sub(1, 8), items = qf, idx = 1 })
                commit_diff.root = root
                commit_diff.sha = sha
                commit_diff.files = files
                open_commit_diff_index(1)
              end)
              return true
            end,
          }
        end, { desc = 'git [L]ist commit files (pick commit, cycle diffs with gn/gp)' })
        -- Toggles
        map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line' })
        map('n', '<leader>tD', gitsigns.preview_hunk_inline, { desc = '[T]oggle git show [D]eleted' })
      end,
    },
  },
}
