return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
        mode = { "n", "v" },
        desc = "Formatear buffer",
      },
    },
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
