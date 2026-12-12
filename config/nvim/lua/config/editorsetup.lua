local opt = vim.opt

opt.number = true
opt.relativenumber = true -- with number: the current line shows its own number
opt.tabstop = 4
opt.shiftwidth = 4
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true -- case matters once the search has a capital
opt.undofile = true
opt.scrolloff = 8
opt.signcolumn = "yes" -- no text jump when a diagnostic sign appears
opt.splitright = true
opt.splitbelow = true
opt.updatetime = 250
opt.clipboard = "unnamedplus" -- through wl-copy / wl-paste

-- the colorscheme is set by plugins/tokyonight.lua
