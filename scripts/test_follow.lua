-- Tests for the follow_background option (Neovim).
-- Run from the repo root:
--   nvim --headless --clean -u NONE --cmd 'set rtp^=.' -l scripts/test_follow.lua

local br = require("blade-runner")
local follow = require("blade-runner.features.follow")
local dark_bg = require("blade-runner.palette").bg
local light_bg = require("blade-runner.light.palette").bg

local function eq(actual, expected, msg)
  assert(actual == expected, string.format("%s: expected %s, got %s", msg, vim.inspect(expected), vim.inspect(actual)))
end

local function normal_bg()
  return string.format("#%06X", vim.api.nvim_get_hl(0, { name = "Normal" }).bg)
end

local function group_autocmds()
  local ok, acs = pcall(vim.api.nvim_get_autocmds, { group = "BladeRunnerFollow" })
  return ok and #acs or 0
end

local function term_response(seq)
  vim.api.nvim_exec_autocmds("TermResponse", { group = "BladeRunnerFollow", data = { sequence = seq } })
end

-- 1. Follow off: behaviour unchanged.
vim.o.background = "light"
vim.cmd.colorscheme("blade-runner")
eq(vim.g.colors_name, "blade-runner", "off: colors_name")
eq(vim.o.background, "dark", "off: background")
eq(normal_bg(), dark_bg:upper(), "off: dark Normal bg")
eq(group_autocmds(), 0, "off: no follow autocmds")
vim.cmd.colorscheme("blade-runner-light")
eq(vim.g.colors_name, "blade-runner-light", "off: light colors_name")
eq(vim.o.background, "light", "off: light background")
eq(normal_bg(), light_bg:upper(), "off: light Normal bg")

-- 2. setup({ follow_background = true }): the variant follows 'background'.
br.setup({ follow_background = true })
eq(br.follow_enabled(), true, "follow_enabled via setup")
vim.o.background = "light"
vim.cmd.colorscheme("blade-runner")
eq(vim.g.colors_name, "blade-runner-light", "follow: dark request -> light")
eq(normal_bg(), light_bg:upper(), "follow: light Normal bg")
assert(group_autocmds() > 0, "follow: BladeRunnerFollow augroup has autocmds")
vim.o.background = "dark"
eq(vim.g.colors_name, "blade-runner", "follow: background=dark")
eq(normal_bg(), dark_bg:upper(), "follow: dark Normal bg")
vim.o.background = "light"
eq(vim.g.colors_name, "blade-runner-light", "follow: background=light")
eq(normal_bg(), light_bg:upper(), "follow: light Normal bg again")

-- 3. TermResponse (OSC 11 reply) drives 'background'.
term_response("\027]11;rgb:1414/1a1a/2828\027\\")
eq(vim.o.background, "dark", "osc dark: background")
eq(vim.g.colors_name, "blade-runner", "osc dark: colors_name")
eq(normal_bg(), dark_bg:upper(), "osc dark: Normal bg")
term_response("\027]11;rgb:f3f3/f1f1/ecec\027\\")
eq(vim.o.background, "light", "osc light: background")
eq(vim.g.colors_name, "blade-runner-light", "osc light: colors_name")
eq(normal_bg(), light_bg:upper(), "osc light: Normal bg")
term_response("garbage")
eq(vim.o.background, "light", "osc garbage leaves background alone")

-- 4. bg_from_osc.
eq(follow.bg_from_osc("\027]11;rgb:f3/f1/ec\007"), "light", "2-digit light")
eq(follow.bg_from_osc("\027]11;rgb:14/1a/28\027\\"), "dark", "2-digit dark")
eq(follow.bg_from_osc("\027]11;rgba:f3f3/f1f1/ecec/ffff\027\\"), "light", "rgba light")
eq(follow.bg_from_osc("\027]11;rgba:1414/1a1a/2828/ffff\027\\"), "dark", "rgba dark")
eq(follow.bg_from_osc("\027]11;rgb:f/f/f\027\\"), "light", "1-digit light")
eq(follow.bg_from_osc("garbage"), nil, "garbage")
eq(follow.bg_from_osc("\027]10;rgb:ffff/ffff/ffff\027\\"), nil, "OSC 10 is not OSC 11")
eq(follow.bg_from_osc(nil), nil, "nil")

-- 5. Follow through the global only (setup option off).
br.setup({})
eq(br.follow_enabled(), false, "follow off after setup({})")
vim.g.blade_runner_follow_background = 1
eq(br.follow_enabled(), true, "follow_enabled via global")
vim.o.background = "light"
vim.cmd.colorscheme("blade-runner")
eq(vim.g.colors_name, "blade-runner-light", "global: light")
vim.o.background = "dark"
eq(vim.g.colors_name, "blade-runner", "global: dark")
term_response("\027]11;rgb:f3f3/f1f1/ecec\027\\")
eq(vim.g.colors_name, "blade-runner-light", "global: osc light")
eq(normal_bg(), light_bg:upper(), "global: light Normal bg")
vim.g.blade_runner_follow_background = nil
vim.cmd.colorscheme("blade-runner")
eq(vim.g.colors_name, "blade-runner", "global unset: explicit dark again")
eq(group_autocmds(), 0, "global unset: follow autocmds removed")

-- 6. Leaving blade-runner removes the augroup.
br.setup({ follow_background = true })
vim.cmd.colorscheme("blade-runner")
assert(group_autocmds() > 0, "augroup present before leaving")
vim.cmd.colorscheme("habamax")
eq(group_autocmds(), 0, "augroup gone after colorscheme habamax")

print("follow (nvim): OK")
