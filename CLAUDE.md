# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

Single source of truth for this person's tool config. On any Mac (all machines are macOS + Homebrew), `git clone` + `./install.sh` must reproduce the setup. Every change should keep that true: config lives here, `install.sh` links it into place, and nothing depends on state that exists only on this machine.

## herdr: two different programs

"herdr app" always means the **GUI**. The TUI is plain "herdr". They have separate config, formats, and install steps. Don't mix them up.

| | herdr (TUI) | herdr app (GUI) |
|---|---|---|
| Runs in | WezTerm | its own desktop window |
| Repo path | `herdr/config.toml` (TOML) | `herdr-app/` (`settings.json`, `keys.json`, `themes/`, `layouts/`), JSON |
| Linked as | single file → `~/.config/herdr/config.toml` | whole folder → `~/.config/herdr-app` |
| Apply | `herdr server reload-config` | live; app may need restart after linking |
| Key syntax | `ctrl+a`, `prefix+[` | `cmd-shift-]`, `ctrl-tab` |

The two keymaps are **not** a 1:1 mapping and differ on purpose. Never assume a key in one exists in the other, and never copy a binding across unless asked. Check the specific file.

herdr app specifics:
- `herdr-app/AGENTS.md`, `herdr.d.ts`, and `gpui-kit.d.ts` are written by the app on every start (and gitignored). They are the authoritative reference for layout/keys/settings/mod formats. Read them before editing app config.
- If an edit is invalid, the app keeps the last good version and writes `<name>.error` (e.g. `keys.error`, `layout.error`). Check for these after editing.
- `herdr-app/.gitignore` is an allowlist (`*` then `!file`). The app writes its runtime state into this same folder because the whole folder is linked. To track a new theme, layout, or mod, add a `!` line for it, or it silently stays untracked.
- Don't edit shipped layouts in place. Clone them (see `layouts/glass.json`'s `cloned_from`).
- The shown layout is stored in the app's untracked `shared.json`, not `settings.json`, so tracking a layout file doesn't make other machines use it. `install_herdr_app` sets it to `glass`; change that line if the default layout changes.

## WezTerm ↔ herdr keys

The herdr TUI runs inside WezTerm, so any herdr key that WezTerm binds must be released in `wezterm/wezterm.lua` (see the kitty-keyboard and `CTRL+SHIFT+K` comments there). When adding a herdr TUI key, check that WezTerm doesn't swallow it.

## install.sh conventions

- Each tool has an `install_<tool>()` that installs its CLI if missing (Homebrew), then calls `link src dst`. `link` backs up anything already at the target to `~/.dotfiles_backup/<timestamp>/`. Never `rm` user files directly.
- Adding a tool means updating all of these: `install_<tool>()`, the `install` and per-tool cases in `main()`, `uninstall()`, `deps()`, `show_help`, a Makefile target, and README.md.
- Link a whole folder when the app rewrites its files by replacing them (herdr app, nvim's `lazy-lock.json`, wezterm's sibling `require`s). Otherwise link single files.
- Installs must be idempotent (safe to re-run) and use `$HOME`/`$DOTFILES_DIR`, never hardcoded `/Users/...` paths.
- No test suite. Verify with `shellcheck -S warning install.sh` (the SC2015 info notes in `deps()` are expected) and by running the specific target (e.g. `./install.sh herdr-app`).

## Never commit

- Secrets (`**/auth.json`) and runtime state (logs, sockets, sessions).
- `pi/`: machine-local and intentionally untracked, even though `~/.pi/agent` links into it.
- The nvim course and cheat sheet (`nvim/course/`, `nvim/NVIM.md`, `nvim/lua/config/course.lua`): personal learning material, gitignored. Tracked config must keep working without them.

## Docs

Keep README.md in sync when commands, linked paths, or tracked files change. `nvim/NVIM.md` and `nvim/course/` are maintained by hand. Don't update them unless asked.

Commit scopes in use: `herdr`, `herdr-app`, `wezterm`, `nvim`.
