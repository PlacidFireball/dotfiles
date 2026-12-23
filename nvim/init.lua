local util = require('modules.utils')

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.have_nerd_font = true
vim.g.autosave_delay_ms = 250
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.breakindent = true
vim.opt.clipboard = 'unnamedplus'
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.bo.softtabstop = 2
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.scrolloff = 5
vim.opt.foldenable = true
vim.opt.foldlevelstart = 99
vim.opt.hlsearch = true
vim.opt.termguicolors = true
vim.opt.laststatus = 3
vim.opt.winborder = 'rounded'

vim.diagnostic.config {
  virtual_text = true,
}

vim.lsp.log.set_level('debug')

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

local function map(mode, keybind, action, desc)
  vim.keymap.set(mode, keybind, action, { desc = desc })
end

map('n', '<M-n>', '<CMD>cnext<CR>', 'Quickfix Next')
map('n', '<M-p>', '<CMD>cprev<CR>', 'Quickfix Previous')

map('n', '<Esc>', '<CMD>nohlsearch<CR>', '')

vim.keymap.set('n', '<leader>x', ':.lua<CR>')
vim.keymap.set('v', '<leader>x', ':.lua<CR>')
vim.keymap.set('n', '<leader>X', ':source %<CR>', { noremap = true, silent = true })

vim.keymap.set('n', '<M-v>', '<CMD>:vsplit<CR>')
vim.keymap.set('n', '<M-o>', '<CMD>:split<CR>')
vim.keymap.set('n', '√', '<CMD>:split<CR>') -- alt+v but macos is retarded
vim.keymap.set('n', 'ø', '<CMD>:split<CR>') -- alt+v but macos is retarded

-- Diagnostic keymaps
map('n', '[d', function() vim.diagnostic.jump { diagnostic = vim.diagnostic.get_next() } end, 'Go to previous [D]iagnostic message')
map('n', ']d', function() vim.diagnostic.jump { diagnostic = vim.diagnostic.get_prev() } end, 'Go to next [D]iagnostic message')
map('n', '<leader>e', vim.diagnostic.open_float, 'Show diagnostic [E]rror messages')
map('n', '<leader>q', vim.diagnostic.setloclist, 'Open diagnostic [Q]uickfix list')

-- Esc Esc to escape terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '=', [[<cmd>vertical resize +5<cr>]])   -- make the window biger vertically
vim.keymap.set('n', '-', [[<cmd>vertical resize -5<cr>]])   -- make the window smaller vertically
vim.keymap.set('n', '+', [[<cmd>horizontal resize +5<cr>]]) -- make the window bigger horizontally by pressing shift and =
vim.keymap.set('n', '_', [[<cmd>horizontal resize -5<cr>]]) -- make the window smaller horizontally by pressing shift and -

vim.keymap.set('i', '<C-p>', '<Esc>pa')

vim.keymap.set('n', '<leader>ob', function()
  local quiq_directory = require('modules.utils').get_quiq_directory()
  vim.cmd('e ' .. quiq_directory .. 'build.gradle')
end, { desc = '[o]pen [b]uild.gradle' })
vim.keymap.set('n', '<leader>ot', function() vim.cmd('e /Users/jared.weiss/src/todo.md') end, { desc = '[o]pen [t]odo.md' })
vim.keymap.set('n', '<leader>og', function() vim.cmd'e ~/.config/ghostty/config' end, { desc = '[O]pen [g]hostty config'})
vim.keymap.set('n', '<leader>oc', function() vim.cmd "e ~/.config/opencode/opencode.json" end, { desc = 'Open [o]pen[c]ode.json'})
vim.keymap.set('n', '<leader>O', ':Oil<CR>')

vim.keymap.set('n', '<leader>tc', function()
  local filepath = vim.fn.expand('~/.centricient/config-override.json')
  local f = io.open(filepath, 'r')
  if not f then
    vim.notify('Could not open ' .. filepath, vim.log.levels.ERROR)
    return
  end
  local content = f:read('*all')
  f:close()

  local turned_on = nil
  if content:find('"#cluster/ring%-socket%-server"') then
    content = content:gsub('"#cluster/ring%-socket%-server"', '"cluster/ring-socket-server"')
    turned_on = true
  elseif content:find('"cluster/ring%-socket%-server"') then
    content = content:gsub('"cluster/ring%-socket%-server"', '"#cluster/ring-socket-server"')
    turned_on = false
  end

  if content:find('"#cluster/ring%-http%-server"') then
    content = content:gsub('"#cluster/ring%-http%-server"', '"cluster/ring-http-server"')
    turned_on = true
  elseif content:find('"cluster/ring%-http%-server"') then
    content = content:gsub('"cluster/ring%-http%-server"', '"#cluster/ring-http-server"')
    turned_on = false
  end

  if turned_on ~= nil then
    local fw = io.open(filepath, 'w')
    if fw then
      fw:write(content)
      fw:close()
      local state_str = turned_on and "ON" or "OFF"
      vim.notify('Canary config overrides turned ' .. state_str, vim.log.levels.INFO)
      vim.cmd('checktime') -- Refresh buffer if it's already open in nvim
    else
      vim.notify('Could not write to ' .. filepath, vim.log.levels.ERROR)
    end
  else
    vim.notify('Keys not found in config-override.json', vim.log.levels.WARN)
  end
end, { desc = '[T]oggle [c]anary config overrides' })

vim.keymap.set('n', '<C-f>', 'za', {desc='Toggle the fold under the cursor'})

vim.keymap.set('n', '<M-m>', ':m .+1<CR>==', { desc = 'Move line down' })
vim.keymap.set('n', '<M-M>', ':m .-2<CR>==', { desc = 'Move line up' })
vim.keymap.set('v', '<M-m>', ":m '>+1<CR>gv=gv", { desc = 'Move selection down' })
vim.keymap.set('v', '<M-M>', ":m '<-2<CR>gv=gv", { desc = 'Move selection up' })

vim.keymap.set({ "n", "t" }, "<leader>tt", function ()
  Snacks.terminal.toggle(nil, {
    auto_close = false,
    auto_insert = true,
    start_insert = true,
  })
end, { desc = "[T]oggle floating [T]erminal" })

if vim.env.HERDR_ENV == '1' then
  vim.keymap.set({'n', 't'}, '<C-h>', '<cmd>wincmd h<CR>', { desc = 'Go to pane left'})
  vim.keymap.set({'n', 't'}, '<C-l>', '<cmd>wincmd l<CR>', { desc = 'Go to pane right'})
  vim.keymap.set({'n', 't'}, '<C-j>', '<cmd>wincmd j<CR>', { desc = 'Go to pane down'})
  vim.keymap.set({'n', 't'}, '<C-k>', '<cmd>wincmd k<CR>', { desc = 'Go to pane up'})
end

if vim.env.REX_BLOCK then
  -- Move between nvim windows; at the edge, hand focus to the Rex pane beyond it.
  local function rex_nav(wincmd, direction)
    return function()
      local win = vim.api.nvim_get_current_win()
      vim.cmd('wincmd ' .. wincmd)
      if vim.api.nvim_get_current_win() == win then
        vim.fn.jobstart({ 'rex', 'api', 'call', '-s', vim.env.REX_BLOCK,
          'session.focus_direction', '{"direction":"' .. direction .. '"}' })
      end
    end
  end
  vim.keymap.set({'n', 't'}, '<C-h>', rex_nav('h', 'left'),  { desc = 'Go to pane left'})
  vim.keymap.set({'n', 't'}, '<C-j>', rex_nav('j', 'down'),  { desc = 'Go to pane down'})
  vim.keymap.set({'n', 't'}, '<C-k>', rex_nav('k', 'up'),    { desc = 'Go to pane up'})
  vim.keymap.set({'n', 't'}, '<C-l>', rex_nav('l', 'right'), { desc = 'Go to pane right'})
end

-- Sessions: a bare `nvim` loads ./Session.vim (what plain `:mksession` writes),
-- and once a session exists it's kept current. Rex resumes a pane by rerunning
-- `nvim` in its cwd, so this is what restores the layout after a restart.
local session_group = vim.api.nvim_create_augroup('session-autosave', { clear = true })
vim.api.nvim_create_autocmd('VimEnter', {
  group = session_group,
  nested = true,
  callback = function()
    if vim.fn.argc() == 0 and vim.v.this_session == '' and vim.fn.filereadable('Session.vim') == 1 then
      vim.cmd.source('Session.vim')
    end
  end,
})
-- ponytail: rewrites on every BufEnter since a killed nvim may skip VimLeavePre; cheap, move to a timer if it ever lags
vim.api.nvim_create_autocmd({ 'BufEnter', 'VimLeavePre' }, {
  group = session_group,
  callback = function()
    if vim.v.this_session ~= '' and not vim.g.SessionLoad then
      vim.cmd.mksession({ args = { vim.v.this_session }, bang = true })
    end
  end,
})

local auto_save_timer = nil
vim.api.nvim_create_autocmd({ 'TextChanged', 'InsertLeave' }, {
  desc = 'Auto save on buffer changes',
  group = vim.api.nvim_create_augroup('auto-save', { clear = true }),
  callback = function()
    if auto_save_timer then
      auto_save_timer:stop()
      auto_save_timer:close()
    end
    auto_save_timer = (vim.uv or vim.loop).new_timer()
    if not auto_save_timer then return end
    auto_save_timer:start(vim.g.autosave_delay_ms, 0, vim.schedule_wrap(function()
      auto_save_timer:stop()
      auto_save_timer:close()
      auto_save_timer = nil
      local filepath = vim.fn.expand('%:p')
      local config_dir = vim.fn.stdpath('config')
      if vim.api.nvim_get_mode().mode ~= 'i' and vim.bo.modified and vim.bo.modifiable and vim.bo.buftype == "" and filepath ~= ""
        and filepath:sub(1, #config_dir) ~= config_dir then
        vim.cmd('silent! write')
      end
    end))
  end,
})

vim.api.nvim_create_autocmd({ 'BufWinEnter', 'LspAttach', 'LspDetach' }, {
  group = vim.api.nvim_create_augroup('prefer-lsp-folds', { clear = true }),
  callback = function (ev)
    vim.schedule(function ()
      if not vim.api.nvim_buf_is_valid(ev.buf) then
        return
      end

      local clients = vim.lsp.get_clients({
        bufnr = ev.buf,
        method = 'textDocument/foldingRange',
      })

      local expr = (#clients > 0 and 'v:lua.vim.lsp.foldexpr()') or 'v:lua.vim.treesitter.foldexpr()'

      for _, win in ipairs(vim.fn.win_findbuf(ev.buf)) do
        vim.wo[win].foldmethod = 'expr'
        vim.wo[win].foldexpr = expr
      end
    end)
  end
})

require('config.lazy')
