# Neovim

A hand-written Neovim config on Neovim's own package manager (`vim.pack`, Neovim
0.12+). No LazyVim, no lazy.nvim: plugins are declared in
[`lua/config/pack.lua`](lua/config/pack.lua) and pinned in
[`nvim-pack-lock.json`](nvim-pack-lock.json).

## Layout

| Path | What it does |
|---|---|
| `init.lua` | leader keys, disabled builtin plugins, `mason/bin` on `PATH`, module order |
| `lua/config/options.lua` | editor options, diagnostics, statusline, SSH-aware tuning |
| `lua/config/pack.lua` | plugin specs, lazy `packadd`, snacks picker setup, `:Yazi`, `:Dotnet`, `:Mason`, `:Tuxedo` |
| `lua/config/lsp.lua` | `vim.lsp.config` for lua_ls, vtsls, biome, basedpyright, ruff, omnisharp |
| `lua/config/format.lua` | conform.nvim on `BufWritePre`, biome/prettier detection |
| `lua/config/keymaps.lua` | the main keymap set |
| `lua/config/keymaps_lv.lua` | LazyVim-flavored keymaps kept out of habit |
| `lua/config/autocmds.lua` | yank highlight, buffer marks, transparency, large-file guard |
| `lua/config/glow.lua` | `:Glow` / `<leader>mp` markdown preview via the `glow` CLI |
| `lua/txpick.lua` | picker used from tmux popups by `bin/tx-pick` |
| `bin/tx-pick` | `tx-pick [files\|grep]` — types picked paths into the tmux pane, or copies them |
| `glow-style.json` | glow style used by `:Glow` (a copy of the `readable-ember` theme) |

## Install

```bash
git clone https://github.com/PersieDaCoder/dotfiles.git ~/dotfiles
rm -rf ~/.config/nvim
cp -r ~/dotfiles/nvim ~/.config/nvim
install -Dm755 ~/dotfiles/nvim/bin/tx-pick ~/.local/bin/tx-pick
```

Start `nvim`; `vim.pack` downloads the plugins on first launch.

## External tools

The config calls these, but does not install them. Anything missing degrades to a
message rather than an error:

| Tool | Used by |
|---|---|
| `lua-language-server`, `vtsls`, `biome`, `basedpyright`, `ruff`, `OmniSharp` | LSP |
| `stylua`, `shfmt`, `prettier` (+ `biome`) | conform |
| `tree-sitter` | nvim-treesitter parser builds |
| `yazi` | `<leader>-`, `<leader>cw`, `<C-Up>` |
| `lazygit` | `<leader>gg`, `<leader>gG` |
| `glow` | `:Glow`, `<leader>mp` |
| `rg`, `fd` | snacks pickers |
| `dotnet` | `:Dotnet`, easy-dotnet |

Most of them are Mason packages. `:Mason` opens the UI; install the ones you need
per machine. `~/.local/share/nvim/mason/bin` is already on `PATH` from `init.lua`.

## Notes

- Colors are catppuccin mocha with a transparent background; the background
  groups are also cleared on `ColorScheme` so the terminal/Hyprland backdrop
  shows through.
- On a terminal over SSH the config turns off cursorline, relative numbers,
  virtual-text diagnostics and slows `updatetime`.
- `<leader>gm` and the `<leader>t*` playwright maps point at the macOS author's
  project paths; they are harmless elsewhere but will not resolve.
- `glow-style.json` started as a symlink into `~/Library/Preferences/glow/`; it
  is committed as a real file so both machines get the same style.

## License

`LICENSE` (MIT) comes from the LazyVim starter this config grew out of;
`keymaps_lv.lua` is derived from LazyVim.
