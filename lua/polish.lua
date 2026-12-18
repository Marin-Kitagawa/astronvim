-- Runs last in the setup process. Plain Lua for anything that does not belong
-- in a plugin spec: small option tweaks and custom filetypes.

-- Keep a little context visible around the cursor when scrolling or jumping.
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Set up custom filetypes
vim.filetype.add {
  extension = {
    foo = "fooscript",
  },
  filename = {
    ["Foofile"] = "fooscript",
  },
  pattern = {
    ["~/%.config/foo/.*"] = "fooscript",
  },
}
