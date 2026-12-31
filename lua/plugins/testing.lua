return {
  {
    "nvim-neotest/neotest",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-neotest/neotest-python",
      "nvim-neotest/neotest-jest",
      "marilari88/neotest-vitest",
    },
    keys = {
      { "<leader>tn", function() require("neotest").run.run() end, desc = "Test: nearest" },
      { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end, desc = "Test: file" },
      { "<leader>ts", function() require("neotest").summary.toggle() end, desc = "Test: summary" },
      { "<leader>to", function() require("neotest").output.open({ enter = true }) end, desc = "Test: output" },
      { "<leader>tS", function() require("neotest").run.stop() end, desc = "Test: stop" },
    },
    config = function()
      local adapters = {
        require("neotest-python")({
          runner = "pytest",
          python = function()
            local venv = os.getenv("VIRTUAL_ENV")
            if venv and venv ~= "" then return venv .. "/bin/python" end
            return "python3"
          end,
        }),
      }
      local ok_vitest, vitest = pcall(require, "neotest-vitest")
      if ok_vitest then adapters[#adapters + 1] = vitest end
      local ok_jest, jest = pcall(require, "neotest-jest")
      if ok_jest then
        adapters[#adapters + 1] = jest({
          jestCommand = "npm test --",
          env = { CI = true },
          cwd = function() return vim.fn.getcwd() end,
        })
      end
      require("neotest").setup({ adapters = adapters })
    end,
  },
}
