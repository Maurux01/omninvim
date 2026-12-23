return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({ flavour = "frappe", transparent_background = true })
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  { "rose-pine/neovim", name = "rose-pine", priority = 1000, config = function() require("rose-pine").setup({ variant =
    "moon" }) end },
  { "folke/tokyonight.nvim", priority = 1000, config = function() require("tokyonight").setup({ style = "night", transparent = true }) end },
  { "sainnhe/gruvbox-material", priority = 1000, config = function() vim.g.gruvbox_material_background = "soft" end },
  { "sainnhe/everforest", priority = 1000, config = function() vim.g.everforest_background = "soft" end },
  { "gbprod/nord.nvim", priority = 1000, config = function() require("nord").setup({ transparent = true }) end },
  { "navarasu/onedark.nvim", priority = 1000, config = function() require("onedark").setup({ style = "darker", transparent = true }) end },
  { "rebelot/kanagawa.nvim", priority = 1000, config = function() require("kanagawa").setup({ theme = "wave", transparent = true }) end },
  { "Mofiqul/dracula.nvim", priority = 1000 },
  { "scottmckendry/cyberdream.nvim", priority = 1000 },
  { "eldritch-theme/eldritch.nvim", priority = 1000 },
  { "nyoom-engineering/oxocarbon.nvim", priority = 1000 },
  { "bluz71/vim-moonfly-colors", priority = 1000, name = "moonfly" },
  { "sainnhe/sonokai", priority = 1000 },
  { "tomasiser/vim-code-dark", priority = 1000 },
  { "Mofiqul/vscode.nvim", priority = 1000, name = "vscode" },
  { "projekt0n/github-nvim-theme", priority = 1000, name = "github-theme" },
  { "EdenEast/nightfox.nvim", priority = 1000 },
  { "marko-cerovac/material.nvim", priority = 1000, config = function() vim.g.material_style = "darker" end },
  { "AlexvZyl/nordic.nvim", priority = 1000, name = "nordic" },
  { "savq/melange-nvim", priority = 1000, name = "melange" },
  { "tiagovla/tokyodark.nvim", priority = 1000 },
  { "Shatur/neovim-ayu", priority = 1000, name = "ayu", config = function() vim.g.ayucolor = "dark" end },
  { "rmehri01/onenord.nvim", priority = 1000, name = "onenord" },
  { "datsfilipe/vesper.nvim", priority = 1000, name = "vesper" },

  { "HiPhish/rainbow-delimiters.nvim", event = "BufReadPost" },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = "BufReadPost", opts = { scope = { enabled = false }, indent = { char = "│" } } },
  {
    "sphamba/smear-cursor.nvim",
    event = "VeryLazy",
    opts = {
      stiffness = 0.8,
      trailing_stiffness = 0.6,
      trailing_exponent = 2,
      distance_stop_animating = 0.5,
      hide_target_hack = true,
      time_interval = 7,
    },
  },
  { "mawkler/modicator.nvim", event = "ModeChanged", opts = {} },
  {
    -- Pinta el borde de la ventana ACTIVA (Neovim solo tiene WinSeparator,
    -- sin variante NC, así que sin esto todos los splits se ven iguales).
    "nvim-zh/colorful-winsep.nvim",
    event = { "WinNew" },
    config = function()
      require("colorful-winsep").setup({
        highlight = "#fab387",
        animate = { enabled = false },
        indicator_for_2wins = { position = "center" },
      })
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons", "ThePrimeagen/harpoon" },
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
  { "akinsho/bufferline.nvim", dependencies = "nvim-tree/nvim-web-devicons", config = function() require("bufferline")
        .setup({
          options = {
            -- El tree no es un buffer: reserva su espacio y no lo muestra como tab.
            offsets = {
              { filetype = "NvimTree", text = "File Explorer", highlight = "Directory", separator = true },
            },
            custom_filter = function(bufnr)
              return vim.bo[bufnr].filetype ~= "NvimTree"
            end,
          },
        }) end },
  { "rcarriga/nvim-notify", config = function()
    local notify = require("notify")
    notify.setup({
      stages = "fade",
      render = "compact",
      timeout = 2000,
      max_width = 52,
      max_height = 5,
      top_down = false,
      minimum_width = 20,
      fps = 60,
    })
    vim.notify = notify
    vim.keymap.set("n", "<leader>nd", function()
      notify.dismiss({ silent = true, pending = true })
      pcall(vim.cmd, "NoiceDismiss")
    end, { desc = "Descartar notificaciones" })
  end },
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
          progress = { enabled = true },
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
