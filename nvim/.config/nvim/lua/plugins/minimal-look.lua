-- Strip LazyVim's UI extras to match vanderoost/dotfiles' bare look.
-- Delete this file (and the block at the end of config/options.lua) to undo.
return {
  -- Upright keywords; he gets them via Vim's regex C syntax, which tokyonight doesn't italicize
  {
    "folke/tokyonight.nvim",
    opts = {
      styles = { keywords = { italic = false } },
      on_highlights = function(hl, c)
        -- Plain transparent statusline
        hl.StatusLine = { fg = c.fg, bg = "NONE" }
        hl.StatusLineNC = { link = "Comment" }
      end,
    },
  },
  -- Default statusline and no buffer tabs instead of lualine/bufferline
  { "nvim-lualine/lualine.nvim", enabled = false },
  { "akinsho/bufferline.nvim", enabled = false },
  -- No indent guides or scope lines
  { "folke/snacks.nvim", opts = { indent = { enabled = false }, scope = { enabled = false } } },
  -- No inline hints like [0]= or diagnostic text at line ends; diagnostics show as dots
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false },
      diagnostics = {
        virtual_text = false,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "●",
            [vim.diagnostic.severity.WARN] = "●",
            [vim.diagnostic.severity.HINT] = "●",
            [vim.diagnostic.severity.INFO] = "",
          },
        },
      },
    },
  },
}
