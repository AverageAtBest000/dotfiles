-- Android / FTC support for jdtls, without writing anything into the project.
--
-- jdtls's Gradle importer can't handle Android Gradle projects. Instead,
-- scripts/jdtls-android.gradle resolves the classpath (FTC SDK jars + source jars,
-- android.jar, generated R/BuildConfig) and writes an Eclipse project to
-- ~/.cache/nvim/jdtls-android/<project>/eclipse whose source folders are links to the
-- repo's own; all Gradle output is redirected there too. jdtls gets that folder as a
-- second workspace folder, next to the repo itself (so file watching still works).
-- It is regenerated automatically when a *.gradle file changes, or with <leader>jr.
-- Keymaps under <leader>j build, deploy and read logs from the robot.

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

local function cache_dir(root)
  return ("%s/jdtls-android/%s-%s"):format(
    vim.fn.stdpath("cache"),
    vim.fs.basename(root),
    vim.fn.sha256(root):sub(1, 8)
  )
end

local function eclipse_dir(root)
  return cache_dir(root) .. "/eclipse"
end

-- True if a Gradle build file is newer than the generated classpath.
local function is_stale(root)
  local cp = vim.uv.fs_stat(eclipse_dir(root) .. "/.classpath")
  if not cp then
    return true
  end
  local files = vim.fn.glob(root .. "/*.gradle*", false, true)
  vim.list_extend(files, vim.fn.glob(root .. "/*/build.gradle*", false, true))
  vim.list_extend(files, vim.fn.glob(root .. "/gradle/*.toml", false, true))
  for _, f in ipairs(files) do
    local st = vim.uv.fs_stat(f)
    if st and st.mtime.sec > cp.mtime.sec then
      return true
    end
  end
  return false
end

-- Stop jdtls, then re-attach it to every open Java buffer with fresh settings.
local function restart_jdtls()
  local clients = vim.lsp.get_clients({ name = "jdtls" })
  for _, client in ipairs(clients) do
    client:stop()
  end
  local function all_stopped()
    for _, client in ipairs(clients) do
      if not client:is_stopped() then
        return false
      end
    end
    return true
  end
  -- A client that is still shutting down would be reused by start_or_attach.
  if not vim.wait(10000, all_stopped, 100) then
    for _, client in ipairs(clients) do
      client:stop(true)
    end
    vim.wait(3000, all_stopped, 100)
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == "java" then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd("doautocmd <nomodeline> FileType java")
      end)
    end
  end
end

local generating = {}

local function generate_classpath(root)
  root = root or android_root()
  if not root then
    vim.notify("Not inside an Android Gradle project", vim.log.levels.WARN)
    return
  end
  if generating[root] then
    return
  end
  generating[root] = true
  local cache = cache_dir(root)
  vim.fn.mkdir(cache, "p")
  vim.notify("Resolving Android classpath for jdtls…")
  vim.system({
    "./gradlew",
    "--no-configuration-cache",
    "--project-cache-dir",
    cache .. "/gradle",
    "-q",
    "-I",
    init_script,
    "-PjdtlsCache=" .. cache,
    "jdtlsClasspath",
  }, { cwd = root, text = true }, vim.schedule_wrap(function(res)
    generating[root] = nil
    if res.code ~= 0 then
      vim.notify("jdtlsClasspath failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      return
    end
    vim.notify(vim.trim(res.stdout or "") .. "\nRestarting jdtls…")
    restart_jdtls()
  end))
end

local function run(cmd, title)
  local root = android_root()
  if not root then
    vim.notify("Not inside an Android Gradle project", vim.log.levels.WARN)
    return
  end
  Snacks.terminal(cmd, { cwd = root, auto_close = false, win = { title = title } })
end

return {
  {
    "mfussenegger/nvim-jdtls",
    opts = {
      -- Android Studio-like extras, for every Java project.
      settings = {
        java = {
          signatureHelp = { enabled = true },
          -- Show decompiled code for libraries without a source jar.
          contentProvider = { preferred = "fernflower" },
        },
      },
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
        if not root then
          return config
        end

        local java = {
          -- Never let jdtls import the project itself, or write metadata into it.
          import = {
            gradle = { enabled = false },
            maven = { enabled = false },
            generatesMetadataFilesAtProjectRoot = false,
          },
          errors = { incompleteClasspath = { severity = "warning" } },
          configuration = { updateBuildConfiguration = "disabled" },
        }
        config.workspace_folders = {
          { name = vim.fs.basename(root), uri = vim.uri_from_fname(root) },
          { name = vim.fs.basename(root) .. " (classpath)", uri = vim.uri_from_fname(eclipse_dir(root)) },
        }
        config.settings = vim.tbl_deep_extend("force", config.settings or {}, { java = java })
        -- jdtls reads its importers' settings and its workspace folders at startup from
        -- initializationOptions, ignoring settings and the LSP workspaceFolders.
        config.init_options = vim.tbl_extend("force", config.init_options or {}, {
          settings = config.settings,
          workspaceFolders = vim.tbl_map(function(f)
            return f.uri
          end, config.workspace_folders),
        })

        if is_stale(root) then
          vim.schedule(function()
            generate_classpath(root)
          end)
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
      { "<leader>jr", function() generate_classpath() end, desc = "Refresh classpath (jdtls)" },
      { "<leader>jb", function() run("./gradlew :TeamCode:assembleDebug", " Build ") end, desc = "Build TeamCode" },
      { "<leader>jd", function() run("./gradlew :TeamCode:installDebug", " Deploy ") end, desc = "Deploy to robot" },
      { "<leader>jc", function() run("adb connect 192.168.43.1:5555", " adb ") end, desc = "Connect Control Hub (Wi-Fi)" },
      { "<leader>jl", function() run("adb logcat -v color", " logcat ") end, desc = "Robot logcat" },
      { "<leader>jL", function() run("./gradlew :TeamCode:lint", " Lint ") end, desc = "Android Lint" },
    },
  },
}
