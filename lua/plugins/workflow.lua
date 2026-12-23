return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<CR>", desc = "Buscar archivos" },
      { "<leader>fg", "<cmd>Telescope live_grep<CR>", desc = "Buscar texto (grep)" },
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "Buffers" },
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "Ayuda" },
      { "<leader>fo", "<cmd>Telescope oldfiles<CR>", desc = "Archivos recientes" },
      { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Símbolos del archivo" },
      { "<leader>fS", "<cmd>Telescope lsp_workspace_symbols<CR>", desc = "Símbolos del workspace" },
      { "<leader>fd", "<cmd>Telescope diagnostics bufnr=0<CR>", desc = "Diagnósticos (archivo)" },
    },
    config = function()
      local actions = require("telescope.actions")
      require("telescope").setup({
        defaults = {
          prompt_prefix = "   ",
          selection_caret = "▸ ",
          path_display = { "smart" },
          sorting_strategy = "ascending",
          layout_config = { prompt_position = "top" },
          mappings = {
            i = {
              ["<C-j>"] = actions.move_selection_next,
              ["<C-k>"] = actions.move_selection_previous,
              ["<Esc>"] = actions.close,
            },
          },
        },
      })
    end,
  },
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "Trouble",
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnósticos (Trouble)" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Diagnósticos buffer" },
      { "<leader>xs", "<cmd>Trouble symbols toggle focus=false<CR>", desc = "Símbolos (Trouble)" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<CR>", desc = "Quickfix (Trouble)" },
    },
    config = function()
      require("trouble").setup()
    end,
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("harpoon"):setup()
    end,
  },
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      -- Oil abre el directorio COMO UN BUFFER: editas, creas y
      -- renombras sin abrir/cerrar el tree lateral.
      { "-", "<cmd>Oil<CR>", desc = "Oil (dir como buffer)" },
      { "<leader>o", "<cmd>Oil<CR>", desc = "Oil (dir como buffer)" },
    },
    opts = {
      -- Solo nvim-tree secuestra `nvim <dir>`: oil se abre
      -- explicito con `-` / <leader>o para no pelear al inicio.
      default_file_explorer = false,
      view_options = { show_hidden = true },
      skip_confirm_for_simple_edits = true,
    },
  },
  {
    "numToStr/Navigator.nvim",
    config = function()
      require("Navigator").setup()
    end,
  },
  {
    "gbprod/yanky.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
      require("yanky").setup({
        ring = {
          history_length = 100,
          storage_path = vim.fn.stdpath("data") .. "/yanky",
        },
      })

      vim.keymap.set({ "n", "x" }, "y", "<Plug>(YankyYank)", { desc = "Yank" })
      vim.keymap.set({ "n", "x" }, "p", "<Plug>(YankyPutAfter)", { desc = "Paste After" })
      vim.keymap.set({ "n", "x" }, "P", "<Plug>(YankyPutBefore)", { desc = "Paste Before" })

      vim.keymap.set("n", "<C-p>", "<Plug>(YankyCycleForward)", { desc = "Yanky cycle forward" })
      vim.keymap.set("n", "<C-n>", "<Plug>(YankyCycleBackward)", { desc = "Yanky cycle backward" })
      vim.keymap.set("n", "<leader>yh", "<cmd>YankyRingHistory<CR>", { desc = "Yank history" })
    end,
  },
  {
    "chrisgrieser/nvim-genghis",
    dependencies = { "stevearc/dressing.nvim" },
    config = function()
      local genghis = require("genghis")

      vim.keymap.set(
        "n",
        "<leader>fn",
        genghis.createNewFile,
        { desc = "New File" }
      )

      vim.keymap.set(
        "n",
        "<leader>fr",
        genghis.renameFile,
        { desc = "Rename File" }
      )

      vim.keymap.set(
        "n",
        "<leader>fm",
        genghis.moveAndRenameFile,
        { desc = "Move File" }
      )

      vim.keymap.set(
        "n",
        "<leader>fD",
        genghis.trashFile,
        { desc = "Trash File" }
      )
    end,
  },
  {
    "wakatime/vim-wakatime",
    event = "VeryLazy",
  },
}
