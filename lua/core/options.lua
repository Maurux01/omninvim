-- Desactivar netrw lo antes posible: nvim-tree lo exige antes de que
-- se cargue el runtime (si se hace dentro del config de lazy ya es tarde
-- y netrwPlugin.vim ya fue sourced).
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Desactivar providers que no usamos (arranque más rápido).
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

local opt = vim.opt

opt.number = true
opt.relativenumber = false
-- Caracteres visibles para las divisiones verticales y horizontales.
-- Sin esto Neovim usa espacios o el theme transparente los deja invisibles.
opt.fillchars = {
  eob = " ",
  vert = "│",
  vertleft = "┤",
  vertright = "├",
  horiz = "─",
  horizup = "┴",
  horizdown = "┬",
  verthoriz = "┼",
}
-- Cada split horizontal conserva su propia statusline -> se ve la división.
opt.laststatus = 2
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen"
opt.cmdheight = 0
opt.mouse = "a"
opt.showmode = false
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true
opt.autoindent = true
opt.wrap = false
opt.ignorecase = true
opt.smartcase = true
opt.cursorline = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 200
opt.timeoutlen = 350
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.pumheight = 10
opt.undofile = true
opt.confirm = false
opt.smoothscroll = true
opt.inccommand = "split"
opt.breakindent = true
if vim.fn.executable("rg") == 1 then
  opt.grepprg = "rg --vimgrep --smart-case --hidden --glob '!.git/'"
  opt.grepformat = "%f:%l:%c:%m"
end
-- Clipboard del sistema: en i3/X11 usa xclip, en Wayland usa wl-clipboard.
-- unnamedplus hace que todo yank/delete vaya al portapapeles del sistema.
if vim.env.WAYLAND_DISPLAY and vim.env.WAYLAND_DISPLAY ~= "" then
  vim.g.clipboard = {
    name = "wl-clipboard",
    copy = {
      ["+"] = "wl-copy --foreground --type text/plain",
      ["*"] = "wl-copy --foreground --primary --type text/plain",
    },
    paste = {
      ["+"] = { "sh", "-c", "wl-paste --no-newline 2>/dev/null || true" },
      ["*"] = { "sh", "-c", "wl-paste --primary --no-newline 2>/dev/null || true" },
    },
    cache_enabled = 1,
  }
elseif vim.env.DISPLAY and vim.env.DISPLAY ~= "" then
  vim.g.clipboard = {
    name = "xclip",
    copy = {
      ["+"] = { "xclip", "-quiet", "-i", "-selection", "clipboard" },
      ["*"] = { "xclip", "-quiet", "-i", "-selection", "primary" },
    },
    paste = {
      ["+"] = { "sh", "-c", "xclip -o -selection clipboard 2>/dev/null || true" },
      ["*"] = { "sh", "-c", "xclip -o -selection primary 2>/dev/null || true" },
    },
    cache_enabled = 1,
  }
end
opt.clipboard = "unnamedplus"

-- Texto plano / escritura: mejor lectura sin afectar código.
vim.opt.spelllang = { "es", "en" }
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("PlainTextSettings", { clear = true }),
  pattern = { "text", "markdown", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
  end,
  desc = "Ajustes de lectura para texto/markdown",
})

-- Neovim solo usa WinSeparator (no existe WinSeparatorNC): todos los
-- bordes comparten el mismo color, por eso activa/inactiva se veían igual.
-- Se deja una base visible y el plugin colorful-winsep pinta la activa.
local function fix_winseparator()
  vim.api.nvim_set_hl(0, "WinSeparator", { fg = "#6c7086", bg = "NONE", bold = true })
end
fix_winseparator()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("FixWinSeparator", { clear = true }),
  callback = fix_winseparator,
  desc = "Mantener divisores de splits visibles con cualquier theme",
})
