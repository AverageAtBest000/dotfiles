-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- j moves up and k moves down.
local map = vim.keymap.set

map({ "n", "v", "o" }, "j", "k", { desc = "Move cursor up" })
map({ "n", "v", "o" }, "k", "j", { desc = "Move cursor down" })

map({ "n", "v", "o" }, "gj", "gk", { desc = "Move up display line" })
map({ "n", "v", "o" }, "gk", "gj", { desc = "Move down display line" })

-- Mouse hover: rest the mouse on an error to see it in a float.
-- Over text it shows the diagnostic under the mouse; over the sign column
-- (the ● dots) it shows every diagnostic on that line. Needs 'mousemoveevent'.
do
  local hover = { win = nil, key = nil }
  local timer = assert(vim.uv.new_timer())

  local function close()
    if hover.win and vim.api.nvim_win_is_valid(hover.win) then
      vim.api.nvim_win_close(hover.win, true)
    end
    hover.win, hover.key = nil, nil
  end

  local function update()
    local m = vim.fn.getmousepos()
    if m.winid == 0 or m.line == 0 then
      return close()
    end
    -- Mouse is over a float (including ours): leave it be so it can be read
    if m.winid == hover.win or vim.api.nvim_win_get_config(m.winid).relative ~= "" then
      return
    end

    local buf = vim.api.nvim_win_get_buf(m.winid)
    local lnum = m.line - 1
    local in_gutter = m.wincol <= vim.fn.getwininfo(m.winid)[1].textoff
    local col = m.column - 1

    -- Which diagnostics are under the mouse (used to avoid reopening the same float)
    local ids = {}
    for i, d in ipairs(vim.diagnostic.get(buf, { lnum = lnum })) do
      local end_col = (d.end_lnum or d.lnum) == lnum and (d.end_col or d.col) or math.huge
      if in_gutter or (col >= d.col and (col < end_col or d.col == end_col)) then
        ids[#ids + 1] = i
      end
    end
    if #ids == 0 then
      return close()
    end

    local key = table.concat({ buf, lnum, in_gutter and "g" or "t", table.concat(ids, ",") }, ":")
    if key == hover.key and hover.win and vim.api.nvim_win_is_valid(hover.win) then
      return
    end
    close()

    local _, win = vim.diagnostic.open_float(buf, {
      scope = in_gutter and "line" or "cursor",
      pos = { lnum, math.max(col, 0) },
      relative = "mouse",
      focus = false,
      border = "rounded",
      source = "if_many",
      close_events = { "CursorMoved", "InsertEnter", "BufLeave", "FocusLost" },
    })
    if win then
      hover.win, hover.key = win, key
    end
  end

  map("n", "<MouseMove>", function()
    timer:stop()
    timer:start(250, 0, vim.schedule_wrap(update))
  end, { desc = "Show diagnostics under the mouse" })
end
