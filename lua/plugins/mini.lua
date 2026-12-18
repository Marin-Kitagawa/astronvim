-- mini.nvim bundles a collection of small, focused modules. Everything below
-- comes with the single mini.nvim download -- no extra plugins to install.
--
-- surround   -- add/change/delete quotes, brackets and tags around text
-- ai         -- smarter `a`/`i` text objects (function, argument, block)
-- animate    -- animated window open/close/resize and cursor movement
-- hipatterns -- highlight hex colours plus TODO/FIXME/HACK/NOTE words
-- splitjoin  -- toggle a call/table/argument list between one line and many
-- move       -- move lines and visual selections with <M-h/j/k/l>
-- align      -- align text on a character with <Leader>a (preview: <Leader>A)
--
-- Surround is on the `gs` prefix: `gsa` = add, `gsd` = delete, `gsr` = replace.
-- mini.splitjoin takes `gS`, which is free now that flash lives on `<Leader>j`.
-- Native `s`/`S` are left alone (see flash.lua).

---@type LazySpec
return {
  "echasnovski/mini.nvim",
  version = false,
  config = function()
    -- mini.nvim bundles its own copy of every mini module, including mini.icons,
    -- which AstroNvim also installs standalone as `nvim-mini/mini.icons`. Both
    -- provide the `mini.icons` module, and this copy can win on the runtimepath.
    -- Whichever copy wins still has to have setup() called, or its highlight
    -- groups (MiniIconsAzure and friends) never get created and heirline errors
    -- out drawing the statusline. setup() sets the MiniIcons global, so guard on
    -- that rather than setting it up twice.
    if not _G.MiniIcons then require("mini.icons").setup() end

    require("mini.surround").setup {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
        suffix_last = "l",
        suffix_next = "n",
      },
    }

    local ai = require "mini.ai"
    ai.setup {
      n_lines = 500,
      custom_textobjects = {
        o = ai.gen_spec.treesitter { -- `ao` / `io` around a block, loop or conditional
          a = { "@block.outer", "@conditional.outer", "@loop.outer" },
          i = { "@block.inner", "@conditional.inner", "@loop.inner" },
        },
        f = ai.gen_spec.treesitter { a = "@function.outer", i = "@function.inner" },
        c = ai.gen_spec.treesitter { a = "@class.outer", i = "@class.inner" },
      },
    }

    local animate = require "mini.animate"
    animate.setup {
      -- snacks.scroll already animates scrolling; running both double-animates it
      scroll = { enable = false },
      cursor = { timing = animate.gen_timing.linear { duration = 80, unit = "total" } },
      resize = { timing = animate.gen_timing.linear { duration = 100, unit = "total" } },
      open = { timing = animate.gen_timing.linear { duration = 120, unit = "total" } },
      close = { timing = animate.gen_timing.linear { duration = 120, unit = "total" } },
    }

    -- Colour swatches for #rrggbb / #rgb, and loud keywords. The highlight groups
    -- are provided by mini.hipatterns itself (linked to the Diagnostic colours).
    local hipatterns = require "mini.hipatterns"
    hipatterns.setup {
      highlighters = {
        hex_color = hipatterns.gen_highlighter.hex_color(),
        fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
        hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
        todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
        note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
      },
    }

    -- `gS` splits a one-line call/table into multiple lines, or joins it back.
    require("mini.splitjoin").setup {
      mappings = { toggle = "gS" },
    }

    -- <M-h/j/k/l> moves the current line (or every selected line) around;
    -- <M-Left/Right/Down/Up> does the same in visual mode. Alt, not Ctrl, so it
    -- never fights smart-splits' <C-h/j/k/l>.
    require("mini.move").setup()

    -- <Leader>a + motion/textobject aligns on the next character, <Leader>A
    -- previews the result before applying it. Kept off native `ga` (char info).
    require("mini.align").setup {
      mappings = { start = "<Leader>a", start_with_preview = "<Leader>A" },
    }
  end,
}
