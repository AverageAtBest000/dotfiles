-- TokyoNight, matching vanderoost/dotfiles. `tokyonight` follows 'background':
-- night when dark, day when light (Ghostty's theme switches with the system).
return {
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = { floats = "transparent", sidebars = "transparent" },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight",
    },
  },
}
