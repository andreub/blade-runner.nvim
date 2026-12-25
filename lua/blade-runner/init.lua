local config = require("blade-runner.config")
local util = require("blade-runner.util")

local M = {}

local lifecycle_group = vim.api.nvim_create_augroup("BladeRunnerLifecycle", { clear = true })

local FEATURE_MODULES = {
  { key = "rainbow_brackets", mod = "blade-runner.features.rainbow" },
  { key = "sql_strings", mod = "blade-runner.features.sql_strings" },
  { key = "keyword_balance", mod = "blade-runner.features.keyword_balance" },
}

function M.setup(opts)
  config.setup(opts)
end

local VARIANTS = {
  dark = { name = "blade-runner", background = "dark", palette = "blade-runner.palette" },
  light = { name = "blade-runner-light", background = "light", palette = "blade-runner.light.palette" },
}

local function is_ours(name)
  return name == VARIANTS.dark.name or name == VARIANTS.light.name
end

--- True when the variant should follow 'background' (setup option or global).
function M.follow_enabled()
  return config.options.follow_background == true or vim.g.blade_runner_follow_background == 1
end

--- Load the colorscheme. `variant` is "dark" (default) or "light".
--- With follow_background enabled, `variant` is ignored in favour of 'background'.
function M.load(variant)
  if M.follow_enabled() then
    variant = (vim.o.background == "light") and "light" or "dark"
  end
  local v = VARIANTS[variant or "dark"]
  if not v then
    error("blade-runner: unknown variant " .. tostring(variant))
  end

  if vim.g.colors_name then
    vim.cmd("hi clear")
  end
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = v.background
  vim.g.colors_name = v.name

  local palette = require(v.palette)
  local groups = require("blade-runner.groups").build(palette, config.options)

  for name, spec in pairs(groups) do
    if not spec.link then
      if spec.fg and not spec.ctermfg then
        spec.ctermfg = util.hex_to_cterm(spec.fg)
      elseif spec.sp and not spec.ctermfg then
        spec.ctermfg = util.hex_to_cterm(spec.sp)
      end
      if spec.bg and not spec.ctermbg then
        spec.ctermbg = util.hex_to_cterm(spec.bg)
      end
      if spec.undercurl and not spec.cterm then
        spec.cterm = { underline = true }
      end
    end
    vim.api.nvim_set_hl(0, name, spec)
  end

  if config.options.terminal_colors then
    for i = 0, 15 do
      vim.g["terminal_color_" .. i] = palette.ansi[i]
    end
  end

  for _, feat in ipairs(FEATURE_MODULES) do
    if config.options[feat.key] then
      require(feat.mod).enable()
    elseif package.loaded[feat.mod] then
      package.loaded[feat.mod].disable()
    end
  end

  local follow = require("blade-runner.features.follow")
  if M.follow_enabled() then
    follow.enable()
  else
    follow.disable()
  end

  vim.api.nvim_clear_autocmds({ group = lifecycle_group })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = lifecycle_group,
    callback = function()
      if not is_ours(vim.g.colors_name) then
        for _, feat in ipairs(FEATURE_MODULES) do
          if package.loaded[feat.mod] then
            package.loaded[feat.mod].disable()
          end
        end
        follow.disable()
        vim.api.nvim_clear_autocmds({ group = lifecycle_group })
      end
    end,
  })
end

return M
