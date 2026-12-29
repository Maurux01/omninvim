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
    event = { "InsertEnter", "CmdlineEnter" },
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
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
      "b0o/schemastore.nvim", -- intellisense de package.json, tsconfig, .eslintrc, etc.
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

      -- JS/TS (Node, Vite, NestJS): intellisense de imports/módulos npm
      vim.lsp.config("vtsls", {
        capabilities = capabilities,
        settings = {
          javascript = {
            suggest = { completeFunctionCalls = true },
            updateImportsOnFileMove = { enabled = "always" },
          },
          typescript = {
            suggest = { completeFunctionCalls = true },
            updateImportsOnFileMove = { enabled = "always" },
            preferences = {
              importModuleSpecifier = "relative",
              includeCompletionsForModuleExports = true,
            },
          },
        },
      })
      -- ESLint: usa eslint global (instalado por script.sh) o el del proyecto
      local npm_roots = vim.fn.systemlist("npm root -g 2>/dev/null") or {}
      local home_npm = vim.env.HOME and (vim.env.HOME .. "/.local/lib/node_modules") or nil
      local eslint_node_paths = {}
      for _, p in ipairs({ home_npm, (npm_roots[1] or "") }) do
        if p ~= "" and p ~= nil and vim.fn.isdirectory(p) == 1 then
          eslint_node_paths[#eslint_node_paths + 1] = p
        end
      end
      vim.lsp.config("eslint", {
        capabilities = capabilities,
        settings = {
          eslint = {
            nodePath = #eslint_node_paths > 0 and eslint_node_paths or nil,
            lintTask = { enable = true },
            workingDirectory = { mode = "auto" },
          },
        },
      })
      -- JSON con schemas: autocompletado en package.json / npm / tsconfig / eslint
      vim.lsp.config("jsonls", {
        capabilities = capabilities,
        settings = {
          json = {
            schemas = require("schemastore").json.schemas(),
            validate = { enable = true },
          },
        },
      })
      -- Postgres / SQL
      vim.lsp.config("postgres_lsp", {
        capabilities = capabilities,
        root_markers = { "postgres-language-server.jsonc", ".git", "package.json", "pyproject.toml" },
        workspace_required = false,
      })
      -- Vimscript / Lua de Neovim
      vim.lsp.config("vimls", {
        capabilities = capabilities,
        init_options = {
          isNeovim = true,
          vimruntime = vim.env.VIMRUNTIME or "",
          runtimepath = vim.o.runtimepath,
          diagnostic = { enable = true },
          indexes = { runtimepath = true, gap = 100, count = 3 },
          suggest = { fromVimruntime = true, fromRuntimepath = true },
        },
      })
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
      -- Java (jdtls instalado por Mason/script.sh) + bundles de debug/test
      local mason = vim.fn.stdpath("data") .. "/mason/packages"
      local bundles = {}
      local debug_jar = vim.fn.glob(mason .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true)
      if debug_jar ~= "" then
        bundles[#bundles + 1] = debug_jar
      end
      local test_jars = vim.fn.glob(mason .. "/java-test/extension/server/*.jar", true, true)
      vim.list_extend(bundles, test_jars)
      vim.lsp.config("jdtls", {
        capabilities = capabilities,
        init_options = { bundles = bundles },
      })

      local servers = {
        "vtsls",
        "tailwindcss",
        "html",
        "emmet_language_server",
        "cssls",
        "jsonls",
        "eslint",
        "postgres_lsp",
        "vimls",
        "marksman",
        "yamlls",
        "taplo",
        "pyright",
        "ruff",
        "lua_ls",
        "bashls",
        "powershell_es",
        "jdtls",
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
    "brenoprata10/nvim-highlight-colors",
    config = function()
      require("nvim-highlight-colors").setup({ render = "background" })
    end,
  },
}
