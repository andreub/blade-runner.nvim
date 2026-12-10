-- Follow the system light/dark setting: keep 'background' in sync with the
-- terminal background colour (OSC 11) so the matching variant is loaded.
local M = {}

local GROUP = "BladeRunnerFollow"

--- Parse an OSC 11 reply and return "dark" / "light", or nil if unrecognised.
function M.bg_from_osc(seq)
  if type(seq) ~= "string" then
    return nil
  end
  local r, g, b = seq:match("^\027%]11;rgba?:(%x+)/(%x+)/(%x+)")
  if not r then
    return nil
  end
  local function comp(h)
    return tonumber(h, 16) / (16 ^ #h - 1)
  end
  local lum = 0.299 * comp(r) + 0.587 * comp(g) + 0.114 * comp(b)
  return lum < 0.5 and "dark" or "light"
end

function M.enable()
  local group = vim.api.nvim_create_augroup(GROUP, { clear = true })

  vim.api.nvim_create_autocmd("TermResponse", {
    group = group,
    nested = true,
    callback = function(ev)
      local seq = ev.data and ev.data.sequence or vim.v.termresponse
      local bg = M.bg_from_osc(seq)
      if bg and vim.o.background ~= bg then
        vim.o.background = bg
      end
    end,
  })

  vim.api.nvim_create_autocmd("FocusGained", {
    group = group,
    callback = function()
      if #vim.api.nvim_list_uis() == 0 then
        return
      end
      local query = "\027]11;?\027\\"
      pcall(function()
        if vim.api.nvim_ui_send then
          vim.api.nvim_ui_send(query)
        else
          io.stdout:write(query)
        end
      end)
    end,
  })
end

function M.disable()
  pcall(vim.api.nvim_del_augroup_by_name, GROUP)
end

return M
