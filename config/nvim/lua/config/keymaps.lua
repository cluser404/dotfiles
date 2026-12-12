-- General keys. Keys that belong to one plugin live in that plugin's spec
-- (plugins/telescope.lua, plugins/conform.lua, plugins/neo-tree.lua).

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = "Show line diagnostics" })

vim.keymap.set('n', '<Tab>', '<cmd>bnext<CR>', { desc = 'Goto next buffer' })
vim.keymap.set('n', '<S-Tab>', '<cmd>bprevious<CR>', { desc = 'Goto previous buffer' })
