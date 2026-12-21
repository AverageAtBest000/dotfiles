-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Matugen sends SIGUSR1 after regenerating its palette. Schedule the reload so
-- it happens outside the signal handler and only touches the active theme.
local matugen_group = vim.api.nvim_create_augroup("matugen_reload", { clear = true })

vim.api.nvim_create_autocmd("Signal", {
  group = matugen_group,
  pattern = "SIGUSR1",
  callback = function()
    if vim.g.colors_name == "matugen" then
      vim.schedule(function()
        vim.cmd.colorscheme("matugen")
      end)
    end
  end,
})

-- Show raw markdown: LazyVim sets conceallevel=2 globally, which hides
-- code fences (```), link URLs, emphasis markers, etc. Disable it for markdown.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("markdown_no_conceal", { clear = true }),
  pattern = { "markdown", "markdown.mdx" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Show the diagnostic under the cursor in a float when the cursor rests on it
-- (virtual_text is off in plugins/minimal-look.lua, so this is how to read errors).
-- Delay is controlled by 'updatetime' (LazyVim default: 200ms).
vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("diagnostic_hover", { clear = true }),
  callback = function()
    -- Don't clobber an already-open float (e.g. LSP hover from `K`)
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(win).relative ~= "" then
        return
      end
    end
    vim.diagnostic.open_float(nil, {
      scope = "cursor",
      focus = false,
      border = "rounded",
      source = "if_many",
      close_events = { "CursorMoved", "CursorMovedI", "InsertEnter", "BufLeave", "FocusLost" },
    })
  end,
})
