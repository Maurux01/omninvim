return {
  -- Java: jdtls via nvim-jdtls (launch/debug/tests) usando paquetes Mason.
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      local function setup()
        local jdtls = require("jdtls")
        local mason = vim.fn.stdpath("data") .. "/mason/packages"
        local jdtls_bin = vim.fn.exepath("jdtls")
        if jdtls_bin == "" then
          jdtls_bin = mason .. "/jdtls/bin/jdtls"
        end
        if vim.fn.executable(jdtls_bin) == 0 then return end

        local bundles = {}
        local debug_jar = vim.fn.glob(mason .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true)
        if debug_jar ~= "" then bundles[#bundles + 1] = debug_jar end
        local test_jars = vim.fn.glob(mason .. "/java-test/extension/server/*.jar", true, true)
        vim.list_extend(bundles, test_jars)

        local root = jdtls.setup.find_root({ "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts", ".git" })
        local project = root and vim.fn.fnamemodify(root, ":p:h:t") or vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
        local workspace = vim.fn.stdpath("data") .. "/jdtls-workspace/" .. project

        local config = {
          cmd = { jdtls_bin, "-data", workspace },
          root_dir = root or vim.fn.getcwd(),
          capabilities = require("blink.cmp").get_lsp_capabilities(),
          init_options = { bundles = bundles },
          settings = { java = { signatureHelp = { enabled = true }, contentProvider = { preferred = "fernflower" } } },
        }

        jdtls.start_or_attach(config)

        -- DAP Java (launch/attach) una vez que jdtls está listo
        pcall(jdtls.setup_dap, { hotcodereplace = "auto" })

        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = true, desc = desc })
        end
        map("n", "<leader>cjt", function() jdtls.test_class() end, "Java: test class")
        map("n", "<leader>cjn", function() jdtls.test_nearest_method() end, "Java: test method")
        map("n", "<leader>cjc", function() jdtls.compile("full") end, "Java: compile full")
        map("n", "<leader>cjo", function() jdtls.organize_imports() end, "Java: organize imports")
      end

      vim.api.nvim_create_autocmd("FileType", { pattern = "java", callback = setup })
      -- por si el plugin cargó después de abrir el buffer
      if vim.bo.filetype == "java" then setup() end
    end,
  },
  {
    "mfussenegger/nvim-dap",
    keys = {
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Debug: breakpoint" },
      { "<leader>dc", function() require("dap").continue() end, desc = "Debug: continue" },
      { "<leader>do", function() require("dap").step_over() end, desc = "Debug: step over" },
      { "<leader>di", function() require("dap").step_into() end, desc = "Debug: step into" },
      { "<leader>dO", function() require("dap").step_out() end, desc = "Debug: step out" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Debug: repl" },
      { "<leader>dt", function() require("dap").terminate() end, desc = "Debug: terminate" },
    },
    config = function()
      local dap = require("dap")
      local mason = vim.fn.stdpath("data") .. "/mason/packages"

      -- Java: attach a un proceso con debug port (ej: mvnDebug, gradle --debug-jvm)
      dap.configurations.java = dap.configurations.java or {
        {
          type = "java",
          request = "attach",
          name = "Attach JVM (localhost:5005)",
          hostName = "127.0.0.1",
          port = 5005,
        },
      }

      -- Python (debugpy, instalado por Mason)
      local debugpy = mason .. "/debugpy/venv/bin/python"
      if vim.fn.executable(debugpy) == 0 then debugpy = "python3" end
      dap.adapters.python = dap.adapters.python or {
        type = "executable",
        command = debugpy,
        args = { "-m", "debugpy.adapter" },
      }
      dap.configurations.python = dap.configurations.python or {
        {
          type = "python",
          request = "launch",
          name = "Launch file",
          program = "${file}",
          pythonPath = function()
            local venv = os.getenv("VIRTUAL_ENV")
            if venv and venv ~= "" then return venv .. "/bin/python" end
            return "python3"
          end,
        },
      }

      -- JavaScript / TypeScript (js-debug-adapter, pwa-node)
      local js_debug = mason .. "/js-debug-adapter/js-debug/src/dapDebugServer.js"
      if vim.fn.filereadable(js_debug) == 1 then
        dap.adapters["pwa-node"] = dap.adapters["pwa-node"] or {
          type = "server",
          host = "localhost",
          port = "${port}",
          executable = { command = "node", args = { js_debug, "${port}" } },
        }
        local js_config = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file (Node)",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
          {
            type = "pwa-node",
            request = "attach",
            name = "Attach Node (port 9229)",
            processId = require("dap.utils").pick_process,
            cwd = "${workspaceFolder}",
          },
        }
        for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact" }) do
          dap.configurations[ft] = dap.configurations[ft] or js_config
        end
      end
    end,
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    keys = { { "<leader>du", function() require("dapui").toggle() end, desc = "Debug: UI" } },
    config = function()
      local dapui = require("dapui")
      dapui.setup()
      local dap = require("dap")
      dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
      dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
      dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
    end,
  },
  -- Tests (neotest) - ligero, bajo demanda
  {
    "nvim-neotest/neotest",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter", "nvim-neotest/neotest-python" },
    keys = {
      { "<leader>tn", function() require("neotest").run.run() end, desc = "Test: nearest" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Test: file" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test: summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Test: output" },
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-python")({
            runner = "pytest",
            python = function()
              local venv = os.getenv("VIRTUAL_ENV")
              if venv and venv ~= "" then return venv .. "/bin/python" end
              return "python3"
            end,
          }),
        },
      })
    end,
  },
  -- Formato multi-lenguaje (conform.nvim, format on save).
  -- prettierd/stylua/ruff/sql-formatter los instala Mason/script.sh; si un
  -- binario falta, se usa el LSP como fallback (lsp_format).
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    opts = {
      formatters_by_ft = {
        java = { "google-java-format", lsp_format = "fallback" },
        javascript = { "prettierd", lsp_format = "fallback" },
        javascriptreact = { "prettierd", lsp_format = "fallback" },
        typescript = { "prettierd", lsp_format = "fallback" },
        typescriptreact = { "prettierd", lsp_format = "fallback" },
        json = { "prettierd", lsp_format = "fallback" },
        jsonc = { "prettierd", lsp_format = "fallback" },
        css = { "prettierd", lsp_format = "fallback" },
        scss = { "prettierd", lsp_format = "fallback" },
        html = { "prettierd", lsp_format = "fallback" },
        markdown = { "prettierd", lsp_format = "fallback" },
        yaml = { "prettierd", lsp_format = "fallback" },
        graphql = { "prettierd", lsp_format = "fallback" },
        python = { "ruff_format" },
        lua = { "stylua" },
        sql = { "sql_formatter", lsp_format = "fallback" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
      },
      format_on_save = { timeout_ms = 2000, lsp_format = "fallback" },
    },
  },
}
