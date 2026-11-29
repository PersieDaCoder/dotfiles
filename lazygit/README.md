# Lazygit

`config.yml` is the full lazygit config, including the custom keybindings and
`gui.sidePanels` layout.

## Install

lazygit reads, in order:

- Linux: `~/.config/lazygit/config.yml` (or `$XDG_CONFIG_HOME/lazygit/config.yml`)
- macOS: `~/Library/Application Support/lazygit/config.yml`

```bash
# Linux
install -Dm644 config.yml ~/.config/lazygit/config.yml

# macOS
install -Dm644 config.yml "$HOME/Library/Application Support/lazygit/config.yml"
```

Also used from Neovim by snacks' `lazygit` integration
(`<leader>gg`, `<leader>gG`).
