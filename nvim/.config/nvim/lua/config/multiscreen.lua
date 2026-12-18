-- Keep separate Nvim instances (e.g. one per monitor) in sync: when one saves
-- a file, the others reload it on their own, without prompts.
-- Loaded from init.lua (not autocmds.lua) so it is in place before files
-- given on the command line are opened.

local group = vim.api.nvim_create_augroup("multiscreen_sync", { clear = true })

-- Reload silently when this copy has no unsaved edits. If it does have unsaved
-- edits ("conflict"), keep Nvim's normal prompt so neither screen's work is
-- silently thrown away.
vim.api.nvim_create_autocmd("FileChangedShell", {
  group = group,
  callback = function()
    local reason = vim.v.fcs_reason
    if reason == "deleted" then
      vim.v.fcs_choice = "" -- keep the buffer as is, say nothing
    elseif reason == "conflict" then
      vim.v.fcs_choice = "ask"
    else
      vim.v.fcs_choice = "reload"
    end
  end,
})

-- Nvim only looks for changes on disk on focus and a few other events, and the
-- other monitor's window isn't focused, so check twice a second. Only in Normal
-- mode, so it never interrupts typing.
if not _G.multiscreen_sync_timer then
  _G.multiscreen_sync_timer = vim.uv.new_timer()
  _G.multiscreen_sync_timer:start(
    500,
    500,
    vim.schedule_wrap(function()
      if vim.api.nvim_get_mode().mode == "n" and vim.fn.getcmdwintype() == "" then
        pcall(vim.cmd.checktime)
      end
    end)
  )
end

-- Opening a file that's already open on the other screen: skip the swapfile
-- notice when a running Nvim of yours owns it. This replaces Nvim's built-in
-- handler, which does the same but prints "W325: Ignoring swapfile...".
-- A leftover swapfile from a crash still prompts, so you can recover it.
vim.api.nvim_create_autocmd("SwapExists", {
  group = vim.api.nvim_create_augroup("nvim.swapfile", { clear = true }),
  callback = function()
    local info = vim.fn.swapinfo(vim.v.swapname)
    if not info.error and info.pid > 0 and info.user == vim.uv.os_get_passwd().username then
      vim.v.swapchoice = "e"
    end
  end,
})
