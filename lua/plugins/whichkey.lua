return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 350,
      icons = { mappings = true },
      spec = {
        { "<leader>f", group = "buscar/archivos" },
        { "<leader>g", group = "git" },
        { "<leader>x", group = "diagnósticos (Trouble)" },
        { "<leader>c", group = "código" },
        { "<leader>cj", group = "java" },
        { "<leader>b", group = "buffers" },
        { "<leader>d", group = "debug" },
        { "<leader>n", group = "notificaciones" },
        { "<leader>p", group = "preview" },
        { "<leader>s", group = "screenshot" },
        { "<leader>y", group = "yank" },
        { "<leader>t", group = "terminal/tests/tema" },
      },
    },
    keys = {
      {
        "<leader>?",
        function() require("which-key").show({ global = false }) end,
        desc = "Keymaps del buffer",
      },
    },
  },
}
