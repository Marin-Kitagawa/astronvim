-- trouble.nvim -- a stable, editable panel for diagnostics, symbols, LSP
-- references and the quickfix list, instead of a picker that disappears the
-- moment you act on an item.
--
-- The keys reuse the existing `<Leader>x` list group. `<Leader>xq` and
-- `<Leader>xl` keep their AstroNvim meanings (plain quickfix / location list),
-- so trouble's quickfix view gets the capital `<Leader>xQ`.

---@type LazySpec
return {
  "folke/trouble.nvim",
  cmd = "Trouble",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    focus = true, -- jump into the panel when it opens
    auto_close = true, -- close it again once the last item is used
    auto_preview = false, -- do not steal focus with a preview on every move
    use_diagnostic_signs = true,
  },
  specs = {
    {
      "AstroNvim/astrocore",
      opts = function(_, opts)
        local maps = opts.mappings
        maps.n["<Leader>xx"] = { "<Cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics (Trouble)" }
        maps.n["<Leader>xX"] = {
          "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>",
          desc = "Buffer diagnostics (Trouble)",
        }
        maps.n["<Leader>xs"] = { "<Cmd>Trouble symbols toggle<CR>", desc = "Symbols (Trouble)" }
        maps.n["<Leader>xt"] = {
          function()
            -- `TodoTrouble` comes from todo-comments; make sure trouble is on
            -- the runtimepath before asking it to render the todo source.
            require("lazy").load { plugins = { "trouble.nvim", "todo-comments.nvim" } }
            vim.cmd "TodoTrouble"
          end,
          desc = "TODO comments (Trouble)",
        }
        maps.n["<Leader>xL"] = { "<Cmd>Trouble lsp toggle<CR>", desc = "LSP references/definitions (Trouble)" }
        maps.n["<Leader>xQ"] = { "<Cmd>Trouble qflist toggle<CR>", desc = "Quickfix (Trouble)" }
      end,
    },
  },
}
