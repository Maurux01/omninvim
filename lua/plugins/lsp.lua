return {
  {
    "nvim-treesitter/nvim-treesitter",
    -- The legacy configs module was removed on main (Neovim 0.12+).
    branch = vim.fn.has("nvim-0.12") == 1 and "main" or "master",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("core.treesitter").setup()
    end,
  },
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "saghen/blink.cmp",
    version = "*",
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        ["<CR>"] = { "accept", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        menu = { border = "rounded" },
        documentation = { auto_show = true, auto_show_delay_ms = 200, window = { border = "rounded" } },
        ghost_text = { enabled = false },
      },
      signature = { enabled = true, window = { border = "rounded" } },
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
    },
    config = function()
      local capabilities = require("blink.cmp").get_lsp_capabilities()

      -- gd/gD no son defaults de Neovim: se definen al adjuntar el LSP
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("SimplevimLspKeys", { clear = true }),
        callback = function(event)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "Go to Definition" })
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = event.buf, desc = "Go to Declaration" })
        end,
      })

      -- Diagnósticos: útiles pero discretos (sin spam de popups al escribir)
      vim.diagnostic.config({
        virtual_text = { spacing = 2, prefix = "●" },
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
      })

      vim.lsp.config("vtsls", { capabilities = capabilities })
      vim.lsp.config("tailwindcss", { capabilities = capabilities })
      vim.lsp.config("html", {
        capabilities = capabilities,
        filetypes = { "html", "templ" },
        settings = {
          html = { format = { enable = true } },
        },
        init_options = {
          provideFormatter = true,
          embeddedLanguages = { css = true, javascript = true },
          configurationSection = { "html", "css", "javascript" },
        },
      })
      -- Emmet: expansiones tipo `div.container>ul>li*3` + sugerencias
      -- en html, css, jsx, tsx, vue, svelte, php, etc.
      vim.lsp.config("emmet_language_server", {
        capabilities = capabilities,
        filetypes = {
          "html", "css", "scss", "sass", "less",
          "javascript", "javascriptreact", "typescript", "typescriptreact",
          "vue", "svelte", "php", "eruby", "templ",
        },
      })
      vim.lsp.config("cssls", { capabilities = capabilities })
      vim.lsp.config("jsonls", { capabilities = capabilities })
      vim.lsp.config("eslint", { capabilities = capabilities })
      vim.lsp.config("marksman", { capabilities = capabilities })
      vim.lsp.config("yamlls", { capabilities = capabilities })
      vim.lsp.config("taplo", { capabilities = capabilities })
      vim.lsp.config("bashls", { capabilities = capabilities })
      vim.lsp.config("powershell_es", { capabilities = capabilities })
      vim.lsp.config("pyright", { capabilities = capabilities })
      vim.lsp.config("ruff", { capabilities = capabilities })
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        settings = {
          Lua = {
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
          },
        },
      })

      local servers = {
        "vtsls",
        "tailwindcss",
        "html",
        "emmet_language_server",
        "cssls",
        "jsonls",
        "eslint",
        "marksman",
        "yamlls",
        "taplo",
        "pyright",
        "ruff",
        "lua_ls",
        "bashls",
        "powershell_es",
      }

      require("mason-lspconfig").setup({
        -- No auto-instalar en arranque: evita notificaciones de error si no hay red.
        -- Instala con :Mason o con ./script.sh.
        automatic_enable = false,
        automatic_installation = false,
      })

      vim.lsp.enable(servers)
    end,
  },
  {
    "nvim-java/nvim-java",
    ft = "java",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    config = function()
      require("java").setup()
      vim.lsp.config("jdtls", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      vim.lsp.enable("jdtls")
    end,
  },
  {
    "brenoprata10/nvim-highlight-colors",
    config = function()
      require("nvim-highlight-colors").setup({ render = "background" })
    end,
  },
}
