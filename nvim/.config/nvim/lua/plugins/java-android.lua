-- Android / FTC support for jdtls.
--
-- jdtls's Gradle importer can't handle Android Gradle projects, so for those we
-- generate Eclipse .project/.classpath files with scripts/jdtls-android.gradle and
-- tell jdtls to skip its Gradle import. Keymaps under <leader>j build, deploy and
-- read logs from the robot.

local init_script = vim.fn.stdpath("config") .. "/scripts/jdtls-android.gradle"

-- Root of an Android Gradle project containing the current buffer (or cwd).
local function android_root(path)
  local root = vim.fs.root(path or 0, { "gradlew" }) or vim.fs.root(vim.fn.getcwd(), { "gradlew" })
  if not root then
    return nil
  end
  for _, f in ipairs({ "build.gradle", "build.gradle.kts" }) do
    local fh = io.open(root .. "/" .. f)
    if fh then
      local text = fh:read("*a")
      fh:close()
      if text:find("com%.android%.") then
        return root
      end
    end
  end
  return nil
end

-- Run a shell command in a terminal split at the project root.
local function run(cmd, title)
  local root = android_root()
  if not root then
    vim.notify("Not inside an Android Gradle project", vim.log.levels.WARN)
    return
  end
  Snacks.terminal(cmd, { cwd = root, auto_close = false, win = { title = title } })
end

local function generate_classpath()
  local root = android_root()
  if not root then
    vim.notify("Not inside an Android Gradle project", vim.log.levels.WARN)
    return
  end
  vim.notify("Generating jdtls classpath…")
  vim.system(
    { "./gradlew", "--no-configuration-cache", "-q", "-I", init_script, "jdtlsClasspath" },
    { cwd = root, text = true },
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        vim.notify("jdtlsClasspath failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
        return
      end
      vim.notify(vim.trim(res.stdout or "") .. "\nRestarting jdtls…")
      for _, client in ipairs(vim.lsp.get_clients({ name = "jdtls" })) do
        client:stop()
      end
      vim.defer_fn(function()
        vim.cmd("edit") -- reattach jdtls to the current buffer
      end, 1000)
    end)
  )
end

return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      jdtls = function(config)
        -- jdtls itself needs a newer JVM (25+) than the projects build with (Gradle
        -- uses the system default, 21). Run jdtls on the newest JDK installed.
        local newest, newest_ver = nil, 0
        for name in vim.fs.dir("/usr/lib/jvm") do
          local ver = tonumber(name:match("^java%-(%d+)%-"))
          if ver and ver > newest_ver then
            newest, newest_ver = "/usr/lib/jvm/" .. name, ver
          end
        end
        if newest and newest_ver >= 25 then
          config.cmd_env = vim.tbl_extend("force", config.cmd_env or {}, { JAVA_HOME = newest })
        end

        local root = config.root_dir and android_root(config.root_dir .. "/x")
        if root then
          config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
            java = {
              import = { gradle = { enabled = false }, maven = { enabled = false } },
              errors = { incompleteClasspath = { severity = "warning" } },
              configuration = { updateBuildConfiguration = "disabled" },
            },
          })
          -- jdtls picks importers at startup from initializationOptions, not settings.
          config.init_options = vim.tbl_extend("force", config.init_options or {}, { settings = config.settings })
          if not vim.uv.fs_stat(root .. "/.classpath") then
            vim.schedule(function()
              vim.notify(
                "Android project without .classpath — run <leader>jr to generate it",
                vim.log.levels.WARN
              )
            end)
          end
        end
        return config
      end,
    },
  },
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>j", group = "android/ftc", icon = "" } } },
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>jr", generate_classpath, desc = "Regenerate jdtls classpath" },
      { "<leader>jb", function() run("./gradlew :TeamCode:assembleDebug", " Build ") end, desc = "Build TeamCode" },
      { "<leader>jd", function() run("./gradlew :TeamCode:installDebug", " Deploy ") end, desc = "Deploy to robot" },
      { "<leader>jc", function() run("adb connect 192.168.43.1:5555", " adb ") end, desc = "Connect Control Hub (Wi-Fi)" },
      { "<leader>jl", function() run("adb logcat -v color", " logcat ") end, desc = "Robot logcat" },
      { "<leader>jL", function() run("./gradlew :TeamCode:lint", " Lint ") end, desc = "Android Lint" },
    },
  },
}
