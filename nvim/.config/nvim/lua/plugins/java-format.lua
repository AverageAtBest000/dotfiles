-- Format Java on save with google-java-format (via conform.nvim, bundled with LazyVim).
-- Requires a JDK on PATH (google-java-format and jdtls both run on the JVM).
return {
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "google-java-format" } },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        java = { "google-java-format" },
      },
      formatters = {
        -- AOSP style: 4-space indentation instead of Google's default 2.
        ["google-java-format"] = { prepend_args = { "--aosp" } },
      },
    },
  },
}
