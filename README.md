# AeNix

Nix configuration of my machines: 2 PCs on NixOS, the home one with a personal and a work session, the work laptop with the work session only, and a Mac on macOS, where nix-darwin installs the apps through Homebrew and home-manager applies the part of the Linux user config that macOS can use.

| Document | For |
|---|---|
| [docs/install.md](docs/install.md) | installing a machine |
| [docs/how-to.md](docs/how-to.md) | running and changing an installed machine |
| [docs/conventions.md](docs/conventions.md) | choosing an app, and the conventions of the config |
| [docs/monitor.md](docs/monitor.md) | the monitor's own settings |
| [docs/games.md](docs/games.md) | the settings each game sets in its own options |

## Layout

import-tree loads every file under `modules/`, and those under `modules/` of `aenix-private`. Each file defines named modules under `flake.modules.nixos`, `flake.modules.homeManager` or `flake.modules.darwin`, usually the NixOS and home-manager parts of one feature. Several files can add to the same name: `grep -rn 'modules.<class>.<name>' modules` finds every part of one.

| Path | Holds |
|---|---|
| `modules/hosts/<host>/` | a machine: `default.nix` imports its NixOS modules and users, `hardware.nix` comes from `nixos-generate-config`. `mac/default.nix` holds the Mac's nix-darwin settings and its account |
| `modules/users/<user>.nix` | a NixOS user, which is one session on the login screen, and the home-manager profiles it gets: `aenyhm` is the personal session, `fnouaillat` the work one |
| `modules/system/`, `modules/services/` | the NixOS features a host imports: system settings in the first, services in the second |
| `modules/apps/` | the apps and their settings, mostly the `apps` profile that every NixOS user gets. An app the Mac also uses has its own profile, which `apps` imports. `desktop.nix` lists each desktop app once, for both systems, with its Homebrew cask |
| `modules/theme.nix` | the palette, in the formats the apps read, and the monospace font |
| `modules/flake-parts.nix` | the other values shared by every module: default browser, private values |

A new setting goes in the module that reaches the machines or sessions it is for:

| For | Define it in | Then |
|---|---|---|
| some NixOS hosts | `flake.modules.nixos.<name>`, in a new file of `modules/system/` or `modules/services/` | add `<name>` to the hosts' `imports` |
| every user of the hosts that import a NixOS module | `home-manager.sharedModules` inside that module | nothing |
| every NixOS user | `flake.modules.homeManager.apps`, in a file of `modules/apps/` | nothing |
| one user | `flake.modules.homeManager.<user>` | nothing |
| the Mac as well | its own `flake.modules.homeManager.<name>`, imported by `apps` | add it to the Mac account's `imports` |

Kept out of this public repository:

| Where | What |
|---|---|
| `Aenyhm/aenix-private`, a private flake input | personal values, and the `company` module the work host imports |
| `~/sync/work`, the `work` Syncthing folder | work files, linked from the home directory and the repositories |
