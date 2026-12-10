-- Generate the herdr desktop app themes (extras/herdr-app/themes/*.json) from both palettes.
-- Format from herdr-app's defaults/AGENTS.md: themes/<name>.json is
--   { "background", "foreground", "selection", "cursor"?, "ansi": [16], "colors"?: {...} }
-- with every colour "#rrggbb"; `colors` overrides the panel colours herdr-app derives.
-- The desktop app is separate from the herdr TUI (scripts/extras/herdr.lua): it does not
-- read ~/.config/herdr/config.toml.
-- Called from scripts/build.lua: dofile(...).build(palette, palette_light, write_file)

local M = {}

-- herdr-app panel colour -> palette key (same mapping for both variants).
M.COLORS = {
  { "canvas", "bg_dark" },           -- behind cards
  { "chrome", "bg_elevated" },       -- sidebars, bars
  { "surface", "bg" },
  { "popover", "bg_elevated" },
  { "raised", "bg_highlight" },
  { "hover", "indent" },
  { "selected", "selection" },
  { "border", "border" },
  { "input", "gutter" },             -- a stronger border
  { "foreground", "fg" },
  { "muted", "fg_muted" },
  { "dim", "fg_dim" },
  { "accent", "teal" },
  { "accent_foreground", "bg" },
  { "solid", "teal" },
  { "solid_foreground", "bg" },
  { "working", "blue" },
  { "blocked", "gold" },
  { "done", "teal" },
  { "idle", "fg_dim" },
  { "unknown", "fg_dim" },
}

local function hex(p, key)
  local v = p[key]
  assert(type(v) == "string" and v:match("^#%x%x%x%x%x%x$"), "herdr-app: palette." .. key .. " missing")
  return '"' .. v:lower() .. '"'
end

local function theme_json(p)
  local out = {
    "{",
    '  "background": ' .. hex(p, "bg") .. ",",
    '  "foreground": ' .. hex(p, "fg") .. ",",
    '  "selection": ' .. hex(p, "selection") .. ",",
    '  "cursor": ' .. hex(p, "cursor") .. ",",
    '  "ansi": [',
  }
  for i = 0, 15 do
    out[#out + 1] = "    " .. hex(p.ansi, i) .. (i < 15 and "," or "")
  end
  out[#out + 1] = "  ],"
  out[#out + 1] = '  "colors": {'
  for i, c in ipairs(M.COLORS) do
    out[#out + 1] = '    "' .. c[1] .. '": ' .. hex(p, c[2]) .. (i < #M.COLORS and "," or "")
  end
  out[#out + 1] = "  }"
  out[#out + 1] = "}"
  return table.concat(out, "\n") .. "\n"
end

function M.build(palette, palette_light, write_file)
  write_file("extras/herdr-app/themes/blade-runner.json", theme_json(palette))
  write_file("extras/herdr-app/themes/blade-runner-light.json", theme_json(palette_light))
end

return M
