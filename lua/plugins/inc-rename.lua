-- inc-rename.nvim -- preview an LSP rename live in the buffer while you type.
--
-- AstroLSP's default `<Leader>lr` opens a blocking prompt and only shows the
-- result afterwards. This replaces the same buffer-local key with
-- `:IncRename <word-under-cursor>`; noice.nvim (preset `inc_rename = true`)
-- renders the input as a cmdline popup, and every affected occurrence updates
-- as you type. `<Esc>` cancels and restores the original names.

---@type LazySpec
return {
  "smjonas/inc-rename.nvim",
  cmd = "IncRename",
  opts = {},
  specs = {
    {
      "AstroNvim/astrolsp",
      optional = true,
      opts = function(_, opts)
        opts.mappings = opts.mappings or {}
        opts.mappings.n = opts.mappings.n or {}
        opts.mappings.n["<Leader>lr"] = {
          function() return ":IncRename " .. vim.fn.expand "<cword>" end,
          desc = "Rename current symbol (live preview)",
          cond = "textDocument/rename",
          expr = true,
        }
      end,
    },
  },
}
