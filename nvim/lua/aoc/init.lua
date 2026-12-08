-- aoc.nvim: drive the `aoc` CLI without leaving Neovim.
-- Every call shells out to `aoc … --json` asynchronously; the CLI owns all state.
local M = {}

M.config = {
  cmd = 'aoc',
  root = vim.fn.expand '~/Code/jewell-lgtm/aaaaadventofcode',
  test_on_save = true, -- inline results after every save in a solutions file; toggle with :Aoc watch
  popup_on_save = true, -- …plus the results float, without stealing the cursor
  -- :Aoc opens the reading tab for a part you haven't started, the coding tab once you have.
  -- 'auto' | 'read' | 'code'
  open_mode = 'auto',
  keys = true,
}

local state = { info = nil, running = false, watch = false, tabs = {}, tabkey = nil, mode = nil }

--- day.json's mtime: when it changes (a submit, `aoc puzzle -f` in a shell), the cached info is stale.
local function day_json_mtime(i)
  local st = i and vim.uv.fs_stat(('%s/solutions/%d/day%02d/day.json'):format(M.config.root, i.year, i.day))
  return st and (st.mtime.sec .. '.' .. st.mtime.nsec) or nil
end

local function set_info(info)
  state.info = info
  state.info_mtime = day_json_mtime(info)
end

-- ── helpers ────────────────────────────────────────────────────────────────

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = 'aoc' })
end

--- cwd for the CLI: the current buffer's dir when it's inside the repo (target = that day), else repo root.
local function cwd()
  local dir = vim.fn.expand '%:p:h'
  if dir ~= '' and vim.startswith(dir, M.config.root) then
    return dir
  end
  return M.config.root
end

--- Run `aoc <args> --json`, decode the result, call cb(data) on the main loop.
function M.cli(args, cb, opts)
  opts = opts or {}
  local cmd = vim.list_extend({ M.config.cmd }, args)
  table.insert(cmd, '--json')
  if not opts.silent then
    state.running = true
    vim.cmd.redrawstatus()
  end
  vim.system(cmd, { cwd = opts.cwd or cwd(), text = true }, function(res)
    vim.schedule(function()
      state.running = false
      vim.cmd.redrawstatus()
      local lines = vim.split(vim.trim(res.stdout or ''), '\n')
      local ok, data = pcall(vim.json.decode, lines[#lines] or '')
      if not ok or type(data) ~= 'table' then
        if opts.on_error then return opts.on_error((res.stderr or '') .. (res.stdout or '')) end
        notify(('aoc %s failed:\n%s%s'):format(table.concat(args, ' '), res.stdout or '', res.stderr or ''), vim.log.levels.ERROR)
        return
      end
      if data.error then
        if opts.on_error then return opts.on_error(data.error) end
        notify(data.error, vim.log.levels.ERROR)
        return
      end
      for _, w in ipairs(data.warnings or {}) do
        notify(w.warning, vim.log.levels.WARN)
      end
      cb(data)
    end)
  end)
end

--- opts.focus = false: show without taking the cursor; closes on your next move/keystroke.
local function float(lines, title, hl, opts)
  opts = opts or {}
  local focus = opts.focus ~= false
  if state.float and vim.api.nvim_win_is_valid(state.float) then
    pcall(vim.api.nvim_win_close, state.float, true) -- one result at a time
  end
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].bufhidden = 'wipe'
  vim.bo[buf].modifiable = false
  local width = 20
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l))
  end
  width = math.min(width + 2, math.floor(vim.o.columns * 0.8))
  local rows = 0
  for _, l in ipairs(lines) do
    rows = rows + math.max(1, math.ceil(vim.fn.strdisplaywidth(l) / math.max(width - 2, 1)))
  end
  local height = math.min(rows, math.floor(vim.o.lines * 0.7))
  local from_buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_open_win(buf, focus, {
    relative = 'editor',
    row = math.floor((vim.o.lines - height) / 2) - 1,
    col = math.floor((vim.o.columns - width) / 2),
    width = width,
    height = height,
    style = 'minimal',
    border = 'rounded',
    title = ' ' .. title .. ' ',
    title_pos = 'center',
  })
  if hl then
    vim.wo[win].winhighlight = 'FloatBorder:' .. hl
  end
  -- error messages are long: wrap instead of clipping at the float's edge
  vim.wo[win].wrap = true
  vim.wo[win].linebreak = true
  vim.wo[win].breakindent = true
  for _, key in ipairs { 'q', '<Esc>', '<CR>' } do
    vim.keymap.set('n', key, '<cmd>close<cr>', { buffer = buf, nowait = true })
  end
  -- results are transient: close when you move away, and when the next result replaces this one
  local close = function()
    vim.schedule(function()
      pcall(vim.api.nvim_win_close, win, true)
    end)
    return true -- removes the autocmd
  end
  if focus then
    vim.api.nvim_create_autocmd('WinLeave', { buffer = buf, once = true, callback = close })
  else
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'InsertEnter', 'BufWritePre', 'BufLeave' }, { buffer = from_buf, once = true, callback = close })
  end
  state.float = win
  return buf
end

local function ms(n)
  return n < 1000 and ('%dms'):format(n) or ('%.2fs'):format(n / 1000)
end

local function log_lines(log, out)
  for _, l in ipairs(vim.split(vim.trim(log or ''), '\n')) do
    if l ~= '' then
      table.insert(out, '  │ ' .. l)
    end
    if #out > 200 then
      break
    end
  end
end

--- Line of the n-th [[example]] in examples.toml, for quickfix jumps.
local function example_line(file, n)
  local i, count = 0, 0
  for line in io.lines(file) do
    i = i + 1
    if line:match '^%[%[example%]%]' then
      count = count + 1
      if count == n then
        return i
      end
    end
  end
  return 1
end

-- ── commands ───────────────────────────────────────────────────────────────

local function target_args(fargs)
  return fargs or {}
end

-- ── modes: a reading tab (puzzle │ example / input) and a coding tab (solution) ──

local esc = vim.fn.fnameescape

local function valid(tab)
  return tab and vim.api.nvim_tabpage_is_valid(tab)
end

local function read_only(opts)
  vim.bo.readonly = true
  vim.bo.modifiable = false
  vim.wo.wrap = opts.wrap
  vim.wo.linebreak = opts.wrap
end

--- Tabs belong to one day. Switching days closes the old read/exec tabs and reuses the code tab,
--- so there are always just three.
local function day_tabs(info)
  local key = info.year .. '/' .. info.day
  if state.tabkey ~= key then
    local old = state.tabs
    if valid(old.exec) then
      -- stop the watcher; deleting its terminal buffer closes the tab
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(old.exec)) do
        local buf = vim.api.nvim_win_get_buf(win)
        if vim.bo[buf].buftype == 'terminal' then
          pcall(vim.fn.jobstop, vim.b[buf].terminal_job_id)
          pcall(vim.api.nvim_buf_delete, buf, { force = true })
        end
      end
    end
    if valid(old.read) and #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(old.read))
    end
    state.tabs, state.tabkey = { code = valid(old.code) and old.code or nil }, key
  end
  return state.tabs
end

--- Tiled (non-floating) windows of a tab: incline labels, notifications etc. are floats.
local function tiled(tab)
  return vim.tbl_filter(function(w)
    return vim.api.nvim_win_get_config(w).relative == ''
  end, vim.api.nvim_tabpage_list_wins(tab))
end

--- The current tab can host the coding layout if it's a fresh nvim (one empty buffer or a dashboard)
--- or it's just showing a file from this day, e.g. `nvim solutions/2015/day01/python/part2.py`.
local function reusable_tab(info)
  local wins = tiled(0)
  local buf = wins[1] and vim.api.nvim_win_get_buf(wins[1])
  if #wins ~= 1 or vim.bo[buf].modified then
    return false
  end
  local name = vim.api.nvim_buf_get_name(buf)
  return name == '' or vim.bo[buf].filetype:match 'dashboard' ~= nil or vim.startswith(name, vim.fs.dirname(info.dir) .. '/')
end

--- Reading mode: puzzle on the left; example above the real input on the right.
function M.read()
  local info = state.info
  if not info then
    return M.open {}
  end
  local tabs = day_tabs(info)
  state.mode = 'read'
  if valid(tabs.read) then
    vim.api.nvim_set_current_tabpage(tabs.read)
    vim.cmd 'checktime' -- puzzle.md gains part 2 after you solve part 1
    return
  end
  vim.cmd('tabnew ' .. esc(info.puzzle))
  vim.cmd 'tabmove 0' -- fixed order: 1 read · 2 code · 3 run
  tabs.read = vim.api.nvim_get_current_tabpage()
  local puzzle = vim.api.nvim_get_current_win()
  read_only { wrap = true }
  -- Inline examples (e.g. 2015 day 1) only exist in examples.toml, so fall back to that.
  vim.cmd('botright vsplit ' .. esc(info.exampleFile or info.examples))
  if vim.fn.filereadable(info.input) == 1 then
    vim.cmd('belowright split ' .. esc(info.input))
    read_only { wrap = false }
  end
  vim.api.nvim_set_current_win(puzzle)
end

--- Coding mode: just the solution for the current part.
function M.code()
  local info = state.info
  if not info then
    return M.open {}
  end
  local tabs = day_tabs(info)
  local file = info.solution[tostring(info.part)]
  state.mode = 'code'
  if valid(tabs.code) then
    vim.api.nvim_set_current_tabpage(tabs.code)
  elseif reusable_tab(info) and not (valid(tabs.read) and vim.api.nvim_get_current_tabpage() == tabs.read) then
    tabs.code = vim.api.nvim_get_current_tabpage()
  else
    vim.cmd 'tabnew'
    tabs.code = vim.api.nvim_get_current_tabpage()
  end
  local main = tiled(0)[1]
  if main and vim.api.nvim_win_get_config(0).relative ~= '' then
    pcall(vim.api.nvim_win_close, 0, false) -- a result float had focus
    vim.api.nvim_set_current_win(main)
  end
  if vim.api.nvim_buf_get_name(0) ~= file then
    vim.cmd.edit(esc(file))
  end
end

--- Run mode: a terminal tab running `aoc watch` (examples rerun on every save), last in the tab order.
--- `opts.background`: create/refresh it without leaving the current tab.
function M.exec(opts)
  opts = opts or {}
  local from = vim.api.nvim_get_current_tabpage()
  local info = state.info
  if not info then
    return M.open {}
  end
  local tabs = day_tabs(info)
  if valid(tabs.exec) and tabs.exec_part == info.part then
    if opts.background then
      return
    end
    state.mode = 'exec'
    vim.api.nvim_set_current_tabpage(tabs.exec)
    vim.cmd 'startinsert' -- follow the output
    return
  end
  if valid(tabs.exec) then
    -- Part changed since the watcher started: restart it for the new part.
    vim.api.nvim_set_current_tabpage(tabs.exec)
    vim.cmd 'enew'
  else
    vim.cmd '$tabnew'
    tabs.exec = vim.api.nvim_get_current_tabpage()
  end
  tabs.exec_part = info.part
  vim.fn.jobstart({ M.config.cmd, 'watch', 'p' .. info.part }, { term = true, cwd = info.dir })
  vim.bo.bufhidden = 'wipe'
  if opts.background then
    vim.api.nvim_set_current_tabpage(from)
  else
    state.mode = 'exec'
    vim.cmd 'startinsert'
  end
end

--- read → code → run → read
function M.toggle()
  if state.mode == 'read' then
    M.code()
  elseif state.mode == 'code' then
    M.exec()
  else
    M.read()
  end
end

local function same_file(a, b)
  local ok1, x = pcall(vim.fn.readfile, a)
  local ok2, y = pcall(vim.fn.readfile, b)
  return ok1 and ok2 and table.concat(x, '\n') == table.concat(y, '\n')
end

--- You've started a part once its file differs from the template, and for part 2 also from the
--- part 1 copy it starts as (you haven't read part 2 until you've changed something).
local function started(info)
  local p = tostring(info.part)
  if same_file(info.solution[p], info.template[p]) then
    return false
  end
  -- (one file for both parts, e.g. Go's solution.go: part 2 can't be "still a copy" of part 1)
  return not (info.part == 2 and info.solution['2'] ~= info.solution['1'] and same_file(info.solution['2'], info.solution['1']))
end

--- :Aoc [target]: start/resume a day. Coding tab first (Tab/S-Tab switch), reading tab on top if you haven't started.
function M.open(fargs)
  M.cli(vim.list_extend({ 'info' }, fargs or {}), function(info)
    set_info(info)
    local mode = M.config.open_mode
    if mode == 'auto' then
      mode = started(info) and 'code' or 'read'
    end
    -- Build both tabs (1 read · 2 code), then land on the right one. Test results show inline
    -- in the code after every save; :Aoc exec still opens a watch terminal tab on demand.
    M.code()
    M.read()
    if mode == 'code' then
      M.code()
    end
    notify(('%d day %d%s · part %d · %s%s'):format(info.year, info.day, info.title and (': ' .. info.title) or '', info.part, info.langName, info.langReason and ('\n' .. info.langReason) or ''))
  end)
end

--- Refresh cached info for the statusline (silent).
function M.refresh()
  M.cli({ 'info' }, function(info)
    set_info(info)
    vim.cmd.redrawstatus()
  end, { silent = true })
end

--- Results float + quickfix for a test run. opts.focus = false for the automatic on-save popup.
local function render_test(r, opts)
  local lines = {}
  local qf = {}
  for _, e in ipairs(r.examples) do
    table.insert(lines, ('%s example %d  want %s  got %s  %s%s'):format(e.pass and '✓' or '✗', e.index, e.expected, e.answer or 'error', ms(e.ms), e.auto and '  (auto)' or ''))
    if not e.pass or vim.trim(e.log or '') ~= '' then
      log_lines(e.log, lines)
    end
    if not e.pass and state.info then
      table.insert(qf, {
        filename = state.info.examples,
        lnum = example_line(state.info.examples, e.index),
        text = ('example %d: want %s got %s'):format(e.index, e.expected, e.answer or 'error'),
      })
    end
  end
  vim.fn.setqflist(qf, 'r')
  vim.fn.setqflist({}, 'a', { title = 'aoc test' })
  local title = ('%d/%d · part %d · %s'):format(r.year, r.day, r.part, r.lang)
  if r.pass and M.config.quiet_pass then
    return notify('✓ all examples pass · ' .. title)
  end
  float(lines, (r.pass and '✓ ' or '✗ ') .. title, r.pass and 'DiagnosticOk' or 'DiagnosticError', opts)
end

--- A real-input result (`aoc run`, or `aoc test` on a part with no examples).
local function render_run(r, opts)
  local lines = {}
  log_lines(r.log, lines)
  local verdict = r.match == true and '✓ matches accepted answer' or r.match == false and ('✗ accepted answer is ' .. r.accepted) or 'unsubmitted, :Aoc submit'
  table.insert(lines, 1, ('⭐ %s   %s   %s'):format(r.answer or ('exit ' .. r.code), ms(r.ms or 0), verdict))
  vim.fn.setreg('+', r.answer or '')
  float(lines, ('%d/%d part %d · input.txt'):format(r.year, r.day, r.part), (r.match == false or r.ok == false) and 'DiagnosticError' or nil, opts)
end

function M.test(fargs)
  M.cli(vim.list_extend({ 'test' }, fargs or {}), function(r)
    if not r.examples then
      return render_run(r) -- no examples for this part: the CLI ran the real input
    end
    render_test(r)
  end)
end

function M.run(fargs)
  M.cli(vim.list_extend({ 'run' }, fargs or {}), function(r) render_run(r) end)
end

function M.submit(fargs)
  -- Dry run first (refuses known-wrong answers, failing examples), then confirm.
  M.cli(vim.list_extend({ 'run' }, fargs or {}), function(r)
    if not r.answer then
      return notify('solution failed: exit ' .. tostring(r.code), vim.log.levels.ERROR)
    end
    if r.match == true then
      return notify('already accepted: ' .. r.answer)
    end
    vim.ui.select({ 'Submit ' .. r.answer, 'Cancel' }, { prompt = ('%d day %d part %d → %s?'):format(r.year, r.day, r.part, r.answer) }, function(choice)
      if not choice or choice == 'Cancel' then
        return
      end
      M.cli(vim.list_extend({ 'submit', '-y' }, fargs or {}), function(s)
        local msgs = {
          correct = '⭐ correct!' .. (s.part == 1 and ' Part 2 is unlocked' or ''),
          done = 'already solved on the site',
          high = '✗ too high',
          low = '✗ too low',
          wrong = '✗ wrong',
          wait = '⏳ too soon',
        }
        local msg = (msgs[s.verdict] or s.message or s.verdict) .. (s.waitSeconds and (' (wait ' .. s.waitSeconds .. 's)') or '')
        notify(msg, (s.verdict == 'correct' or s.verdict == 'done') and vim.log.levels.INFO or vim.log.levels.WARN)
        if s.verdict == 'correct' then
          M.refresh()
          if s.part == 1 then
            -- Part 2 is unlocked: refetch, re-read info (part, solution file), show the puzzle.
            M.cli({ 'info' }, function(info)
              set_info(info)
              local code = state.tabs.code
              local win = valid(code) and tiled(code)[1]
              if win then
                vim.api.nvim_win_call(win, function()
                  vim.cmd.edit(esc(info.solution['2']))
                end)
              end
              M.puzzle(true)
              notify 'Part 2 unlocked: read tab updated, part2 starts as a copy of part 1'
            end)
          end
        end
      end)
    end)
  end)
end

--- Reading mode, optionally refetching the puzzle first (part 2 after solving part 1).
function M.puzzle(refresh)
  if not refresh and state.info then
    return M.read()
  end
  M.cli(refresh and { 'puzzle', '-f' } or { 'puzzle' }, function()
    M.read()
  end)
end

function M.examples()
  M.cli({ 'info' }, function(info)
    vim.cmd('split ' .. vim.fn.fnameescape(info.examples))
  end)
end

function M.lang(fargs)
  M.cli(vim.list_extend({ 'lang' }, fargs or {}), function(r)
    if fargs and #fargs > 0 then
      M.open {}
    else
      notify((r.lang or 'none') .. (r.reason and (': ' .. r.reason) or ''))
    end
  end)
end

function M.status(fargs)
  M.cli(vim.list_extend({ 'status' }, fargs or {}), function(r)
    local lines = {}
    for _, y in ipairs(r.years) do
      local cells = {}
      for _, d in ipairs(y.days) do
        table.insert(cells, d.stars == 2 and '★' or d.stars == 1 and '☆' or d.attempted and '·' or ' ')
      end
      table.insert(lines, ('%d  %s  %2d★'):format(y.year, table.concat(cells), y.stars))
    end
    float(lines, 'stars')
  end)
end

function M.verify(fargs)
  notify 'verifying… (this reruns every solved part)'
  M.cli(vim.list_extend({ 'verify' }, fargs or {}), function(r)
    local lines, qf = {}, {}
    for _, row in ipairs(r.rows) do
      if not row.pass and not row.todo then
        table.insert(lines, ('✗ %d %2d p%d %-10s want %s got %s'):format(row.year, row.day, row.part, row.lang, row.expected, row.answer or 'error'))
        table.insert(qf, { filename = ('%s/solutions/%d/day%02d/%s'):format(M.config.root, row.year, row.day, row.lang), text = lines[#lines] })
      end
    end
    vim.fn.setqflist(qf, 'r')
    table.insert(lines, 1, ('%d/%d pass'):format(#r.rows - #qf, #r.rows))
    float(lines, 'verify', r.pass and 'DiagnosticOk' or 'DiagnosticError')
  end)
end

--- Toggle: run :Aoc test on every save inside a solutions day dir.
function M.watch()
  state.watch = not state.watch
  notify('test on save ' .. (state.watch and 'on' or 'off'))
end

-- ── gallery ────────────────────────────────────────────────────────────────

--- Telescope picker over machine-gallery/YYYY/dayDD/<lang>/<solution>. <CR> opens, <C-v> vsplits (compare languages).
function M.gallery(fargs)
  local root = M.config.root .. '/machine-gallery'
  local langs_dir = M.config.root .. '/langs'
  local entries = {}
  for _, day in ipairs(vim.fn.glob(root .. '/*/day*', false, true)) do
    local meta = vim.fn.filereadable(day .. '/day.json') == 1 and vim.json.decode(table.concat(vim.fn.readfile(day .. '/day.json'), '\n')) or {}
    for _, langdir in ipairs(vim.fn.glob(day .. '/*/', false, true)) do
      local lang = vim.fn.fnamemodify(langdir:gsub('/$', ''), ':t')
      local spec = langs_dir .. '/' .. lang .. '/lang.json'
      if vim.fn.filereadable(spec) == 1 then
        local l = vim.json.decode(table.concat(vim.fn.readfile(spec), '\n'))
        local filter = fargs and fargs[1]
        if not filter or filter == lang or (meta.title or ''):lower():find(filter:lower(), 1, true) then
          local y, d = day:match '(%d+)/day(%d+)$'
          table.insert(entries, {
            display = ('%s/%s %-26s %s'):format(y, d, meta.title or '', lang),
            file = langdir .. l.solution['1'],
            file2 = langdir .. l.solution['2'],
          })
        end
      end
    end
  end
  if _G.Snacks and Snacks.picker then
    local items = {}
    for _, e in ipairs(entries) do
      table.insert(items, { text = e.display, file = e.file, part2 = e.file2 })
    end
    return Snacks.picker {
      title = 'AoC gallery (🤖 agent-written): <CR> part 1 · <C-t> part 2',
      items = items,
      format = 'text',
      preview = 'file',
      confirm = function(picker, item)
        picker:close()
        if item then vim.cmd.edit(item.file) end
      end,
      actions = {
        part2 = function(picker, item)
          picker:close()
          if item then vim.cmd.edit(item.part2) end
        end,
      },
      win = { input = { keys = { ['<C-t>'] = { 'part2', mode = { 'i', 'n' } } } } },
    }
  end
  local ok, pickers = pcall(require, 'telescope.pickers')
  if not ok then
    return vim.ui.select(entries, { prompt = 'gallery', format_item = function(e) return e.display end }, function(e)
      if e then vim.cmd.edit(e.file) end
    end)
  end
  local finders = require 'telescope.finders'
  local conf = require('telescope.config').values
  local actions = require 'telescope.actions'
  local action_state = require 'telescope.actions.state'
  pickers
    .new({}, {
      prompt_title = 'AoC gallery: <CR> part 1 · <C-t> part 2 · <C-v> vsplit to compare',
      finder = finders.new_table {
        results = entries,
        entry_maker = function(e)
          return { value = e, display = e.display, ordinal = e.display, path = e.file }
        end,
      },
      sorter = conf.generic_sorter {},
      previewer = conf.file_previewer {},
      attach_mappings = function(buf, map)
        actions.select_default:replace(function()
          actions.close(buf)
          vim.cmd.edit(action_state.get_selected_entry().value.file)
        end)
        map('i', '<C-t>', function()
          actions.close(buf)
          vim.cmd.edit(action_state.get_selected_entry().value.file2)
        end)
        return true
      end,
    })
    :find()
end

-- ── inline results: after each save, a summary next to `solve`, failures as diagnostics ──

local ns = vim.api.nvim_create_namespace 'aoc_inline'

--- The line to hang results on: the definition of solve/part1/part2 (any language), else line 1.
local function anchor_line(buf, part)
  local defs = { 'def ', 'sub ', 'fn ', 'func ', 'defn ', 'function ', 'let ', 'static ', 'fun ', 'proc ', 'pub fn ', '%-spec ' }
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local lower = line:lower()
    if lower:find('part' .. part, 1, true) or lower:find('solve', 1, true) then
      for _, d in ipairs(defs) do
        if lower:find(d, 1, true) or lower:match '^%s*solve' or lower:match('^%s*part' .. part) then
          return i - 1
        end
      end
    end
  end
  return 0
end

local function show(buf, line, text, hl)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  vim.api.nvim_buf_set_extmark(buf, ns, line, 0, { virt_text = { { '  ' .. text, hl } }, virt_text_pos = 'eol', hl_mode = 'combine' })
end

local pending = {}
function M.inline_test(buf)
  if pending[buf] == 'running' then
    pending[buf] = 'again' -- saved mid-run: rerun once this one finishes
    return
  end
  pending[buf] = 'running'
  local file = vim.api.nvim_buf_get_name(buf)
  local info = state.info
  -- test the part this file is (Part1.hs tests part 1 even after part 1 is solved); a shared file follows the day
  local sol = info and info.solution or {}
  local part = (file == sol['1'] and file ~= sol['2']) and 1 or file == sol['2'] and 2 or (info and info.part or 1)
  local line = anchor_line(buf, part)
  show(buf, line, '⏳ testing…', 'Comment')
  M.cli({ 'test', 'p' .. part }, function(r)
    local again = pending[buf] == 'again'
    pending[buf] = nil
    if again then return M.inline_test(buf) end
    if not vim.api.nvim_buf_is_valid(buf) then return end
    line = anchor_line(buf, r.part or part)
    local diags = {}
    if not r.examples then -- no examples for this part: the CLI ran the real input
      local log = vim.trim(r.log or '')
      if r.ok == false then
        show(buf, line, ('✗ real input: exit %s'):format(r.code), 'DiagnosticError')
      else
        show(buf, line, ('⭐ real input: %s%s'):format(r.answer, r.match == true and '  ✓' or r.match == false and '  ✗ wrong' or ''), r.match == false and 'DiagnosticError' or 'DiagnosticInfo')
      end
      vim.diagnostic.set(ns, buf, log ~= '' and { { lnum = line, col = 0, severity = r.ok == false and vim.diagnostic.severity.ERROR or vim.diagnostic.severity.HINT, source = 'aoc', message = 'input.txt:\n' .. log } } or {}, { virtual_text = false })
      if M.config.popup_on_save and vim.api.nvim_get_current_buf() == buf then
        render_run(r, { focus = false })
      end
      return
    end
    local passed, first_fail = 0, nil
    for _, e in ipairs(r.examples) do
      if e.pass then
        passed = passed + 1
      else
        first_fail = first_fail or e
      end
      local log = vim.trim(e.log or '')
      if not e.pass or log ~= '' then
        table.insert(diags, {
          lnum = line,
          col = 0,
          severity = e.pass and vim.diagnostic.severity.HINT or vim.diagnostic.severity.ERROR,
          source = 'aoc',
          message = ('ex %d: %s%s'):format(
            e.index,
            e.pass and ('✓ ' .. e.expected) or ('want ' .. e.expected .. ' got ' .. (e.answer or 'error')),
            log ~= '' and ('\n' .. log) or ''
          ),
        })
      end
    end
    local total = #r.examples
    if passed == total then
      show(buf, line, ('✓ %d/%d examples'):format(passed, total), 'DiagnosticOk')
    else
      show(buf, line, ('✗ %d/%d examples (want %s got %s · ex %d)'):format(passed, total, first_fail.expected, first_fail.answer or 'error', first_fail.index), 'DiagnosticError')
    end
    vim.diagnostic.set(ns, buf, diags, { virtual_text = false })
    if M.config.popup_on_save and vim.api.nvim_get_current_buf() == buf then
      render_test(r, { focus = false })
    end
  end, { cwd = vim.fs.dirname(file), silent = true, on_error = function(msg)
    pending[buf] = nil
    if not vim.api.nvim_buf_is_valid(buf) then return end
    show(buf, line, '✗ ' .. (vim.split(msg, '\n')[1] or 'error'):sub(1, 100), 'DiagnosticError')
    -- compiler errors: each `File.ext:LINE:COL: …` block becomes a diagnostic on that line (else on solve)
    local name, diags = vim.fs.basename(file), {}
    local cur
    for _, l in ipairs(vim.split(msg, '\n')) do
      local f, ln, col = l:match '^([%w_%-%.]+):(%d+):(%d+):'
      if f == name then
        cur = { lnum = tonumber(ln) - 1, col = tonumber(col) - 1, severity = vim.diagnostic.severity.ERROR, source = 'aoc', message = l }
        table.insert(diags, cur)
      elseif cur then
        cur.message = cur.message .. '\n' .. l
      end
    end
    if #diags == 0 then
      diags = { { lnum = line, col = 0, severity = vim.diagnostic.severity.ERROR, source = 'aoc', message = msg } }
    end
    vim.diagnostic.set(ns, buf, diags, { virtual_text = false })
    if M.config.popup_on_save and vim.api.nvim_get_current_buf() == buf then
      float(vim.split(vim.trim(msg), '\n'), '✗ build failed', 'DiagnosticError', { focus = false })
    end
  end })
end

-- ── menu: the one keymap ─────────────────────────────────────────────────

--- Every action in one picker (vim.ui.select, so snacks/telescope styling applies). Most useful first.
M.actions = {
  { 'test examples', function() M.test {} end },
  { 'run real input', function() M.run {} end },
  { 'submit', function() M.submit {} end },
  { 'read tab: puzzle · example · input', function() M.read() end },
  { 'code tab: solution', function() M.code() end },
  { 'run tab: aoc watch', function() M.exec() end },
  { 'open today / this day', function() M.open {} end },
  { 'next unattempted day', function() M.open { 'next' } end },
  { 'examples.toml', function() M.examples() end },
  { 'refetch puzzle (part 2)', function() M.puzzle(true) end },
  { 'language: re-pick with JEV', function() M.lang { 'repick' } end },
  { 'language: choose…', function()
    vim.ui.input({ prompt = 'language id: ' }, function(id)
      if id and id ~= '' then M.lang { id } end
    end)
  end },
  { 'toggle test on save', function() M.watch() end },
  { 'stars', function() M.status() end },
  { 'verify all solved parts', function() M.verify() end },
  { 'gallery 🤖', function() M.gallery() end },
}

function M.menu()
  local i = state.info
  local prompt = i and ('aoc · %d day %d · part %d · %s'):format(i.year, i.day, i.part, i.lang) or 'aoc'
  vim.ui.select(M.actions, {
    prompt = prompt,
    format_item = function(a) return a[1] end,
  }, function(choice)
    if choice then choice[2]() end
  end)
end

-- ── statusline ─────────────────────────────────────────────────────────────

--- `2026·d03·rust ★☆` for the day of the current buffer. Empty outside solutions/.
function M.status_component()
  local i = state.info
  if not i or not vim.startswith(vim.fn.expand '%:p', ('%s/solutions/%d/day%02d'):format(M.config.root, i.year, i.day)) then
    return ''
  end
  local s = ({ [0] = '☆☆', [1] = '★☆', [2] = '★★' })[i.stars] or ''
  return ('%s%d·d%02d·%s %s'):format(state.running and '⏳ ' or '', i.year, i.day, i.lang, s)
end

-- ── setup ──────────────────────────────────────────────────────────────────

function M.setup(opts)
  M.config = vim.tbl_deep_extend('force', M.config, opts or {})
  -- `nvim solutions/2015/day01/python/part1.py` (or a session restoring one): build the layout.
  if M.config.auto_open ~= false then
    vim.schedule(function()
      local file = vim.api.nvim_buf_get_name(0)
      if file:match('^' .. vim.pesc(M.config.root) .. '/solutions/%d%d%d%d/day%d%d/') then
        M.open {}
      end
    end)
  end
  -- Local `dir` plugins get no helptags from lazy; build them so :help aoc works.
  local doc = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':h:h:h') .. '/doc'
  if vim.fn.filereadable(doc .. '/tags') == 0 or vim.fn.getftime(doc .. '/aoc.txt') > vim.fn.getftime(doc .. '/tags') then
    pcall(vim.cmd.helptags, doc)
  end
  state.watch = M.config.test_on_save

  local group = vim.api.nvim_create_augroup('aoc', { clear = true })
  vim.api.nvim_create_autocmd('BufWritePost', {
    group = group,
    pattern = M.config.root .. '/solutions/*',
    callback = function(ev)
      if not state.watch then return end
      if not vim.endswith(ev.file, 'examples.toml') then
        return M.inline_test(ev.buf)
      end
      -- edited the examples: retest the solution files you have open, where the results show
      for _, f in pairs(state.info and state.info.solution or {}) do
        local b = vim.fn.bufnr(f)
        if b ~= -1 and vim.api.nvim_buf_is_loaded(b) then M.inline_test(b) end
      end
    end,
  })
  -- Agent-written reference code: read-only, labelled, never mistaken for yours.
  vim.api.nvim_create_autocmd('TabEnter', {
    group = group,
    nested = true, -- M.code() may :edit here; without nesting the new buffer gets no FileType/LSP
    callback = function()
      local t, tabs = vim.api.nvim_get_current_tabpage(), state.tabs
      if t == tabs.read then
        state.mode = 'read'
        vim.cmd 'checktime'
      elseif t == tabs.code then
        M.code() -- switches to part 2's file once part 1 is solved
      elseif t == tabs.exec and tabs.exec_part ~= (state.info and state.info.part) then
        M.exec() -- restart the watcher for the new part
      elseif t == tabs.exec then
        state.mode = 'exec'
      end
    end,
  })
  vim.api.nvim_create_autocmd('BufReadPost', {
    group = group,
    pattern = M.config.root .. '/machine-gallery/*',
    callback = function(ev)
      vim.bo[ev.buf].readonly = true
      vim.bo[ev.buf].modifiable = false
      vim.api.nvim_create_autocmd('BufWinEnter', {
        buffer = ev.buf,
        callback = function()
          vim.wo.winbar = '%#DiagnosticWarn# 🤖 machine-gallery: agent-written reference, not yours %*'
        end,
      })
      vim.wo.winbar = '%#DiagnosticWarn# 🤖 machine-gallery: agent-written reference, not yours %*'
    end,
  })
  vim.api.nvim_create_autocmd('BufEnter', {
    group = group,
    pattern = M.config.root .. '/solutions/*/day*/*',
    callback = function()
      local i = state.info
      local here = vim.fn.expand '%:p'
      local elsewhere = not i or not vim.startswith(here, ('%s/solutions/%d/day%02d'):format(M.config.root, i.year, i.day))
      if elsewhere or day_json_mtime(i) ~= state.info_mtime then
        M.refresh()
      end
    end,
  })

  if M.config.keys then
    vim.keymap.set('n', '<leader>a', M.menu, { desc = 'Advent of Code' })
    local ok, wk = pcall(require, 'which-key')
    if ok then
      wk.add { { '<leader>a', desc = 'Advent of Code' } }
    end
  end
end

return M
