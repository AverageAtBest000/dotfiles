-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Minimal look, modeled on vanderoost/dotfiles (see lua/plugins/minimal-look.lua)
vim.opt.number = false
vim.opt.relativenumber = false
vim.opt.cursorline = false
vim.opt.signcolumn = "yes"
vim.opt.cmdheight = 0
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
vim.opt.scrolloff = 8

-- Report mouse movement so <MouseMove> can show diagnostics on hover (see keymaps.lua)
vim.opt.mousemoveevent = true
