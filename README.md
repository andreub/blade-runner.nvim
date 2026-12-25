# Blade Runner for Neovim, MacVim & Ghostty

A neon-noir colorscheme, in dark and light variants, for **Neovim**, **Vim 9**, **MacVim**, **Ghostty**, and **macOS Terminal.app** — companion to [Blade Runner for Zed](https://github.com/alibi85/blade-runner-zed), with an optional Ghostty GPU bloom shader for neon glow.

<table>
  <tr><th>Dark (<code>blade-runner</code>)</th><th>Light (<code>blade-runner-light</code>)</th></tr>
  <tr>
    <td><img src="https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-dark-ghostty-nvim.png" alt="Blade Runner dark in Neovim and Ghostty"></td>
    <td><img src="https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-light-ghostty-nvim.png" alt="Blade Runner Light in Neovim and Ghostty"></td>
  </tr>
</table>

> [!NOTE]
> **How the glow works:** The colorscheme provides the crisp neon-noir palette everywhere (Neovim, Vim 9, MacVim, Terminal.app, and any other terminal or Neovim GUI). Optional neon halation comes from Ghostty's GPU `custom-shader` on macOS and Linux — Neovim and Vim 9 (with this colorscheme), `tmux` (with truecolor passthrough), and CLIs using Ghostty's ANSI palette inherit the glow automatically. Other terminal editors (such as Kakoune or `emacs -nw`) do not have bundled themes here and only glow if configured to use the terminal's default background and ANSI colors.

## Previews

### Git Diff (`nvim -d` inside Ghostty)

**Dark**

![Blade Runner dark Git Diff](https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-dark-diff.png)

**Light**

![Blade Runner Light Git Diff](https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-light-diff.png)

### Without Glow (MacVim & Non-Ghostty Terminals)

_Exact same palette rendered without a GPU shader — representative of MacVim, macOS Terminal.app, Kitty, WezTerm, Alacritty, iTerm2, and Neovim GUIs (such as Neovide)._

**Dark** (MacVim)

![Blade Runner dark in MacVim](https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-macvim.png)

**Light** (Ghostty with the shaders off)

![Blade Runner Light without glow](https://raw.githubusercontent.com/andreub/blade-runner.nvim/assets/preview-light-no-glow.png)

## Installation

The recommended setup follows your system's light/dark setting: the dark theme (`blade-runner`) when the system is dark and the light theme (`blade-runner-light`) when it is light, in Neovim, Vim, MacVim and Ghostty. Each section below starts with that setup; dark-only and light-only setups follow it.

<details open>
<summary><strong>Neovim</strong> (<code>lazy.nvim</code>)</summary>

1. Create the plugins folder:

```bash
mkdir -p ~/.config/nvim/lua/plugins
```

2. Save this spec as `~/.config/nvim/lua/plugins/blade-runner.lua`. Each file in `lua/plugins/` returns one plugin spec; LazyVim and most lazy.nvim configs load that folder automatically. If you already have a lazy.nvim config, you are done: run `nvim`.

```lua
return {
  "andreub/blade-runner.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    follow_background = true, -- dark or light theme from 'background' (follows the system)
    rainbow_brackets = true,  -- Tree-sitter bracket colors
    sql_strings = true,       -- bold SQL keywords inside strings
    keyword_balance = true,   -- fewer pink keywords in JS/TS, PHP, C/C++ and C#
    transparent = false,      -- keep false if using Ghostty bloom shader (#141A28 check)
    terminal_colors = true,   -- set vim.g.terminal_color_0..15
    on_highlights = nil,      -- function(highlights, palette) end
  },
  config = function(_, opts)
    require("blade-runner").setup(opts)
    vim.cmd.colorscheme("blade-runner")
  end,
}
```

3. **No Neovim config yet?** Create `~/.config/nvim/init.lua`. It installs lazy.nvim on first start and loads every file in `lua/plugins/`. Create it only after step 2: with an empty `lua/plugins/`, Neovim stops with `No specs found for module "plugins"`.

```lua
-- ~/.config/nvim/init.lua
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

vim.opt.termguicolors = true
require("lazy").setup({ spec = { { import = "plugins" } } })
```

4. Run `nvim`: the first start installs lazy.nvim and the theme.

How the switch works: with `follow_background = true`, the theme loads the variant that matches Neovim's `'background'` option and swaps it whenever `'background'` changes. Neovim sets `'background'` from the terminal's background color at start, and the theme checks again each time the window regains focus. So the terminal must change its background with the system too: in Ghostty, use the setup below. To switch by hand: `:set background=light` or `:set background=dark`.

**Dark or light only:** set `follow_background = false` (the default) and pick the colorscheme: `vim.cmd.colorscheme("blade-runner")` or `vim.cmd.colorscheme("blade-runner-light")`.

Calling `setup()` is optional — `:colorscheme blade-runner` works out of the box with default options (dark only). See `:help blade-runner` for full documentation.

</details>

<details open>
<summary><strong>Ghostty</strong> (Themes + Optional GPU Bloom Shaders)</summary>

Copy both themes and the optional glow shaders into `~/.config/ghostty/` (from a repo checkout, or from `~/.local/share/nvim/lazy/blade-runner.nvim/` if already installed via `lazy.nvim`). The dark theme uses a two-pass neon bloom ([`blade-runner-bloom-h.glsl`](extras/ghostty/blade-runner-bloom-h.glsl) + [`blade-runner-bloom-v.glsl`](extras/ghostty/blade-runner-bloom-v.glsl)); the light theme uses a single-pass ink glow ([`blade-runner-light-bloom.glsl`](extras/ghostty/blade-runner-light-bloom.glsl)), where saturated syntax inks cast a soft tinted halo on the paper while the glyphs stay crisp.

```bash
mkdir -p ~/.config/ghostty/themes ~/.config/ghostty/shaders
cp extras/ghostty/blade-runner extras/ghostty/blade-runner-light ~/.config/ghostty/themes/
cp extras/ghostty/blade-runner-bloom-h.glsl extras/ghostty/blade-runner-bloom-v.glsl \
   extras/ghostty/blade-runner-light-bloom.glsl ~/.config/ghostty/shaders/
```

Add to `~/.config/ghostty/config` and reload Ghostty:

```ini
# Follow the system: light theme by day, dark theme at night
theme = light:blade-runner-light,dark:blade-runner

# Optional: neon glow for both themes (macOS & Linux)
# Remove or comment out these lines to return to the crisp palette
custom-shader = shaders/blade-runner-bloom-h.glsl
custom-shader = shaders/blade-runner-bloom-v.glsl
custom-shader = shaders/blade-runner-light-bloom.glsl
custom-shader-animation = false

# macOS only (window-colorspace = display-p3 is required for bloom activation):
font-thicken = true
window-colorspace = display-p3
```

**Dark or light only:** replace the `theme` line with `theme = blade-runner` or `theme = blade-runner-light`, and keep only that theme's shader lines (`-bloom-h` + `-bloom-v` for dark, `-light-bloom` for light).

- **Theme-scoped activation:** Each shader activates only when its own theme's background (`#141A28` dark, `#F3F1EC` light) is on screen and passes everything else through unchanged, so listing all three is safe and other Ghostty themes are unaffected. Requires an opaque background (`background-opacity = 1`) and, on macOS, `window-colorspace = display-p3` (Ghostty's default `srgb` remaps `#141A28` in Display P3).
- **Linux:** the shaders detect Ghostty's linear sRGB framebuffer (Linux, or macOS with `alpha-blending = linear`) from the canvas color.
- **Non-Retina (`1x`) displays:** Set `BLOOM_SCALE` to `0.5` at the top of each shader file for crisp halation on standard-DPI monitors.
- **`tmux` inside Ghostty:** Enable 24-bit truecolor passthrough (e.g. `set -ag terminal-features ",*:RGB"`) so the exact background and syntax hexes reach the shaders.

</details>

<details open>
<summary><strong>Vim 9 &amp; MacVim</strong></summary>

Install as a native Vim package so the colorscheme, Python syntax fix, and `:help` docs load automatically:

```bash
mkdir -p ~/.vim/pack/themes/start
git clone https://github.com/andreub/blade-runner.nvim.git ~/.vim/pack/themes/start/blade-runner.nvim
```

Add to `~/.vimrc` (or `~/.gvimrc` — see [`extras/vim/gvimrc.example`](extras/vim/gvimrc.example)):

```vim
syntax on
set termguicolors
let g:blade_runner_follow_background = 1  " dark or light theme from 'background'
colorscheme blade-runner
```

How the switch works: the theme loads the variant that matches `'background'` and swaps it whenever `'background'` changes. MacVim follows the macOS appearance live. Terminal Vim asks the terminal for its background color again when the window regains focus (inside tmux this needs `set -g focus-events on`). To switch by hand: `:set background=light` or `:set background=dark`.

**Dark or light only:** leave out the `g:blade_runner_follow_background` line and use `colorscheme blade-runner` or `colorscheme blade-runner-light`.

</details>

<details>
<summary><strong>About the Light Variant</strong> (<code>blade-runner-light</code>)</summary>

A daylight counterpart with the same syntax roles. Inks are deepened so every syntax color and terminal ANSI color (except the white slots 7 and 15) reaches WCAG AA (≥ 4.5:1) on the `#F3F1EC` background. As in the dark theme, the bright ANSI row reuses the syntax inks. It ships in the same repository as the dark theme, so there is nothing extra to install: the setups above already include it. In Lua it can also be loaded directly with `require("blade-runner").load("light")`.

</details>

<details>
<summary><strong>macOS Terminal.app</strong></summary>

Double-click [`extras/terminal-app/blade-runner.terminal`](extras/terminal-app/blade-runner.terminal) to import the profile into Terminal.app.

</details>

<details>
<summary><strong>More Terminals, Multiplexers &amp; CLI Tools</strong> (16 extras)</summary>

| Category | App | Config |
| --- | --- | --- |
| Terminal | Alacritty | [`extras/alacritty/blade-runner.toml`](extras/alacritty/blade-runner.toml) |
| Terminal | Kitty | [`extras/kitty/blade-runner.conf`](extras/kitty/blade-runner.conf) |
| Terminal | WezTerm | [`extras/wezterm/blade-runner.toml`](extras/wezterm/blade-runner.toml) |
| Terminal | Foot | [`extras/foot/blade-runner.ini`](extras/foot/blade-runner.ini) |
| Terminal | Warp | [`extras/warp/blade_runner.yaml`](extras/warp/blade_runner.yaml) |
| Terminal | Windows Terminal | [`extras/windows-terminal/blade-runner.json`](extras/windows-terminal/blade-runner.json) |
| Multiplexer | tmux | [`extras/tmux/blade-runner.tmux`](extras/tmux/blade-runner.tmux) |
| Multiplexer | Zellij | [`extras/zellij/blade-runner.kdl`](extras/zellij/blade-runner.kdl) |
| Multiplexer | herdr (dark + light) | [`extras/herdr/blade-runner.toml`](extras/herdr/blade-runner.toml) |
| Multiplexer | herdr desktop app (dark + light) | [`extras/herdr-app/themes/`](extras/herdr-app/themes) |
| CLI / TUI | bat | [`extras/bat/Blade Runner.tmTheme`](extras/bat/Blade%20Runner.tmTheme) |
| CLI / TUI | btop | [`extras/btop/blade-runner.theme`](extras/btop/blade-runner.theme) |
| CLI / TUI | delta | [`extras/delta/blade-runner.gitconfig`](extras/delta/blade-runner.gitconfig) |
| CLI / TUI | fzf | [`extras/fzf/blade-runner.sh`](extras/fzf/blade-runner.sh) |
| CLI / TUI | lazygit | [`extras/lazygit/blade-runner.yml`](extras/lazygit/blade-runner.yml) |
| Editor | Helix | [`extras/helix/blade-runner.toml`](extras/helix/blade-runner.toml) |

**herdr (terminal version):** herdr has no theme files, so the theme is a `[theme]` block for `~/.config/herdr/config.toml`. It follows the host terminal's appearance (`auto_switch`) and colors herdr's UI with the dark or light palette; `panel_bg` matches the Ghostty themes, so the bloom shaders keep working inside herdr. Replace any existing `[theme]` table, then reload:

```bash
cat extras/herdr/blade-runner.toml >> ~/.config/herdr/config.toml
herdr server reload-config
```

**herdr desktop app (herdr-app):** configured separately in `~/.config/herdr-app/`; it does not read the terminal version's `config.toml`. Copy both themes (they set the terminal colors, ANSI palette and panel colors) and pick them in `~/.config/herdr-app/settings.json` so the app follows the system's light/dark setting:

```bash
mkdir -p ~/.config/herdr-app/themes
cp extras/herdr-app/themes/blade-runner.json extras/herdr-app/themes/blade-runner-light.json ~/.config/herdr-app/themes/
```

```json
"theme": { "light": "blade-runner-light", "dark": "blade-runner" }
```

Add the `theme` line to the existing settings object; herdr-app applies it live. A layout that sets its own `theme`, or a choice made in the theme picker, takes precedence over `settings.json`. herdr-app draws its own terminals and does not run Ghostty's `custom-shader`, so there is no neon glow inside the app: you get the crisp palette, with the same colors as the Ghostty themes.

![Blade Runner companion terminals and multiplexers](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-extras-terminals.png)

![Blade Runner companion CLI tools and editors](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-extras-tools.png)

</details>

## Syntax Palette

### Dark (`blade-runner`)

`blade-runner-bloom-h.glsl` + `blade-runner-bloom-v.glsl` run a two-pass separable selective bloom: high-saturation syntax accents receive a soft neon halo for maximum readability, while variables, properties, strings, comments, and links stay crisp.

<!-- BEGIN GENERATED PALETTE -->
| Scope | No Glow / Glow | HEX |
| --- | :---: | --- |
| Background | <img src="assets/palette/background.svg" alt="Background #141A28" width="198" height="32"> | `#141A28` |
| Function / Method | <img src="assets/palette/function.svg" alt="render() no glow vs glow" width="198" height="32"> | `#72E7CC` |
| Keyword | <img src="assets/palette/keyword.svg" alt="return no glow vs glow" width="198" height="32"> | `#FF83A8` |
| Built-in Type | <img src="assets/palette/builtin.svg" alt="string no glow vs glow" width="198" height="32"> | `#FF876D` |
| Number | <img src="assets/palette/number.svg" alt="2019 no glow vs glow" width="198" height="32"> | `#FF5266` |
| Type / Interface | <img src="assets/palette/type.svg" alt="Tyrell no glow vs glow" width="198" height="32"> | `#FFD088` |
| String | <img src="assets/palette/string.svg" alt="SELECT string" width="198" height="32"> | `#FCEEA8` |
| Attribute / Constant | <img src="assets/palette/attribute.svg" alt="@inline no glow vs glow" width="198" height="32"> | `#FEF998` |
| Operator / Bracket | <img src="assets/palette/operator.svg" alt=":= { } no glow vs glow" width="198" height="32"> | `#55A2FF` |
| Property / Field | <img src="assets/palette/property.svg" alt=".nexus" width="198" height="32"> | `#AEE6FC` |
| Foreground / Var | <img src="assets/palette/foreground.svg" alt="deckard" width="198" height="32"> | `#E8EEF5` |
| Comment | <img src="assets/palette/comment.svg" alt="// note" width="198" height="32"> | `#606870` |
| Link Text | <img src="assets/palette/link-text.svg" alt="[docs]" width="198" height="32"> | `#FF6090` |
| Link URI | <img src="assets/palette/link-uri.svg" alt="zed.dev" width="198" height="32"> | `#20C8B0` |
<!-- END GENERATED PALETTE -->

### Light (`blade-runner-light`)

`blade-runner-light-bloom.glsl` runs a single-pass ink glow: saturated inks tint the paper around them, while the glyphs, plain text and comments stay crisp.

<!-- BEGIN GENERATED LIGHT PALETTE -->
| Scope | No Glow / Glow | HEX |
| --- | :---: | --- |
| Background | <img src="assets/palette/light/background.svg" alt="Background #F3F1EC" width="198" height="32"> | `#F3F1EC` |
| Function / Method | <img src="assets/palette/light/function.svg" alt="render() no glow vs glow" width="198" height="32"> | `#0A735F` |
| Keyword | <img src="assets/palette/light/keyword.svg" alt="return no glow vs glow" width="198" height="32"> | `#C4245F` |
| Built-in Type | <img src="assets/palette/light/builtin.svg" alt="string no glow vs glow" width="198" height="32"> | `#B23F1C` |
| Number | <img src="assets/palette/light/number.svg" alt="2019 no glow vs glow" width="198" height="32"> | `#C8103F` |
| Type / Interface | <img src="assets/palette/light/type.svg" alt="Tyrell no glow vs glow" width="198" height="32"> | `#8A5E14` |
| String | <img src="assets/palette/light/string.svg" alt="SELECT string" width="198" height="32"> | `#6B5A2E` |
| Attribute / Constant | <img src="assets/palette/light/attribute.svg" alt="@inline no glow vs glow" width="198" height="32"> | `#756C00` |
| Operator / Bracket | <img src="assets/palette/light/operator.svg" alt=":= { } no glow vs glow" width="198" height="32"> | `#1F5FB8` |
| Property / Field | <img src="assets/palette/light/property.svg" alt=".nexus" width="198" height="32"> | `#24698A` |
| Foreground / Var | <img src="assets/palette/light/foreground.svg" alt="deckard" width="198" height="32"> | `#1A2233` |
| Comment | <img src="assets/palette/light/comment.svg" alt="// note" width="198" height="32"> | `#6E7782` |
| Link Text | <img src="assets/palette/light/link-text.svg" alt="[docs]" width="198" height="32"> | `#C2185C` |
| Link URI | <img src="assets/palette/light/link-uri.svg" alt="zed.dev" width="198" height="32"> | `#067266` |
<!-- END GENERATED LIGHT PALETTE -->

&nbsp;

<p align="center">
  <img src="assets/footer.svg" alt="Blade Runner" width="600" height="68" /><br>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: light)" srcset="assets/badge-mit-light.png"><img src="assets/badge-mit.png" alt="License: MIT" width="98" height="26" /></picture></a>
</p>

<p align="center">
  <sub>Companion to <a href="https://github.com/alibi85/blade-runner-zed">Blade Runner for Zed</a><br>Blade Runner is based on the great <a href="https://github.com/AhmedAbdulrahman/aylin.vim">Aylin</a> theme</sub>
</p>
