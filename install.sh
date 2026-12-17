#!/usr/bin/env bash
# One-shot setup for the Neovim (LazyVim) config in this repo.
#
#   curl -fsSL https://raw.githubusercontent.com/dj-io/dotfiles/main/install.sh | bash
#
# or, from a clone:  ./install.sh
#
# Safe to re-run: installs only what's missing and backs up any existing
# ~/.config/nvim that isn't already linked to this repo.
#
# Env overrides:
#   DOTFILES_DIR  where to clone the repo (default: ~/Developer/dj-labs/engineering/dotfiles)
#   SKIP_BREW=1   skip Homebrew installs (config link + plugin bootstrap only)
set -euo pipefail

REPO_URL="https://github.com/dj-io/dotfiles.git"
DEFAULT_DIR="$HOME/Developer/dj-labs/engineering/dotfiles"

bold() { printf "\n\033[1m==> %s\033[0m\n" "$*"; }
info() { printf "    %s\n" "$*"; }
die() { printf "\033[31merror:\033[0m %s\n" "$*" >&2; exit 1; }

[[ "$(uname -s)" == "Darwin" ]] || die "this script targets macOS"

# --- locate (or clone) the repo ---------------------------------------------
# when piped through `curl | bash` there's no script file, so always clone
SCRIPT_DIR=""
if [[ -f "${BASH_SOURCE[0]:-}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
if [[ -n "$SCRIPT_DIR" && -d "$SCRIPT_DIR/nvim" && -f "$SCRIPT_DIR/scripts/nvim-bootstrap.lua" ]]; then
  DOTFILES="$SCRIPT_DIR"
else
  DOTFILES="${DOTFILES_DIR:-$DEFAULT_DIR}"
  if [[ -d "$DOTFILES/.git" ]]; then
    bold "Updating dotfiles in $DOTFILES"
    git -C "$DOTFILES" pull --ff-only
  else
    bold "Cloning dotfiles into $DOTFILES"
    mkdir -p "$(dirname "$DOTFILES")"
    git clone "$REPO_URL" "$DOTFILES"
  fi
fi

# --- Homebrew + packages ------------------------------------------------------
if [[ "${SKIP_BREW:-0}" != "1" ]]; then
  if ! command -v brew >/dev/null 2>&1; then
    bold "Installing Homebrew"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
  fi

  bold "Installing CLI tools"
  # always from brew: the editor and the tools LazyVim shells out to
  formulas=(neovim git ripgrep fd lazygit tree-sitter-cli)
  # language toolchains: only if you don't already have them (nvm, go.dev pkg, etc.)
  command -v node >/dev/null 2>&1 || formulas+=(node)      # TS/JS, pyright, eslint, prettier
  command -v python3 >/dev/null 2>&1 || formulas+=(python) # python
  command -v go >/dev/null 2>&1 || formulas+=(go)          # gopls is built with go
  command -v zig >/dev/null 2>&1 || formulas+=(zig)        # zls needs a matching zig

  missing=()
  for f in "${formulas[@]}"; do
    brew list --formula "$f" >/dev/null 2>&1 || missing+=("$f")
  done
  if ((${#missing[@]})); then
    brew install "${missing[@]}"
  else
    info "all present"
  fi

  bold "Installing Nerd Font"
  if brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
    info "JetBrainsMono Nerd Font already installed"
  else
    brew install --cask font-jetbrains-mono-nerd-font
  fi
fi

command -v nvim >/dev/null 2>&1 || die "nvim not found (install neovim or drop SKIP_BREW)"

# --- link config --------------------------------------------------------------
bold "Linking Neovim config"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET="$CONFIG_HOME/nvim"
mkdir -p "$CONFIG_HOME"
if [[ -L "$TARGET" && "$(readlink "$TARGET")" == "$DOTFILES/nvim" ]]; then
  info "$TARGET already linked"
else
  if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    backup="$TARGET.bak.$(date +%Y%m%d-%H%M%S)"
    mv "$TARGET" "$backup"
    info "backed up existing config to $backup"
  fi
  ln -s "$DOTFILES/nvim" "$TARGET"
  info "$TARGET -> $DOTFILES/nvim"
fi

# --- plugins, LSP servers, parsers -------------------------------------------
bold "Installing plugins (pinned by lazy-lock.json)"
nvim --headless "+Lazy! restore" +qa

bold "Installing LSP servers, formatters, linters and treesitter parsers"
nvim --headless -c "luafile $DOTFILES/scripts/nvim-bootstrap.lua"

bold "Done"
cat <<'EOF'
    Next:
      1. Set your terminal font to "JetBrainsMono Nerd Font Mono" (icons need it).
      2. cd into a project and run `nvim`.
EOF
