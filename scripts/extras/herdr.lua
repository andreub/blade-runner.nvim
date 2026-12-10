-- Generate the herdr theme (extras/herdr/blade-runner.toml) from both palettes.
-- herdr has no theme files: colours are overrides in ~/.config/herdr/config.toml on top of a
-- built-in base theme (https://herdr.dev/docs/config-reference/, herdr 0.9.5). The snippet
-- uses [theme.custom.dark] / [theme.custom.light] so one config follows the host terminal's
-- appearance; the base themes are catppuccin / catppuccin-latte because herdr's colour
-- tokens use Catppuccin role names (surface0, overlay1, mauve, peach...).
-- Called from scripts/build.lua: dofile(...).build(palette, palette_light, write_file)

local M = {}

-- herdr token -> palette key. Same mapping for both variants.
M.TOKENS = {
  { "accent", "teal" },
  { "panel_bg", "bg" },
  { "sidebar_bg", "bg_dark" },
  { "active_row_bg", "bg_highlight" },
  { "selection_bg", "selection" },
  { "surface0", "bg_elevated" },
  { "surface1", "border" },
  { "surface_dim", "bg_dark" },
  { "overlay0", "gutter" },
  { "overlay1", "fg_dim" },
  { "text", "fg" },
  { "subtext0", "fg_muted" },
  { "mauve", "pink" },
  { "green", "accent" },
  { "yellow", "yellow" },
  { "red", "red" },
  { "blue", "blue" },
  { "teal", "teal" },
  { "peach", "coral" },
}

local function section(lines, name, p)
  lines[#lines + 1] = "[theme.custom." .. name .. "]"
  for _, t in ipairs(M.TOKENS) do
    local hex = p[t[2]]
    assert(type(hex) == "string" and hex:match("^#%x%x%x%x%x%x$"), "herdr: palette." .. t[2] .. " missing")
    lines[#lines + 1] = string.format('%-13s = "%s"  # %s', t[1], hex, t[2])
  end
end

function M.build(palette, palette_light, write_file)
  local lines = {
    "# Blade Runner for herdr (dark + light)",
    "# Generated from lua/blade-runner/palette.lua and lua/blade-runner/light/palette.lua",
    "# by scripts/build.lua — do not edit by hand.",
    "#",
    "# Paste into ~/.config/herdr/config.toml (replacing any existing [theme] table), then run",
    "# `herdr server reload-config`. herdr follows the host terminal's light/dark appearance;",
    "# for dark only, set auto_switch = false and delete [theme.custom.light].",
    "",
    "[theme]",
    'name = "catppuccin"',
    "auto_switch = true",
    'dark_name = "catppuccin"',
    'light_name = "catppuccin-latte"',
    "",
  }
  section(lines, "dark", palette)
  lines[#lines + 1] = ""
  section(lines, "light", palette_light)
  write_file("extras/herdr/blade-runner.toml", table.concat(lines, "\n") .. "\n")
end

return M
