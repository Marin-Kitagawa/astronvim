-- flash.nvim -- jump anywhere on screen in about two keystrokes.
--
-- `<Leader>j` starts a jump: type the two characters you want to land on, then
-- press the label next to the match. `<Leader>J` selects a syntax node the same
-- way, and `f`/`t`/`F`/`T` keep their label enhancement for repeated matches.
--
-- `s`/`S` are deliberately *not* mapped here. Flash used to own `s` (normal and
-- operator mode), which shadowed Vim's native `s` = delete the character under
-- the cursor and enter insert mode. Native `s`, `S`, `cc` and every other
-- standard binding now behave exactly as stock Neovim.
--
-- Flash in operator-pending mode still works through the same prefix, e.g.
-- `d<Leader>j` + two chars + label deletes up to the jump target.

---@type LazySpec
return {
  "folke/flash.nvim",
  event = "VeryLazy",
  ---@type Flash.Config
  opts = {
    modes = {
      -- keep `/` and `?` usable as plain search; labels only on demand
      search = { enabled = false },
      char = {
        -- f/t/F/T enhanced, but do not hijack `;`/`,` repeat
        jump_labels = true,
      },
    },
  },
  keys = {
    {
      "<Leader>j",
      mode = { "n", "x", "o" },
      function() require("flash").jump() end,
      desc = "Flash jump",
    },
    {
      "<Leader>J",
      mode = { "n", "x", "o" },
      function() require("flash").treesitter() end,
      desc = "Flash treesitter select",
    },
    { "r", mode = "o", function() require("flash").remote() end, desc = "Remote flash" },
    { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter search" },
    { "<C-s>", mode = "c", function() require("flash").toggle() end, desc = "Toggle flash search" },
  },
}
