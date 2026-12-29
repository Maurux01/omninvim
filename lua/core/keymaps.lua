vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set("n", "<C-h>", "<cmd>NavigatorLeft<CR>", { desc = "Window Left" })
vim.keymap.set("n", "<C-l>", "<cmd>NavigatorRight<CR>", { desc = "Window Right" })
vim.keymap.set("n", "<C-j>", "<cmd>NavigatorDown<CR>", { desc = "Window Down" })
vim.keymap.set("n", "<C-k>", "<cmd>NavigatorUp<CR>", { desc = "Window Up" })

-- Cierre con fuerza: no preguntan por cambios sin guardar
-- (el buffer modificado queda oculto, no se pierde).
vim.keymap.set("n", "<C-w>c", "<cmd>close!<CR>", { desc = "Cerrar ventana (force)" })
vim.keymap.set("n", "<C-w>o", "<cmd>only!<CR>", { desc = "Solo esta ventana (force)" })

-- Terminal: <Esc> sale a Normal, <C-hjkl> navega ventanas.
vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { desc = "Terminal Normal Mode" })
vim.keymap.set("t", "<C-h>", [[<C-\><C-n><cmd>NavigatorLeft<CR>]], { desc = "Window Left" })
vim.keymap.set("t", "<C-l>", [[<C-\><C-n><cmd>NavigatorRight<CR>]], { desc = "Window Right" })
vim.keymap.set("t", "<C-j>", [[<C-\><C-n><cmd>NavigatorDown<CR>]], { desc = "Window Down" })
vim.keymap.set("t", "<C-k>", [[<C-\><C-n><cmd>NavigatorUp<CR>]], { desc = "Window Up" })

-- Toggle terminal (abajo, reutiliza el mismo buffer)
local term_buf, term_win
local function toggle_terminal()
  if term_win and vim.api.nvim_win_is_valid(term_win) then
    vim.api.nvim_win_hide(term_win)
    term_win = nil
    return
  end
  vim.cmd("botright split")
  vim.cmd("resize 12")
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd("terminal")
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
  term_win = vim.api.nvim_get_current_win()
  vim.cmd("startinsert")
end
vim.keymap.set("n", "<leader>tt", toggle_terminal, { desc = "Terminal (toggle)" })
vim.keymap.set("t", "<leader>tt", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-\\><C-n>", true, false, true), "n", false)
  toggle_terminal()
end, { desc = "Terminal (toggle)" })

vim.keymap.set("n", "<leader>a", function() require("harpoon"):list():add() end, { desc = "Harpoon Add" })
vim.keymap.set("n", "<leader>h", function() require("harpoon").ui:toggle_quick_menu(require("harpoon"):list()) end, { desc = "Harpoon Menu" })
vim.keymap.set("n", "<leader>H", function() require("harpoon"):list():clear() end, { desc = "Harpoon Clear All" })
vim.keymap.set("n", "<leader>1", function() require("harpoon"):list():select(1) end, { desc = "Harpoon 1" })
vim.keymap.set("n", "<leader>2", function() require("harpoon"):list():select(2) end, { desc = "Harpoon 2" })
vim.keymap.set("n", "<leader>3", function() require("harpoon"):list():select(3) end, { desc = "Harpoon 3" })
vim.keymap.set("n", "<leader>4", function() require("harpoon"):list():select(4) end, { desc = "Harpoon 4" })

vim.keymap.set({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash Jump" })
vim.keymap.set("n", "<leader>z", "<cmd>ZenMode<CR>", { desc = "Zen Mode" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")
vim.keymap.set("n", "<C-s>", "<cmd>w<CR>", { desc = "Save" })
vim.keymap.set({ "i", "x", "s" }, "<C-s>", "<Esc><cmd>w<CR>", { desc = "Save" })

-- Mover líneas en visual (con indentación automática)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { desc = "Mover línea abajo", silent = true })
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { desc = "Mover línea arriba", silent = true })

-- Mantener selección al indentar
vim.keymap.set("v", "<", "<gv", { desc = "Indent left" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right" })

-- Diagnósticos rápidos (API 0.11+; silencioso cuando no hay diagnósticos)
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Diagnóstico anterior" })
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Diagnóstico siguiente" })
vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Diagnóstico (float)" })

-- Formatear buffer
vim.keymap.set({ "n", "v" }, "<leader>cf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Formatear buffer" })

-- Utilidades
vim.keymap.set("n", "<leader>l", "<cmd>Lazy<CR>", { desc = "Lazy" })
vim.keymap.set("n", "<leader>cm", "<cmd>Mason<CR>", { desc = "Mason" })
vim.keymap.set("n", "<leader>li", "<cmd>LspInfo<CR>", { desc = "LSP info" })

vim.keymap.set("n", "<S-h>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Prev Buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next Buffer" })
vim.keymap.set("n", "<leader>bd", function()
  -- Cierre inteligente: NvimTree no cuenta como buffer.
  -- Si es el último archivo real, cierra el tree también para no
  -- dejar el tree huérfano (evita tener que hacer `:q!`).
  local function real_bufs()
    local t = {}
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
        local ft = vim.bo[b].filetype
        if ft ~= "NvimTree" and ft ~= "alpha" and ft ~= "dashboard" and ft ~= "oil" then
          t[#t + 1] = b
        end
      end
    end
    return t
  end
  if #real_bufs() <= 1 then
    pcall(function() require("nvim-tree.api").tree.close() end)
    vim.cmd("bdelete!")
    -- Si queda dashboard/alpha úsalo, si no sal de Neovim.
    if #vim.fn.getbufinfo({ buflisted = 1 }) == 0 then
      if not pcall(vim.cmd, "Alpha") then
        vim.cmd("quitall!")
      end
    end
  else
    vim.cmd("bdelete!")
  end
end, { desc = "Close Buffer" })

local theme_file = vim.fn.stdpath("state") .. "/colorscheme.txt"

local function apply_theme(cmd, plugin)
  if plugin then
    pcall(require("lazy").load, { plugins = { plugin } })
  end
  local ok = pcall(vim.cmd, cmd)
  if ok then
    pcall(vim.fn.writefile, { cmd, plugin or "" }, theme_file)
  end
  return ok
end

local function load_saved_theme()
  local ok, lines = pcall(vim.fn.readfile, theme_file)
  if not ok or not lines or not lines[1] or lines[1] == "" then return end
  local cmd = lines[1]
  local plugin = lines[2]
  if plugin == "" then plugin = nil end
  -- catppuccin ya se carga por defecto; evita trabajo extra
  if cmd == "colorscheme catppuccin" or cmd == "colorscheme catppuccin-frappe" then
    pcall(vim.cmd, cmd)
    return
  end
  apply_theme(cmd, plugin)
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function() vim.schedule(load_saved_theme) end,
})

vim.keymap.set("n", "<leader>th", function()
  local themes = {
    { name = "Catppuccin Frappe", cmd = "colorscheme catppuccin-frappe", plugin = "catppuccin" },
    { name = "Catppuccin Mocha", cmd = "colorscheme catppuccin-mocha", plugin = "catppuccin" },
    { name = "Catppuccin Macchiato", cmd = "colorscheme catppuccin-macchiato", plugin = "catppuccin" },
    { name = "Rose Pine Moon", cmd = "colorscheme rose-pine", plugin = "rose-pine" },
    { name = "Tokyo Night", cmd = "colorscheme tokyonight-night", plugin = "tokyonight.nvim" },
    { name = "Gruvbox Material", cmd = "colorscheme gruvbox-material", plugin = "gruvbox-material" },
    { name = "Everforest", cmd = "colorscheme everforest", plugin = "everforest" },
    { name = "Nord", cmd = "colorscheme nord", plugin = "nord.nvim" },
    { name = "OneDark", cmd = "colorscheme onedark", plugin = "onedark.nvim" },
    { name = "Kanagawa Wave", cmd = "colorscheme kanagawa", plugin = "kanagawa.nvim" },
    { name = "Dracula", cmd = "colorscheme dracula", plugin = "dracula.nvim" },
    { name = "Cyberdream", cmd = "colorscheme cyberdream", plugin = "cyberdream.nvim" },
    { name = "Eldritch", cmd = "colorscheme eldritch", plugin = "eldritch.nvim" },
    { name = "Oxocarbon", cmd = "colorscheme oxocarbon", plugin = "oxocarbon.nvim" },
    { name = "Moonfly", cmd = "colorscheme moonfly", plugin = "moonfly" },
    { name = "Sonokai", cmd = "colorscheme sonokai", plugin = "sonokai" },
    { name = "Code Dark", cmd = "colorscheme codedark", plugin = "vim-code-dark" },
    { name = "VSCode", cmd = "colorscheme vscode", plugin = "vscode" },
    { name = "GitHub Dark", cmd = "colorscheme github_dark", plugin = "github-theme" },
    { name = "Nightfox", cmd = "colorscheme nightfox", plugin = "nightfox.nvim" },
    { name = "Material Darker", cmd = "colorscheme material", plugin = "material.nvim" },
    { name = "Nordic", cmd = "colorscheme nordic", plugin = "nordic" },
    { name = "Melange", cmd = "colorscheme melange", plugin = "melange" },
    { name = "Tokyo Dark", cmd = "colorscheme tokyodark", plugin = "tokyodark.nvim" },
    { name = "Ayu Dark", cmd = "colorscheme ayu", plugin = "ayu" },
    { name = "OneNord", cmd = "colorscheme onenord", plugin = "onenord" },
    { name = "Vesper", cmd = "colorscheme vesper", plugin = "vesper" },
  }
  require("telescope.pickers").new({}, {
    prompt_title = "Select Theme",
    finder = require("telescope.finders").new_table({
      results = themes,
      entry_maker = function(entry)
        return { value = entry, display = entry.name, ordinal = entry.name }
      end,
    }),
    sorter = require("telescope.config").values.generic_sorter({}),
    attach_mappings = function(prompt_bufnr)
      require("telescope.actions").select_default:replace(function()
        local selection = require("telescope.actions.state").get_selected_entry()
        require("telescope.actions").close(prompt_bufnr)
        if selection then
          apply_theme(selection.value.cmd, selection.value.plugin)
        end
      end)
      return true
    end,
  }):find()
end, { desc = "Change Theme" })
