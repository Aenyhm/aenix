# How-to

## Update the machine

nh and `nixos-rebuild --sudo` build as your user, whose SSH key fetches the private repository, and activate as root.

| Task | Command |
|---|---|
| Apply a config change | `nh os switch`, which lists the package changes first. On the Mac, `nh darwin switch`, which also upgrades the Homebrew apps and removes the unlisted ones: add an app to `modules/apps/desktop.nix`, never with `brew install` |
| Update everything | `update`: flake inputs, system, then on the PCs firmware and BIOS. Commit the new `flake.lock` |
| Add a file to the config | `git add` it before switching: the flake only sees the files git tracks |
| Apply a change to `aenix-private` | push it, then `nix flake update private` and switch |
| Try a change until the next boot | `nh os test` |
| Undo a broken update | boot the previous generation from GRUB, or `nixos-rebuild switch --rollback --sudo`. Then restore the previous `flake.lock`: `git checkout flake.lock` before committing it, `git revert` of the update commit after |
| Fix a store a hard reset left corrupt (`file is empty (possible filesystem corruption)`) | `repair`, which checks the whole store against its hashes and takes long |
| Format the Nix files | `treefmt` |
| Use a tool without installing it | `, <command>` (comma) |

## Find where a value lives

The README maps the directories. Beyond that:

| Value | Where |
|---|---|
| `.desktop` names, for the launchers and the default applications | `ls /run/current-system/sw/share/applications /etc/profiles/per-user/$USER/share/applications` |
| What waits for a condition, such as a package version | `grep -rn TODO modules` |

## Take a package or the kernel ahead of stable

The stable release keeps its versions for six months. When a package needs a newer version, take it from nixos-unstable:

1. In `flake.nix`, add the input beside `nixpkgs`, then lock it with `nix flake lock`:
   ```nix
   nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
   ```
2. Create `modules/system/unstable.nix`, which exposes the unstable packages as `pkgs.unstable` on the PCs and the Mac:
   ```nix
   { inputs, ... }:
   let
     # pkgs.unstable.<package>, built with the same nixpkgs config (allowUnfree)
     unstable = final: _prev: {
       unstable = import inputs.nixpkgs-unstable {
         inherit (final.stdenv.hostPlatform) system;
         config = final.config;
       };
     };
   in
   {
     flake.modules.nixos.base.nixpkgs.overlays = [ unstable ];
     flake.modules.darwin.host-mac.nixpkgs.overlays = [ unstable ];
   }
   ```
3. Use `pkgs.unstable.<package>` where the package is listed, with a `TODO` that says when to go back to stable, for example `# TODO: back to stable once it has 2.x`.

When the last `pkgs.unstable` is gone, delete `modules/system/unstable.nix` and the input.

For the latest kernel rather than the LTS, set `boot.kernelPackages = pkgs.linuxPackages_latest;` in `modules/system/boot.nix`, which both PCs import, and add `pkgs` to the module's arguments. The NVIDIA driver follows the kernel. Before switching, check that it evaluates: a new kernel can break the driver for a few days.

## Change a KDE setting

Each switch rewrites the KDE settings declared under `programs.plasma`, mostly in `modules/system/kde.nix`. The others keep what the KDE interface set. Try a setting by hand, then declare it to keep it across reinstalls. `nix run github:nix-community/plasma-manager` prints the current KDE settings as Nix, ready for `programs.plasma.configFile`.

The login screen keeps its own display, theme and font settings. After the first login and each display change, copy the session's to it: System Settings > Colours & Themes > Login Screen (SDDM) > "Apply Plasma Settings". The copy is stored in `/var/lib/sddm/.config` and survives rebuilds. The screen still goes black for a few seconds at login.

## Sync the work files

Work files move between devices through Syncthing, so nothing of the company reaches GitHub. A `work` folder on the NAS is shared with the work session of each host, at `~/sync/work`.

| Inside `~/sync/work` | Content |
|---|---|
| `notes/` | work notes |
| `scripts/` | scripts and aliases, in the PATH and loaded by bash in the work profile |
| `claude-config/` | the Claude Code config. The work profile links `~/.claude` to it |
| `env/` | the AWS SSO profiles (`aws-config`), synced, and the repositories' `.env` files, kept on each machine |

Claude Code keeps its history, sessions and cache in `~/.claude`, and the `.env` files hold secrets: the synced file `.stglobalignore` keeps both on each machine. Syncthing never syncs a `.stignore`, so each device's `~/sync/work/.stignore` holds the single line `#include .stglobalignore`, created before the folder is accepted ([install](install.md#after-the-first-login)). On the NAS, that line goes in the Exclusions tab.

## When something fails

| Symptom | Fix |
|---|---|
| A binary built for another distribution fails with "No such file or directory" although it exists | it expects the loader and libraries at standard Linux paths, served by nix-ld in `modules/system/base.nix`. Add a missing library to `programs.nix-ld.libraries` |
| A script starting with `#!/bin/bash` or calling `/usr/bin/<tool>` fails | envfs serves those paths from the PATH: the tool is not installed |
| GitHub refuses a clone or a push as the wrong user | in the work session, a personal repository goes through the `github-aenyhm` alias: `git remote set-url origin git@github-aenyhm:Aenyhm/<repo>` |
| The Syncthing tray shows nothing | configure it from its GUI, then `rm ~/.config/syncthingtray.ini` and `systemctl --user restart syncthingtray` |

## Upgrade NixOS

NixOS releases every six months. Two versions are involved, and only one moves.

| Value | Where | Meaning | When it changes |
|---|---|---|---|
| nixpkgs release | `flake.nix`, the `nixpkgs`, `home-manager` and `nix-darwin` URLs | the software every host runs | at each upgrade, all three URLs, since flake inputs only take literal strings |
| `system.stateVersion`, and `home.stateVersion` on the Mac | `modules/hosts/<host>/default.nix` | the release whose defaults created the host's data: paths, database formats. On the Mac, `system.stateVersion` is nix-darwin's own counter | never: a higher value switches the services to defaults that no longer find their data |

To upgrade to a new release:

1. **Check that the three branches exist**: home-manager and nix-darwin publish theirs a few days after nixpkgs.
   ```
   git ls-remote https://github.com/NixOS/nixpkgs refs/heads/nixos-<release>
   git ls-remote https://github.com/nix-community/home-manager refs/heads/release-<release>
   git ls-remote https://github.com/nix-darwin/nix-darwin refs/heads/nix-darwin-<release>
   ```
2. **Change the release in the three URLs**, then lock them: `nix flake update nixpkgs home-manager nix-darwin`.
3. **Evaluate every host** before switching any, the Mac included. A removed option fails with an assertion that names its replacement, a renamed package prints a warning:
   ```
   nix eval --raw .#nixosConfigurations.<hostname>.config.system.build.toplevel.drvPath
   nix eval --raw .#darwinConfigurations.<hostname>.config.system.build.toplevel.drvPath
   ```
4. **Read the release notes** for what evaluation cannot catch, a changed default or behaviour: the "Backward Incompatibilities" and "Other Notable Changes" sections of `nixos/doc/manual/release-notes/rl-<release>.section.md` in nixpkgs, and `docs/release-notes/rl-<release>.md` in home-manager. Look for the options and packages this config and `aenix-private` set.
5. **Clear the `TODO`s** whose condition the new release meets (`grep -rn TODO modules`). See [Take a package or the kernel ahead of stable](#take-a-package-or-the-kernel-ahead-of-stable) for the unstable input.
6. **Commit, then switch each host**: `nh os switch` on the PCs, `nh darwin switch` on the Mac. Close Zed first: its nixd keeps the store open, and a new Nix that needs the store to itself then blocks home-manager's activation until it times out.
