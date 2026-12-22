-- Sleigh (*.slg). Hover, go to definition, completion and diagnostics come from the language
-- server (`sleigh lsp`, enabled in plugin/sleigh.lua). This file adds the run keys:
--   <leader>t  run this file's tests; failures go to the quickfix list
--   <leader>r  run tests, then main, in a terminal below
--   <leader>w  rerun on every save in a terminal on the right

vim.bo.commentstring = '# %s'
vim.bo.comments = ':#'
vim.bo.expandtab = true
vim.bo.shiftwidth = 2
vim.bo.softtabstop = 2

-- `-` is subtraction here, not part of a name: w, *, ciw stop at it (the global config adds it to iskeyword).
vim.opt_local.iskeyword:remove '-'

-- :make runs this file's tests. The file name is echoed first because sleigh reports test failures by line only.
vim.bo.makeprg = [[(echo "FILE %:p"; sleigh %:p --test 2>&1) \| sed -E 's/\x1b\[[0-9;]*m//g']]
vim.bo.errorformat = table.concat({
  '%PFILE %f', -- remember the file for the lines that follow
  'error %f:%l:%c: %m', -- syntax error
  'error %f: line %l: %m', -- error while loading
  '%E✗ %m', -- failed test: its label…
  '%C    line %l: %m', -- …and where/why
  '%C    %m',
  '%-G%.%#', -- ignore everything else (passes, summary)
}, ',')

local buf = vim.api.nvim_get_current_buf()

local function map(lhs, rhs, desc)
  vim.keymap.set('n', lhs, rhs, { buffer = buf, desc = desc })
end

map('<leader>t', function()
  vim.cmd 'silent update'
  vim.cmd 'silent make!'
  local failures = vim.tbl_filter(function(q) return q.valid == 1 end, vim.fn.getqflist())
  vim.fn.setqflist({}, 'r', { title = 'sleigh tests', items = failures })
  if #failures == 0 then
    return vim.notify('all tests pass', vim.log.levels.INFO, { title = 'sleigh' })
  end
  vim.cmd 'cfirst'
  vim.notify(failures[1].text, vim.log.levels.ERROR, { title = ('sleigh: %d failing'):format(#failures) })
end, 'Sleigh: run tests')

--- Run sleigh on this file in a terminal split, keeping the cursor where it is.
local function in_terminal(split, extra)
  vim.cmd 'silent update'
  local file = vim.fn.shellescape(vim.fn.expand '%:p')
  vim.cmd(split .. ' | terminal sleigh ' .. file .. extra)
  vim.cmd 'wincmd p'
end
map('<leader>r', function() in_terminal('botright 12split', '') end, 'Sleigh: run tests, then main')
map('<leader>w', function() in_terminal('botright vsplit', ' --watch') end, 'Sleigh: rerun on save')
