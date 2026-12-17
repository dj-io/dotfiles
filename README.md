# dotfiles

My editor and terminal config for macOS.

| Folder | What | Lives at |
|---|---|---|
| [`nvim/`](nvim) | Neovim, built on [LazyVim](https://lazyvim.github.io) | `~/.config/nvim` (symlink) |
| [`rex/`](rex) | Rex terminal key bindings | `~/.config/rex/init.lua` (symlink) |
| [`ghostty/`](ghostty) | Ghostty terminal | `~/.config/ghostty/config` |
| [`vscode/`](vscode) | VS Code / Cursor settings | `~/Library/Application Support/{Code,Cursor}/User/settings.json` |

---

## Neovim

LazyVim with the tokyonight theme, nvim-cmp completion, a project picker, and
language support (LSP, formatting, linting, syntax highlighting) for
**Zig, C/C++, Go, TypeScript/JavaScript, Python and JSON**.

### Install (one command)

```sh
curl -fsSL https://raw.githubusercontent.com/dj-io/dotfiles/main/install.sh | bash
```

Or from a clone:

```sh
git clone https://github.com/dj-io/dotfiles.git ~/Developer/dj-labs/engineering/dotfiles
~/Developer/dj-labs/engineering/dotfiles/install.sh
```

The first run takes a few minutes (it downloads plugins and language servers).
It's safe to re-run at any time; it only installs what's missing.

**Then set your terminal font to `JetBrainsMono Nerd Font Mono`**, otherwise icons
show up as boxes. In Ghostty: `font-family = JetBrainsMono Nerd Font Mono`.

#### What `install.sh` does

1. Clones this repo (when run via `curl`) to `~/Developer/dj-labs/engineering/dotfiles`,
   or pulls the latest if it's already there.
2. Installs Homebrew if missing, then:
   - `neovim git ripgrep fd lazygit tree-sitter-cli`
   - `node python go zig`, **only if you don't already have them** (so an
     nvm / go.dev / existing install is left alone)
   - the JetBrains Mono Nerd Font
3. Symlinks `~/.config/nvim` → `nvim/` in this repo. An existing
   `~/.config/nvim` is moved to `~/.config/nvim.bak.<timestamp>` first.
4. Installs plugins at the exact versions in `nvim/lazy-lock.json`.
5. Installs every language server, formatter, linter and treesitter parser
   the config uses (via [`scripts/nvim-bootstrap.lua`](scripts/nvim-bootstrap.lua)),
   and waits for them to finish.

Options:

| Variable | Effect |
|---|---|
| `DOTFILES_DIR=/some/path` | clone somewhere else |
| `SKIP_BREW=1` | skip step 2 (just link the config and install plugins) |

```sh
curl -fsSL https://raw.githubusercontent.com/dj-io/dotfiles/main/install.sh | SKIP_BREW=1 bash
```

#### Manual install

If you'd rather do it by hand:

```sh
brew install neovim git ripgrep fd lazygit tree-sitter-cli node python go zig
brew install --cask font-jetbrains-mono-nerd-font

git clone https://github.com/dj-io/dotfiles.git ~/Developer/dj-labs/engineering/dotfiles
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null   # back up any existing config
ln -s ~/Developer/dj-labs/engineering/dotfiles/nvim ~/.config/nvim

nvim   # plugins install on first launch; language servers install in the background
```

Check on things with `:Lazy` (plugins), `:Mason` (language servers/tools) and
`:checkhealth`.

### Where things are

```
nvim/
├── init.lua                  # entry point (loads lua/config/lazy.lua)
├── lazy-lock.json            # pinned plugin versions, commit this
└── lua/
    ├── config/
    │   ├── lazy.lua          # LazyVim + language extras  ← add/remove languages here
    │   ├── options.lua       # vim options (nvim-cmp is selected here)
    │   ├── keymaps.lua       # your own keymaps
    │   └── autocmds.lua      # your own autocommands
    └── plugins/
        └── diagnostics.lua   # "■" inline messages, ✗ ! i » gutter signs
```

Because `~/.config/nvim` is a symlink into this repo, any change you make to
the config is a change to the repo; just commit it.

### Everyday use

`<space>` is the leader key. Press it and wait to see every shortcut.

| Keys | Action |
|---|---|
| `nvim` (in a project folder) | open the project |
| `:w` / `Ctrl+s` | save (files are auto-formatted on save) |
| `:q` / `:wq` / `:q!` | quit / save + quit / quit without saving |
| `<space><space>` or `<space>ff` | find files |
| `<space>/` | grep across the project |
| `<space>fp` | switch project |
| `<space>fr` | recent files |
| `<space>e` | file tree |
| `<space>gg` | lazygit |
| `gd` / `gr` | go to definition / list references |
| `K` | hover docs |
| `]d` / `[d` | next / previous error or warning |
| `<space>cd` | show the full diagnostic message |
| `<space>xx` | list all diagnostics |
| `<space>uf` | toggle format-on-save |
| `<space>qs` | restore last session for this folder |

### Updating

- **Plugins:** `:Lazy sync`, then commit the updated `nvim/lazy-lock.json`.
- **Language servers / tools:** `:Mason`, press `U` to update all.
- **Another machine:** `git pull` in this repo, then `:Lazy restore` in Neovim
  (or just re-run `install.sh`).

### Adding a language

Run `:LazyExtras`, put the cursor on e.g. `lang.rust` and press `x`, or add an
import to `nvim/lua/config/lazy.lua`:

```lua
{ import = "lazyvim.plugins.extras.lang.rust" },
```

Restart Neovim and its language server installs automatically. Re-running
`install.sh` will also pick it up.

---

## Rex

Key bindings (same `cmd+s` prefix as Ghostty). Theme and font are set in the
Rex app's settings, not here. Set the font to `JetBrainsMono Nerd Font Mono`
for Neovim icons.

```sh
mkdir -p ~/.config/rex
mv ~/.config/rex/init.lua ~/.config/rex/init.lua.bak 2>/dev/null   # back up any existing config
ln -s ~/Developer/dj-labs/engineering/dotfiles/rex/init.lua ~/.config/rex/init.lua
rex config check    # should report 16 bindings
```

Reload with `cmd+s` then `r`.

## Ghostty

```sh
mkdir -p ~/.config/ghostty
cp ghostty/config ~/.config/ghostty/config
```

Reload with `cmd+s` then `r`.

## VS Code / Cursor

```sh
cp vscode/settings.json ~/Library/Application\ Support/Code/User/settings.json
cp vscode/settings.json ~/Library/Application\ Support/Cursor/User/settings.json
```
