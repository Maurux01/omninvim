return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({ flavour = "frappe", transparent_background = true })
      local theme_file = vim.fn.stdpath("state") .. "/colorscheme.txt"
      local ok, lines = pcall(vim.fn.readfile, theme_file)
      local saved = ok and lines and lines[1] or ""
      if saved == "" or saved == "colorscheme catppuccin" or saved == "colorscheme catppuccin-frappe" then
        vim.cmd.colorscheme("catppuccin")
      end
      -- otros temas se aplican en VeryLazy desde keymaps.lua (load_saved_theme)
    end,
  },
  { "rose-pine/neovim", name = "rose-pine", lazy = true, config = function() require("rose-pine").setup({ variant = "moon" }) end },
  { "folke/tokyonight.nvim", lazy = true, config = function() require("tokyonight").setup({ style = "night", transparent = true }) end },
  { "sainnhe/gruvbox-material", lazy = true, config = function() vim.g.gruvbox_material_background = "soft" end },
  { "sainnhe/everforest", lazy = true, config = function() vim.g.everforest_background = "soft" end },
  { "gbprod/nord.nvim", lazy = true, config = function() require("nord").setup({ transparent = true }) end },
  { "navarasu/onedark.nvim", lazy = true, config = function() require("onedark").setup({ style = "darker", transparent = true }) end },
  { "rebelot/kanagawa.nvim", lazy = true, config = function() require("kanagawa").setup({ theme = "wave", transparent = true }) end },
  { "Mofiqul/dracula.nvim", lazy = true },
  { "scottmckendry/cyberdream.nvim", lazy = true },
  { "eldritch-theme/eldritch.nvim", lazy = true },
  { "nyoom-engineering/oxocarbon.nvim", lazy = true },
  { "bluz71/vim-moonfly-colors", lazy = true, name = "moonfly" },
  { "sainnhe/sonokai", lazy = true },
  { "tomasiser/vim-code-dark", lazy = true },
  { "Mofiqul/vscode.nvim", lazy = true, name = "vscode" },
  { "projekt0n/github-nvim-theme", lazy = true, name = "github-theme" },
  { "EdenEast/nightfox.nvim", lazy = true },
  { "marko-cerovac/material.nvim", lazy = true, config = function() vim.g.material_style = "darker" end },
  { "AlexvZyl/nordic.nvim", lazy = true, name = "nordic" },
  { "savq/melange-nvim", lazy = true, name = "melange" },
  { "tiagovla/tokyodark.nvim", lazy = true },
  { "Shatur/neovim-ayu", lazy = true, name = "ayu", config = function() vim.g.ayucolor = "dark" end },
  { "rmehri01/onenord.nvim", lazy = true, name = "onenord" },
  { "datsfilipe/vesper.nvim", lazy = true, name = "vesper" },

  { "HiPhish/rainbow-delimiters.nvim", event = "BufReadPost" },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = "BufReadPost", opts = { scope = { enabled = false }, indent = { char = "│" } } },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      -- Dots for Harpoon slots: ● = current buffer is pinned, ○ = other pins
      local function harpoon_marks()
        local ok, harpoon = pcall(require, "harpoon")
        if not ok then return "" end
        local list_ok, list = pcall(function() return harpoon:list() end)
        if not list_ok or not list or not list.items or #list.items == 0 then
          return ""
        end
        local cur = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
        local parts = {}
        for i, item in ipairs(list.items) do
          if i > 9 then break end
          local path = vim.fn.fnamemodify(item.value or "", ":p")
          parts[#parts + 1] = (path ~= "" and path == cur) and (i .. "●") or (i .. "○")
        end
        return "󰐃 " .. table.concat(parts, " ")
      end
      require("lualine").setup({
        -- globalstatus=false + laststatus=2 (core/options): cada split
        -- dibuja su propio lualine; la activa a color, las inactivas tenues.
        -- El tree y el dashboard no llevan lualine (ahorra una línea y ruido).
        options = {
          theme = "auto",
          globalstatus = false,
          disabled_filetypes = { statusline = { "NvimTree", "alpha" } },
        },
        sections = {
          lualine_c = {
            "filename",
            { harpoon_marks, color = { fg = "#fab387" } },
          },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },
      })
    end,
  },
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    dependencies = "nvim-tree/nvim-web-devicons",
    opts = {
      options = {
        -- El tree no es un buffer: reserva su espacio y no lo muestra como tab.
        offsets = {
          { filetype = "NvimTree", text = "File Explorer", highlight = "Directory", separator = true },
        },
        custom_filter = function(bufnr)
          return vim.bo[bufnr].filetype ~= "NvimTree"
        end,
      },
    },
  },
  {
    "rcarriga/nvim-notify",
    keys = {
      { "<leader>nd", function() require("notify").dismiss({ silent = true, pending = true }); pcall(vim.cmd, "NoiceDismiss") end, desc = "Descartar notificaciones" },
    },
    config = function()
      local notify = require("notify")
      notify.setup({
        stages = "fade",
        render = "compact",
        timeout = 1800,
        max_width = 50,
        max_height = 4,
        top_down = false,
        minimum_width = 20,
        fps = 30,
      })
      vim.notify = notify
    end,
  },
  { "folke/zen-mode.nvim", cmd = "ZenMode", opts = { window = { width = 120 } } },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "rcarriga/nvim-notify",
    },
    config = function()
      require("noice").setup({
        cmdline = { enabled = true, view = "cmdline_popup" },
        popupmenu = { enabled = true },
        messages = { enabled = true, view = "notify", view_error = "notify", view_warn = "notify" },
        lsp = {
          progress = { enabled = false },
          override = {
            ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
            ["vim.lsp.util.stylize_markdown"] = true,
            ["cmp.entry.get_documentation"] = true,
          },
        },
        notify = { enabled = false },
        presets = {
          bottom_search = false,
          command_palette = true,
          -- Los mensajes largos se recortan en la notificación en vez de
          -- abrir un split gigante que tapa el editor.
          long_message_to_split = false,
          lsp_doc_border = true,
        },
        routes = {
          -- Silenciar mensajes ruidosos y poco útiles.
          { filter = { event = "msg_show", kind = "", find = "written" }, opts = { skip = true } },
          { filter = { event = "msg_show", kind = "search_count" }, opts = { skip = true } },
          { filter = { event = "msg_show", find = "yanked" }, opts = { skip = true } },
          { filter = { event = "msg_show", find = "more lines" }, opts = { skip = true } },
          { filter = { event = "msg_show", find = "fewer lines" }, opts = { skip = true } },
          { filter = { event = "msg_show", find = "change;" }, opts = { skip = true } },
          { filter = { event = "msg_show", find = "No information available" }, opts = { skip = true } },
          -- Evitar popups de error por fallos de instalación automática (red/Mason)
          { filter = { event = "notify", find = "mason%-tool%-installer" }, opts = { skip = true } },
          { filter = { event = "notify", find = "Failed to install" }, opts = { skip = true } },
          { filter = { event = "notify", find = "failed to install" }, opts = { skip = true } },
          { filter = { event = "notify", find = ": installing$" }, opts = { skip = true } },
          { filter = { event = "notify", find = ": updating$" }, opts = { skip = true } },
          { filter = { event = "notify", find = "Error executing vim.schedule" }, view = "mini" },
        },
        views = {
          cmdline_popup = {
            position = { row = "30%", col = "50%" },
            size = { width = 60, height = "auto" },
          },
          mini = {
            timeout = 1500,
            position = { row = -2, col = "100%" },
          },
        },
      })
    end,
  },
}
