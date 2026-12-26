-- Make `:TSInstall` / `:TSUpdate` work when the platform has no usable C compiler.
--
-- nvim-treesitter `main` builds parsers through the tree-sitter CLI, which uses
-- Rust's `cc` crate. On Windows that crate expects `cl.exe`, and this machine has
-- no usable MSVC (Build Tools are installed but the Windows SDK component is
-- missing, so there are no headers). On NixOS there is usually no system cc on
-- PATH unless one is explicitly installed. zig is available on both platforms,
-- but cannot be pointed at CC directly -- the cc crate treats CC as a single
-- executable, so `CC="zig cc"` runs `zig -O2 ...` and fails.
--
-- `scripts/zig-cl.c` is a tiny shim that accepts what the cc crate emits and
-- re-invokes `zig cc`. Setting CC to it is enough for parser installs to work
-- normally, including AstroNvim's automatic install-on-demand. On Unix it is
-- only used as a fallback when no system C compiler is available.
--
-- The shim is built on first use into stdpath("data")/bin and cached there.

local is_windows = vim.fn.has "win32" == 1

local function find_zig()
  local exe = vim.fn.exepath "zig"
  if exe ~= "" then return exe end
  if is_windows then
    local fallback = "C:/Users/Ahri/Software/Ziglang/zig.exe"
    if vim.uv.fs_stat(fallback) then return fallback end
  end
  return nil
end

local function has_system_cc()
  for _, cc in ipairs { "cc", "gcc", "clang" } do
    if vim.fn.executable(cc) == 1 then return true end
  end
  return false
end

---@return string|nil path to the shim, or nil if it could not be produced
local function ensure_shim(zig)
  local bin = vim.fs.joinpath(vim.fn.stdpath "data", "bin")
  local shim = vim.fs.joinpath(bin, is_windows and "zig-cl.exe" or "zig-cl")
  if vim.uv.fs_stat(shim) then return shim end

  local src = vim.fs.joinpath(vim.fn.stdpath "config", "scripts", "zig-cl.c")
  if not vim.uv.fs_stat(src) then return nil end

  vim.fn.mkdir(bin, "p")
  local res = vim.system({ zig, "cc", "-O2", "-o", shim, src }, { text = true }):wait()
  if res.code ~= 0 or not vim.uv.fs_stat(shim) then
    vim.notify("zig-cl: build failed\n" .. (res.stderr or ""), vim.log.levels.ERROR)
    return nil
  end

  if is_windows then
    -- zig drops a .pdb and .lib next to the binary; harmless here, but tidy up
    for _, ext in ipairs { ".pdb", ".lib" } do
      pcall(vim.fn.delete, (shim:gsub("%.exe$", ext)))
    end
  end
  vim.notify("zig-cl: built parser compiler shim", vim.log.levels.INFO)
  return shim
end

---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  optional = true,
  init = function()
    -- On Unix, only fall back to zig when there is no working system compiler.
    if not is_windows and has_system_cc() then return end
    local zig = find_zig()
    if not zig then
      vim.notify("zig not found; :TSInstall will fail (no C compiler)", vim.log.levels.WARN)
      return
    end

    local ok, shim = pcall(ensure_shim, zig)
    if not ok or not shim then return end

    -- the shim shells out to zig, and zig is not necessarily on PATH
    vim.env.ZIG_EXE = zig
    vim.env.CC = shim
  end,
}
