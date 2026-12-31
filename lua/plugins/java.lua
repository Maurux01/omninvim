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
}
