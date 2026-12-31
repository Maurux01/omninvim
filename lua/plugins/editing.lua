return {
  -- Cierre automatico de {} [] () "" '' ``
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({
        check_ts = true, -- usa treesitter para no cerrar dentro de strings, etc.
        fast_wrap = { map = "<M-e>" }, -- Alt+e envuelve la palabra con el par
      })
    end,
  },
  -- Cierre automatico de tags <> </> en html, jsx, tsx, vue, svelte, etc.
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte", "xml", "php", "markdown" },
    opts = {},
  },
  -- Comentarios rápidos (gcc / gc en visual). Incluye jsx/tsx.
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    dependencies = { "JoosepAlviste/nvim-ts-context-commentstring" },
    config = function()
      require("ts_context_commentstring").setup({ enable_autocmd = false })
      require("Comment").setup({
        pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
      })
    end,
  },
  -- Rodear/cambiar pares: gsa, gsd, gsr, etc. (prefijo gs para no chocar con flash "s")
  {
    "echasnovski/mini.surround",
    event = "VeryLazy",
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },
  -- Detecta indentación del archivo automáticamente
  { "NMAC427/guess-indent.nvim", event = "BufReadPost", opts = {} },
  -- Mejor % y matching de palabras
  { "andymass/vim-matchup", event = "BufReadPost", init = function() vim.g.matchup_matchparen_offscreen = { method = "popup" } end },
}
