-- Formatter binaries used by conform.nvim (see conform.lua). Mason downloads
-- them into its bin directory, which conform already looks at, so `<Leader>lf`
-- and format-on-save work on a fresh machine without a manual tool hunt.
--
-- Run `<Leader>pM` (MasonToolsUpdate) after changing this list.

---@type LazySpec
return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed, {
        "stylua", -- Lua
        "prettier", -- JS/TS/JSON/YAML/Markdown/HTML/CSS
        "ruff", -- Python (format + import sorting + lint)
        "tree-sitter-cli", -- needed by nvim-treesitter main to build parsers
      })
    end,
  },
}
