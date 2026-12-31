return {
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
  {
    "theHamsta/nvim-dap-virtual-text",
    dependencies = { "mfussenegger/nvim-dap" },
    keys = {
      { "<leader>dv", function() require("nvim-dap-virtual-text").toggle() end, desc = "Debug: virtual text" },
    },
    opts = { commented = true },
  },
}
