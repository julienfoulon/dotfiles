# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repo Is

Dotfiles managed by [chezmoi](https://www.chezmoi.io/). Files prefixed with `dot_` or `private_dot_` map to the home directory. Templates use Go templating syntax.

## Key Commands

- `chezmoi diff` — preview changes between repo and target files
- `chezmoi apply` — apply templates to the home directory
- `./docker/test.sh [arch|laptop|noble]` — build and run a test container for clean-deploy validation (`arch` = plain Arch, `laptop` = Arch with hostname `magneto` → laptop/GUI packages, `noble` = Ubuntu 24.04 dev-env-like); the container auto-deploys (`chezmoi init && chezmoi apply`, two-step because config data isn't loaded during `init --apply`) and lands in zsh

## Hosts & Environments

Configured via `.chezmoi.toml.tmpl` using hostname detection:

- **magneto**: work laptop, Arch Linux (`work=true`, `laptop=true`), hosts `jammy`/`noble` nspawn containers and an `ubuntu` VM, two external Dell screens, lab network `192.168.80.0/24`
- **moriarty**: personal laptop, Arch Linux (`home=true`, `laptop=true`), Waydroid, optional 4K screen with 2x scaling
- **nspawn/Ubuntu dev envs** (e.g. `jammy`, `noble`): non-laptop Ubuntu hosts, get the base Ubuntu package set only (no GUI, no laptop packages)

Template data variables: `work`, `home`, `laptop`, `osid`, `work_laptop_hostname` (`magneto`), `home_laptop_hostname` (`moriarty`). The two hostname variables are the single source of truth for host detection — reference them (e.g. `{{ .work_laptop_hostname }}`) instead of hardcoding hostnames in templates.

## Hyprland Notes

- `dot_config/hypr/hyprland/autostart.conf` intentionally starts both `wl-copy` and `clipse -listen`.
- On this setup, `wl-copy` is part of the Wayland clipboard path used by `clipse`; do not remove it unless clipboard behavior has been re-validated.
- `awww-daemon` restores the previous wallpaper automatically on startup, so it has user-visible effect immediately after login.

## Package Management

Package lists live in `.chezmoidata/*.yaml` (`packages.yaml`, `laptop-packages.yaml`, `home-laptop-packages.yaml`, `gui-packages.yaml`). `run_onchange_install-package.sh.tmpl` installs them via `pacman`/`yay` on Arch and `apt`/`cargo` on Ubuntu. Laptop-only and home-only packages are gated by the corresponding data flags. Only laptops install GUI packages.

Exception: hardware-specific packages for magneto's cameras (libcamera stack for the IPU6 sensor, v4l-utils, gstreamer plugins) are installed by `run_onchange_install-webcam.sh.tmpl`, next to the udev rule, libcamera tuning and PipeWire contrast service they support. That script only runs on `work_laptop_hostname`.

## Code Style

- Lua (`dot_config/jvim/`): 2-space indentation, inline tables
- Shell/zsh: concise, POSIX-friendly, no tabs
- File naming follows chezmoi conventions (`dot_`, `private_dot_`, `run_onchange_`, etc.)

## Commits

- Short, imperative messages focused on one logical change
- Always confirm the commit message before committing
- For UI-affecting changes, describe or screenshot the visual change
- Never force push
