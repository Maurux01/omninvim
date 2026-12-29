return {
  -- Mason ya instala jdtls/java-debug-adapter/java-test por script.sh.
  -- El LSP de Java se configura en lua/plugins/lsp.lua (sin nvim-java pesado).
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
