#!/usr/bin/env bash
# ============================================
# Dotfiles Installation Script
# ============================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
WEZTERM_CONFIG_DIR="$HOME/.config/wezterm"
NVIM_CONFIG_DIR="$HOME/.config/nvim"
MACPARAKEET_DOMAIN="com.macparakeet.MacParakeet"
MACPARAKEET_SETTINGS="$DOTFILES_DIR/macparakeet/settings.plist"
# Machine-local MacParakeet keys never synced: window frames, updater state,
# security-scoped folder bookmarks (only valid on the Mac that made them),
# onboarding and one-off migration flags, the last-viewed settings tab.
MACPARAKEET_LOCAL_KEYS='^(NSWindow Frame |SU|onboarding\.|did|has|settings\.)|Bookmark$|migrated'

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Back up an existing file/symlink before it's replaced
backup() {
    local target="$1"
    if [[ -e "$target" || -L "$target" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$target" "$BACKUP_DIR/"
        warn "Backed up existing $target to $BACKUP_DIR/"
    fi
}

# Create a symlink, backing up whatever's currently at dst
link() {
    local src="$1"
    local dst="$2"

    if [[ -L "$dst" ]]; then
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        backup "$dst"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -sf "$src" "$dst"
    success "Linked $dst -> $src"
}

# JetBrainsMono Nerd Font is named by herdr-app/settings.json and wezterm.lua;
# without it both silently fall back to a system font.
install_font() {
    if brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1; then
        return
    fi
    if command -v brew >/dev/null 2>&1; then
        info "JetBrainsMono Nerd Font not found, installing..."
        brew install --cask font-jetbrains-mono-nerd-font
    else
        warn "Homebrew not found. Install JetBrainsMono Nerd Font manually."
    fi
}

# Install herdr configuration
install_herdr() {
    info "Installing herdr configuration..."

    if ! command -v herdr >/dev/null 2>&1; then
        info "herdr CLI not found, installing..."
        curl -fsSL https://herdr.dev/install.sh | sh
    fi

    mkdir -p "$HOME/.config/herdr"
    link "$DOTFILES_DIR/herdr/config.toml" "$HOME/.config/herdr/config.toml"

    # Addon/plugin installs for herdr go here.
    command -v herdr >/dev/null && herdr plugin install alexarthurs/herdr-sidebar/plugins/herdr-sidebar --yes

    success "herdr config installed. Reload a running server with 'herdr server reload-config'."
}

# Install herdr app configuration. The whole app home is linked, not single
# files: the app saves settings and keys by replacing them, which would break
# per-file links. herdr-app/.gitignore keeps its state out of Git.
install_herdr_app() {
    info "Installing herdr app configuration..."

    local app_dir="$HOME/.config/herdr-app"

    # Carry the app's own state (mods, layouts, data) into the linked folder so
    # it survives the switch; the repo's tracked config files win.
    if [[ -d "$app_dir" && ! -L "$app_dir" ]]; then
        rsync -a --ignore-existing --exclude='*.sock' "$app_dir/" "$DOTFILES_DIR/herdr-app/"
        success "Carried existing herdr app state into $DOTFILES_DIR/herdr-app"
    fi

    link "$DOTFILES_DIR/herdr-app" "$app_dir"

    install_font

    # The shown layout lives in the app's untracked shared.json, not in
    # settings.json, so a fresh machine would start on the shipped "main".
    local shared="$DOTFILES_DIR/herdr-app/shared.json"
    if [[ -f "$shared" ]]; then
        plutil -replace layout -string glass "$shared"
    else
        echo '{"layout":"glass"}' > "$shared"
    fi
    success "Set herdr app layout to glass"

    success "herdr app config installed. Restart the Herdr app to read it."
}

# Install WezTerm configuration
install_wezterm() {
    info "Installing WezTerm configuration..."

    if [[ ! -d "/Applications/WezTerm.app" ]] && ! command -v wezterm >/dev/null 2>&1; then
        if command -v brew >/dev/null 2>&1; then
            info "WezTerm not found, installing..."
            brew install --cask wezterm
        else
            warn "WezTerm not found. Install it from https://wezterm.org/installation"
        fi
    fi

    # Catppuccin ships inside WezTerm, so the theme needs no plugin install;
    # the whole folder is linked so wezterm.lua can require its sibling modules.
    link "$DOTFILES_DIR/wezterm" "$WEZTERM_CONFIG_DIR"

    install_font

    success "WezTerm config installed. A running WezTerm reloads it on save."
}

# Install Neovim configuration. The whole folder is linked so lazy.nvim can
# write lazy-lock.json back into the repo; plugins and language servers install
# into ~/.local/share/nvim, outside Git.
install_nvim() {
    info "Installing Neovim configuration..."

    if command -v brew >/dev/null 2>&1; then
        # neovim, plus the CLIs the config calls: ripgrep/fd (search),
        # lazygit (git UI), tree-sitter (builds syntax parsers), uv (Python
        # runs, REPL and the tools below), duckdb (SQL runs and REPL)
        local formula bin
        for formula in neovim:nvim ripgrep:rg fd:fd lazygit:lazygit tree-sitter-cli:tree-sitter uv:uv duckdb:duckdb; do
            bin="${formula#*:}"
            command -v "$bin" >/dev/null 2>&1 || brew install "${formula%%:*}"
        done
    else
        warn "Homebrew not found. Install neovim, ripgrep, fd, lazygit, tree-sitter-cli, uv and duckdb manually."
    fi

    # Python language server. Mason can't install it with macOS's python3 3.9.
    if ! command -v basedpyright-langserver >/dev/null 2>&1; then
        if command -v uv >/dev/null 2>&1; then
            uv tool install basedpyright
        else
            warn "uv not found. Install basedpyright for Python completion: uv tool install basedpyright"
        fi
    fi

    # SQL linter (nvim-lint). Each project's .sqlfluff or pyproject.toml sets the rules.
    if ! command -v sqlfluff >/dev/null 2>&1; then
        if command -v uv >/dev/null 2>&1; then
            uv tool install sqlfluff
        else
            warn "uv not found. Install sqlfluff for SQL linting: uv tool install sqlfluff"
        fi
    fi

    # Notebook converter (jupytext.nvim opens .ipynb as # %% Python).
    if ! command -v jupytext >/dev/null 2>&1; then
        if command -v uv >/dev/null 2>&1; then
            uv tool install jupytext
        else
            warn "uv not found. Install jupytext to open notebooks: uv tool install jupytext"
        fi
    fi

    link "$DOTFILES_DIR/nvim" "$NVIM_CONFIG_DIR"

    success "Neovim config installed. Plugins install on first launch of 'nvim'."
}

# MacParakeet keeps its settings in macOS preferences (cfprefsd), not a file,
# so they can't be linked. macparakeet-export snapshots the portable keys into
# the repo; install_macparakeet merges that snapshot over this Mac's settings.
# Both use python3's plistlib because some values are binary data blobs.
export_macparakeet() {
    info "Exporting MacParakeet settings..."
    mkdir -p "$(dirname "$MACPARAKEET_SETTINGS")"
    defaults export "$MACPARAKEET_DOMAIN" - | python3 -c '
import plistlib, re, sys
local, out = re.compile(sys.argv[1]), sys.argv[2]
prefs = plistlib.loads(sys.stdin.buffer.read())
with open(out, "wb") as f:
    plistlib.dump({k: v for k, v in prefs.items() if not local.search(k)}, f, sort_keys=True)
' "$MACPARAKEET_LOCAL_KEYS" "$MACPARAKEET_SETTINGS"
    success "Wrote $MACPARAKEET_SETTINGS. Review and commit it."
}

install_macparakeet() {
    info "Installing MacParakeet settings..."

    if [[ ! -d "/Applications/MacParakeet.app" ]]; then
        if command -v brew >/dev/null 2>&1; then
            info "MacParakeet not found, installing..."
            brew install --cask macparakeet
        else
            warn "MacParakeet not found. Install it from https://macparakeet.com"
        fi
    fi

    if [[ ! -f "$MACPARAKEET_SETTINGS" ]]; then
        warn "No $MACPARAKEET_SETTINGS yet. Run './install.sh macparakeet-export' on a configured Mac."
        return
    fi

    # The running app caches settings and would write its old values back.
    local was_running=false
    if pgrep -x MacParakeet >/dev/null; then
        was_running=true
        info "Quitting MacParakeet to apply settings..."
        osascript -e 'quit app "MacParakeet"'
        while pgrep -x MacParakeet >/dev/null; do sleep 0.5; done
    fi

    local current
    current="$(mktemp)"
    # A fresh Mac has no settings yet: start from an empty file.
    defaults export "$MACPARAKEET_DOMAIN" "$current" 2>/dev/null || : > "$current"
    if [[ -s "$current" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp "$current" "$BACKUP_DIR/macparakeet.plist"
        warn "Backed up current MacParakeet settings to $BACKUP_DIR/macparakeet.plist"
    fi

    # Merge rather than replace the domain, so this Mac's local keys survive.
    python3 -c '
import os, plistlib, sys
current, repo = sys.argv[1], sys.argv[2]
prefs = plistlib.load(open(current, "rb")) if os.path.getsize(current) else {}
prefs.update(plistlib.load(open(repo, "rb")))
plistlib.dump(prefs, sys.stdout.buffer)
' "$current" "$MACPARAKEET_SETTINGS" | defaults import "$MACPARAKEET_DOMAIN" -
    rm -f "$current"

    [[ "$was_running" == true ]] && open -a MacParakeet
    success "MacParakeet settings installed. Pick the auto-save folders again in Settings if you use them."
}

# Install shell enhancements (zoxide, zsh-autosuggestions, zsh-syntax-highlighting)
install_shell() {
    info "Installing shell enhancements..."

    if ! command -v brew >/dev/null 2>&1; then
        warn "Homebrew not found. Install zoxide, zsh-autosuggestions, and zsh-syntax-highlighting manually."
        return
    fi

    command -v zoxide >/dev/null 2>&1 || brew install zoxide
    brew list zsh-autosuggestions >/dev/null 2>&1 || brew install zsh-autosuggestions
    brew list zsh-syntax-highlighting >/dev/null 2>&1 || brew install zsh-syntax-highlighting

    success "Shell enhancements installed. Ensure ~/.zshrc sources zoxide, zsh-autosuggestions, and zsh-syntax-highlighting (the latter last)."
}

# Check which tool CLIs are present
deps() {
    info "Checking dependencies..."
    command -v herdr >/dev/null 2>&1 && success "herdr found" || warn "herdr not found (run: ./install.sh herdr)"
    command -v nvim >/dev/null 2>&1 && success "nvim found" || warn "nvim not found (run: ./install.sh nvim)"
    command -v lazygit >/dev/null 2>&1 && success "lazygit found" || warn "lazygit not found (run: ./install.sh nvim)"
    brew list --cask font-jetbrains-mono-nerd-font >/dev/null 2>&1 && success "JetBrainsMono Nerd Font found" || warn "JetBrainsMono Nerd Font not found (run: ./install.sh herdr-app)"
    command -v zoxide >/dev/null 2>&1 && success "zoxide found" || warn "zoxide not found (run: ./install.sh shell)"
    brew list zsh-autosuggestions >/dev/null 2>&1 && success "zsh-autosuggestions found" || warn "zsh-autosuggestions not found (run: ./install.sh shell)"
    brew list zsh-syntax-highlighting >/dev/null 2>&1 && success "zsh-syntax-highlighting found" || warn "zsh-syntax-highlighting not found (run: ./install.sh shell)"
    { [[ -d "/Applications/WezTerm.app" ]] || command -v wezterm >/dev/null 2>&1; } && success "wezterm found" || warn "wezterm not found (run: ./install.sh wezterm)"
    [[ -d "/Applications/MacParakeet.app" ]] && success "MacParakeet found" || warn "MacParakeet not found (run: ./install.sh macparakeet)"
}

# Remove symlinks
uninstall() {
    info "Uninstalling dotfiles..."

    [[ -L "$HOME/.config/herdr/config.toml" ]] && rm "$HOME/.config/herdr/config.toml" && success "Removed ~/.config/herdr/config.toml"
    if [[ -L "$HOME/.config/herdr-app" && "$(readlink "$HOME/.config/herdr-app")" == "$DOTFILES_DIR/herdr-app" ]]; then
        rm "$HOME/.config/herdr-app"
        success "Removed ~/.config/herdr-app link"
    fi
    if [[ -L "$WEZTERM_CONFIG_DIR" && "$(readlink "$WEZTERM_CONFIG_DIR")" == "$DOTFILES_DIR/wezterm" ]]; then
        rm "$WEZTERM_CONFIG_DIR"
        success "Removed $WEZTERM_CONFIG_DIR link"
    fi

    if [[ -L "$NVIM_CONFIG_DIR" && "$(readlink "$NVIM_CONFIG_DIR")" == "$DOTFILES_DIR/nvim" ]]; then
        rm "$NVIM_CONFIG_DIR"
        success "Removed $NVIM_CONFIG_DIR link"
    fi

    info "MacParakeet settings are imported, not linked, so they stay as they are."

    if [[ -d "$HOME/.dotfiles_backup" ]]; then
        info "Backups available at: $HOME/.dotfiles_backup/"
    fi
}

show_help() {
    cat <<EOF
Usage: ./install.sh [command]

Commands:
  install      Install everything (default)
  herdr        Install herdr config only
  herdr-app    Install herdr app config only
  wezterm      Install WezTerm config only
  nvim         Install Neovim config and the CLIs it uses
  shell        Install zoxide, zsh-autosuggestions, and zsh-syntax-highlighting
  macparakeet  Install MacParakeet and apply macparakeet/settings.plist
  macparakeet-export
               Save this Mac's MacParakeet settings to macparakeet/settings.plist
  deps         Check which tool CLIs are installed
  uninstall    Remove symlinks
  help         Show this help

Adding a new tool: drop its config in a new folder here, write an
install_<tool>() function using link()/backup() (see install_herdr for the
pattern, including where a plugin/addon install step would go), then wire it
into the case below and into uninstall().
EOF
}

main() {
    local cmd="${1:-install}"
    case "$cmd" in
        install) install_herdr; install_herdr_app; install_wezterm; install_nvim; install_shell; install_macparakeet ;;
        herdr) install_herdr ;;
        herdr-app) install_herdr_app ;;
        wezterm) install_wezterm ;;
        nvim) install_nvim ;;
        shell) install_shell ;;
        macparakeet) install_macparakeet ;;
        macparakeet-export) export_macparakeet ;;
        deps) deps ;;
        uninstall) uninstall ;;
        help|-h|--help) show_help ;;
        *) error "Unknown command: $cmd"; show_help; exit 1 ;;
    esac
}

main "$@"
