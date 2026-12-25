-- Tests for keyword_balance and search / menu selection contrast in both variants (Neovim).
-- Run from the repo root:
--   nvim --headless --clean -u NONE --cmd 'set rtp^=.' -l scripts/test_keyword_balance.lua

local br = require("blade-runner")
local palettes = {
  ["blade-runner"] = require("blade-runner.palette"),
  ["blade-runner-light"] = require("blade-runner.light.palette"),
}

local function marks(buf)
  local ns = vim.api.nvim_get_namespaces().blade_runner_keyword_balance
  local out = {}
  for _, m in ipairs(ns and vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, { details = true }) or {}) do
    local word = vim.api.nvim_buf_get_text(buf, m[2], m[3], m[4].end_row, m[4].end_col, {})[1]
    out[word] = m[4].hl_group
  end
  return out
end

local function open(ft, lines)
  vim.cmd("enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.filetype = ft
  return vim.api.nvim_get_current_buf()
end

local function eq(actual, expected, msg)
  assert(actual == expected, string.format("%s: expected %s, got %s", msg, vim.inspect(expected), vim.inspect(actual)))
end

local function luminance(rgb)
  local function ch(shift)
    local c = math.floor(rgb / shift) % 256 / 255
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * ch(65536) + 0.7152 * ch(256) + 0.0722 * ch(1)
end

local function contrast(a, b)
  local la, lb = luminance(a), luminance(b)
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

vim.cmd("syntax on")

for _, name in ipairs({ "blade-runner", "blade-runner-light", "blade-runner" }) do
  local c = palettes[name]
  vim.cmd.colorscheme(name)

  -- Regex syntax path: force pink on a group so the feature has something to re-balance.
  local buf = open("cs", { "x" })
  vim.cmd("syntax clear | syntax keyword TestPink static return | syntax keyword TestPlain const")
  vim.api.nvim_set_hl(0, "TestPink", { fg = c.pink })
  vim.api.nvim_set_hl(0, "TestPlain", { fg = c.fg })
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "static const return" })
  require("blade-runner.features.keyword_balance").enable()
  local m = marks(buf)
  eq(m.static, "BladeRunnerModifier", name .. " regex: static")
  eq(m.const, nil, name .. " regex: non-pink const untouched")
  eq(m["return"], nil, name .. " regex: return stays pink")

  -- Tree-sitter path (the C parser and queries ship with Neovim).
  buf = open("c", { "static int f(void) { return 0; }" })
  vim.treesitter.start(buf, "c")
  vim.api.nvim_set_hl(0, "@keyword.modifier", { fg = c.pink })
  vim.api.nvim_set_hl(0, "@type.builtin", { fg = c.pink })
  require("blade-runner.features.keyword_balance").enable()
  m = marks(buf)
  eq(m.static, "BladeRunnerModifier", name .. " treesitter: static")
  eq(m.int, "BladeRunnerPrimitive", name .. " treesitter: int")
  eq(m["return"], nil, name .. " treesitter: return stays pink")

  for _, group in ipairs({
    "Search", "CurSearch", "IncSearch",
    "PmenuSel", "PmenuExtraSel", "WildMenu", "BlinkCmpMenuSelection", "LazyButtonActive",
  }) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    local ratio = contrast(hl.fg, hl.bg)
    assert(ratio >= 4.5, string.format("%s %s contrast %.2f < 4.5", name, group, ratio))
  end
end

-- Switching away clears the marks; the option disables the feature.
local buf = vim.api.nvim_get_current_buf()
assert(next(marks(buf)), "marks present before switching away")
vim.cmd.colorscheme("habamax")
eq(next(marks(buf)), nil, "switch-away clears marks")
br.setup({ keyword_balance = false })
vim.cmd.colorscheme("blade-runner-light")
eq(next(marks(buf)), nil, "keyword_balance = false")

print("keyword_balance: OK")
