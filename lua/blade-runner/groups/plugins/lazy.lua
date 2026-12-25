local M = {}

function M.get(c)
  return {
    LazyButton = { fg = c.fg, bg = c.bg_elevated },
    LazyButtonActive = { fg = c.selection_fg, bg = c.selection_solid },
    LazyH1 = { fg = c.bg, bg = c.teal, bold = true },
  }
end

return M
