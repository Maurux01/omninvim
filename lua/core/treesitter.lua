local M = {}

M.parsers = {
  "javascript", "typescript", "tsx", "html", "css", "scss",
  "python", "java", "sql", "json", "jsonc", "yaml", "toml", "xml",
  "lua", "bash", "powershell",
  "markdown", "markdown_inline",
  "vim", "vimdoc", "query", "regex",
  "gitignore", "diff",
}

function M.setup()
  if vim.fn.has("nvim-0.12") == 0 then
    require("nvim-treesitter.configs").setup({
      ensure_installed = vim.env.SIMPLEVIM_INSTALL == "1" and {} or M.parsers,
      highlight = { enable = true },
      indent = { enable = true },
    })
    return
  end

  local ts = require("nvim-treesitter")
  ts.setup()
  if vim.env.SIMPLEVIM_INSTALL ~= "1" then
    ts.install(M.parsers)
  end
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("SimplevimTreesitter", { clear = true }),
    callback = function(event)
      local lang = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
      if lang and vim.list_contains(M.parsers, lang) then
        -- A parser may still be downloading on the first launch.
        if pcall(vim.treesitter.start, event.buf, lang) then
          vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end
    end,
  })
end

function M.install()
  -- nvim-treesitter pregunta "reinstall? y/n" en headless si el parser ya
  -- existe: eso dejaba el instalador colgado. Solo instalamos los que faltan.
  local missing = {}
  for _, lang in ipairs(M.parsers) do
    if not pcall(vim.treesitter.language.add, lang) then
      table.insert(missing, lang)
    end
  end
  if #missing == 0 then
    return
  end

  if vim.fn.has("nvim-0.12") == 1 then
    require("nvim-treesitter").install(missing):wait(120000)
  else
    vim.cmd("TSInstallSync " .. table.concat(missing, " "))
  end

  for _, lang in ipairs(missing) do
    assert(vim.treesitter.language.add(lang), "No se pudo instalar el parser: " .. lang)
  end
end

return M
