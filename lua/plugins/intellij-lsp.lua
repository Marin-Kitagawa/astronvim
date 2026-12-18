-- intellij-lsp.nvim -- JetBrains' IntelliJ Language Server for Java and Kotlin:
-- indexing, navigation, diagnostics, completion, quick fixes/refactorings,
-- type/call hierarchy, formatting, file templates, run/debug and git.
--
-- Loaded at startup on purpose (no `ft`/`event`): when `nvim` is started inside
-- a Maven/Gradle/Bazel/JPS project the import has to begin from the build file
-- before any source buffer exists. Sessions outside such projects start no
-- server. The first launch asks for region, EULA and telemetry consent, then
-- licensing (`:IntellijLspLicense`, 30-day trial or JetBrains account).
--
-- Keys are namespaced under `<Leader>I` ("IntelliJ") because the plugin's
-- default `<Leader>` maps collide with this config: `<Leader>rr` (grug-far),
-- `<Leader>w` (save), `<Leader>c` (close buffer), `<Leader>b` (buffers),
-- `<Leader>tu` (toggleterm) and `<Leader>d*` (AstroNvim DAP). The full map:
--   <Leader>Irr run main          <Leader>Ird debug main
--   <Leader>Irl run code lens     <Leader>Irt run test (method/class)
--   <Leader>IrT rerun last test   <Leader>Idt debug test
--   <Leader>Ib / IB  breakpoint / conditional breakpoint
--   <Leader>Idc continue          <Leader>Idn / Idi / Ido step over/into/out
--   <Leader>Idq stop session      <Leader>Ide evaluate / <Leader>Idw watch
--   <Leader>Idv debug panel       <Leader>Its / Itu type hierarchy
--   <Leader>Ici / Ico call hierarchy (incoming/outgoing)
--   <Leader>Iws workspace symbols
-- Plus buffer-local `grr` (live-preview references), `gra` (IntelliJ quick
-- fixes), `K`/`CTRL-]` and the code lenses. Commands: `:IntellijLspFormat`,
-- `:IntellijLspOutput`, `:IntellijLspRename`, `:IntellijGitStatus`, ...

---@type LazySpec
return {
  {
    "JetBrains/intellij-lsp.nvim",
    lazy = false, -- required: eager import starts from the build file at startup
    dependencies = { "mfussenegger/nvim-dap" }, -- run, test and debug support
    opts = {
      -- Project -------------------------------------------------------------
      -- JDK used for projects that do not configure their own. `java` on PATH
      -- is 27 here; the installed JDK 21 LTS is the safer analysis SDK.
      default_sdk = vim.fn.expand "~/.jdks/jdk-21",
      -- build_tool = nil, -- auto-detect maven / gradle / bazel / jps ("" skips import)

      -- Completion ----------------------------------------------------------
      -- blink.cmp owns completion; its default `lsp` source queries this client
      -- directly (including IntelliJ's ranking and the plugin's response fixes).
      -- Turn off the plugin's built-in `vim.lsp.completion` triggers, <CR> map
      -- and completeopt changes so the native popup never fights blink's menu.
      autotrigger = false,
      word_triggers = false,
      completeopt = false,
      enter_accepts_completion = false,

      -- Editor features ----------------------------------------------------
      references = true, -- `grr`: reference list with live preview
      inlay_hints = true, -- parameter and type hints (server defaults: all on except call chains)
      folding = true, -- IntelliJ folding ranges in Java/Kotlin windows
      document_highlight = true, -- highlight identifier occurrences under the cursor
      signature_help = true, -- parameter popup on `(` / `,` (blink signature is off)
      format_on_save = false, -- AstroLSP autoformat + conform already format on save; use `:IntellijLspFormat` by hand
      file_templates = true, -- IntelliJ file templates for new empty .java/.kt files
      intellij_extensions = true, -- lazy quick fixes, variant chooser, clipboard, conflicts
      decompiler = true, -- open jar:/jrt: URIs as decompiled source
      rename_files = true, -- enable `:IntellijLspRename {path}` (updates references first)
      colorscheme = false, -- keep AstroTheme instead of bundled islands-dark
      nowrap = false, -- AstroNvim already sets wrap=false

      -- Messages ------------------------------------------------------------
      progress = "auto", -- noice already renders LSP progress; plugin steps aside
      build_output = "on_failure", -- open the build output panel when import fails
      single_key_select = true, -- answer numbered prompts with a bare digit

      -- Git, run, debug -----------------------------------------------------
      git = true, -- :IntellijGitStatus / Diff / Log / Branches (any filetype)
      run = true, -- <Leader>Irr, <Leader>Irl, Run/Debug lenses (nvim-dap)
      test = true, -- <Leader>Irt / <Leader>Idt / <Leader>IrT, Run/Debug Test lenses
      debug = true, -- breakpoints, stepping, evaluate, watches, debug panel

      -- Keys ----------------------------------------------------------------
      keymaps = { prefix = "<leader>I" },
    },
    specs = {
      -- Show the `<Leader>I` group in which-key with a descriptive name.
      {
        "AstroNvim/astrocore",
        optional = true,
        opts = function(_, opts)
          opts.mappings = opts.mappings or {}
          opts.mappings.n = opts.mappings.n or {}
          opts.mappings.n["<Leader>I"] = { desc = " IntelliJ LSP" }
        end,
      },
      -- AstroLSP formats through `vim.lsp.buf.format` on save and `<Leader>lf`
      -- with a 1000 ms timeout; the IntelliJ formatter can exceed that on a
      -- cold index. Give LSP formatting enough time.
      {
        "AstroNvim/astrolsp",
        optional = true,
        opts = { formatting = { timeout_ms = 5000 } },
      },
    },
  },
}
