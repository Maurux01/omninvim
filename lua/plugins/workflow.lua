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
      { "<leader>xl", "<cmd>Trouble loclist toggle<CR>", desc = "Loclist (Trouble)" },
    },
    opts = {},
  },
  {
    "folke/todo-comments.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Prev TODO" },
      { "<leader>xt", "<cmd>TodoTrouble<CR>", desc = "TODOs (Trouble)" },
      { "<leader>ft", "<cmd>TodoTelescope<CR>", desc = "TODOs (Telescope)" },
    },
  },
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash Jump" },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function() require("flash").remote() end, desc = "Flash Remote" },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Flash Treesitter Search" },
    },
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>a", function() require("harpoon"):list():add() end, desc = "Harpoon Add" },
      { "<leader>h", function() local h = require("harpoon"); h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon Menu" },
      { "<leader>H", function() require("harpoon"):list():clear() end, desc = "Harpoon Clear All" },
      { "<leader>1", function() require("harpoon"):list():select(1) end, desc = "Harpoon 1" },
      { "<leader>2", function() require("harpoon"):list():select(2) end, desc = "Harpoon 2" },
      { "<leader>3", function() require("harpoon"):list():select(3) end, desc = "Harpoon 3" },
      { "<leader>4", function() require("harpoon"):list():select(4) end, desc = "Harpoon 4" },
    },
    config = function()
      require("harpoon"):setup()
    end,
  },
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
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
    lazy = false,
    opts = {},
  },
  {
    "gbprod/yanky.nvim",
    event = "BufReadPost",
    opts = {
      ring = { history_length = 60, storage = "shada" },
      highlight = { timer = 120 },
    },
    keys = {
      { "y", "<Plug>(YankyYank)", mode = { "n", "x" }, desc = "Yank" },
      { "p", "<Plug>(YankyPutAfter)", mode = { "n", "x" }, desc = "Paste After" },
      { "P", "<Plug>(YankyPutBefore)", mode = { "n", "x" }, desc = "Paste Before" },
      { "<C-p>", "<Plug>(YankyCycleForward)", desc = "Yanky cycle forward" },
      { "<C-n>", "<Plug>(YankyCycleBackward)", desc = "Yanky cycle backward" },
      { "<leader>yh", "<cmd>YankyRingHistory<CR>", desc = "Yank history" },
    },
  },
  {
    "chrisgrieser/nvim-genghis",
    dependencies = { "stevearc/dressing.nvim" },
    keys = {
      { "<leader>fn", function() require("genghis").createNewFile() end, desc = "New File" },
      { "<leader>fr", function() require("genghis").renameFile() end, desc = "Rename File" },
      { "<leader>fm", function() require("genghis").moveAndRenameFile() end, desc = "Move File" },
      { "<leader>fD", function() require("genghis").trashFile() end, desc = "Trash File" },
    },
  },
}
