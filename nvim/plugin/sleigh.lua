-- Sleigh (langs/sleigh): filetype for *.slg. Highlighting is syntax/sleigh.vim, options and
-- run/test keymaps ftplugin/sleigh.lua.
vim.filetype.add { extension = { slg = 'sleigh' } }

-- The language server is the sleigh binary itself (`sleigh lsp`): syntax errors as you type,
-- failing tests on save, hover, go to definition, completion, signature help, symbols, references.
if vim.fn.executable 'sleigh' == 1 then
  vim.lsp.config('sleigh', {
    cmd = { 'sleigh', 'lsp' },
    filetypes = { 'sleigh' },
    root_markers = { '.git' },
  })
  vim.lsp.enable 'sleigh'
end
