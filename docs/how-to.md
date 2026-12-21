# How-to

## Update the machine

nh and `nixos-rebuild --sudo` build as your user, whose SSH key fetches the private repository, and activate as root.

| Task | Command |
|---|---|
| Apply a config change | `nh os switch`, which lists the package changes first. On the Mac, `nh darwin switch`, which also upgrades the Homebrew apps and uninstalls those not in `homebrew.casks`: add an app to `modules/apps/desktop.nix`, or to the Mac-only list of `modules/hosts/mac/default.nix`, never with `brew install` |
| Update everything | `update`: flake inputs, system, then firmware and BIOS. Commit the new `flake.lock` |
| Try a change until the next boot | `nh os test` |
| Undo a broken update | boot the previous generation from GRUB, or `nixos-rebuild switch --rollback --sudo`, then `git checkout flake.lock` |
| Fix a store a hard reset left corrupt (`file is empty (possible filesystem corruption)`) | `repair`: checks every store path against its hash and restores the bad ones. Long, reads the whole store |
| Format the Nix files | `treefmt` |
| Use a tool without installing it | `, <command>` (comma) |

## Find where a value lives

The README maps the directories. Beyond that:

| Value | Where |
|---|---|
| Private values and what only the work host runs | `Aenyhm/aenix-private`, then `nix flake update private` |
| `.desktop` names, for the launchers and the default applications | `ls /run/current-system/sw/share/applications ~/.nix-profile/share/applications` |
| What waits for a condition, such as a package version | `grep -rn TODO modules` |

## Take a package or the kernel ahead of stable

The stable release keeps its versions for six months. When a package needs a newer version, take it from nixos-unstable:

1. In `flake.nix`, add the input beside `nixpkgs`, then lock it with `nix flake lock`:
   ```nix
   nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
   ```
2. Create `modules/system/unstable.nix`, which exposes the unstable packages as `pkgs.unstable` on the PCs and the Mac, with the same `allowUnfree`:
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

For the latest kernel rather than the LTS, set `boot.kernelPackages = pkgs.linuxPackages_latest;` in `modules/system/boot.nix`, and add `pkgs` to the module's arguments. The NVIDIA driver follows it, since the home host takes it from `config.boot.kernelPackages`. Before switching, check that it evaluates: a new kernel can break the driver for a few days.

## Change a KDE setting

Each rebuild rewrites the settings declared in `modules/system/kde.nix`; the others keep what the KDE interface set. Try a setting by hand, then declare it to keep it across reinstalls. `nix run github:nix-community/plasma-manager` prints the current KDE settings as Nix, ready for `programs.plasma.configFile`.

The login screen runs its own KWin in the monitor's preferred mode, so the screen goes black at login while switching to the session's mode. After the first login and each display change, copy the session's settings to it: System Settings > Colours & Themes > Login Screen (SDDM) > "Apply Plasma Settings". The copy is stored in `/var/lib/sddm/.config` and survives rebuilds.

A change to the panel's declaration rebuilds it from scratch, and erases the wallpaper stored in the same file. Two startup scripts in `kde.nix` save the wallpaper at each login and restore it.

## Sync the work files

Work files move between devices through Syncthing, so nothing of the company reaches GitHub. A `work` folder on the NAS is shared with the work session of each host, at `~/sync/work`.

| Inside `~/sync/work` | Content |
|---|---|
| `notes/` | work notes |
| `scripts/` | scripts and aliases, in the PATH and loaded by bash in the work profile |
| `claude-config/` | the Claude Code config. The work profile links `~/.claude` to it |
| `env/` | the AWS SSO profiles (`aws-config`). Secrets stay in each machine's keyring, read by `secretspec` |

Claude Code also keeps its history, sessions and cache in `~/.claude`, which stay on each machine. The synced file `.stglobalignore` excludes them. Syncthing never syncs a `.stignore`, so on each device, **before** adding the folder, create `~/sync/work/.stignore` with the single line `#include .stglobalignore`. On the NAS, put that line in the Exclusions tab.

The link goes from `~/.claude` to the synced folder, not the reverse: Syncthing copies a link as a link, without its target.

## When something fails

| Symptom | Fix |
|---|---|
| A binary built for another distribution fails with "No such file or directory" although it exists | it expects the loader and libraries at standard Linux paths, served by nix-ld in `modules/system/base.nix`. Add a missing library to `programs.nix-ld.libraries` |
| A script starting with `#!/bin/bash` or calling `/usr/bin/<tool>` fails | envfs serves those paths from the PATH: the tool is not installed |
| GitHub refuses a clone or a push as the wrong user | the key sets the account: company repositories use `github.com`, personal ones the `github-aenyhm` alias (`modules/apps/ssh.nix`). Set the remote to `git@github-aenyhm:Aenyhm/<repo>` |
| Crow Translate gives an instance error (HTTP 429) | the Mozhi instance relaying to Google is rate limited: Paramètres > Mozhi > URL > Détecter plus rapidement picks a working one |
| The Syncthing tray shows nothing | configure it from its GUI, then `rm ~/.config/syncthingtray.ini` and `systemctl --user restart syncthingtray` |

## Upgrade NixOS

NixOS releases every six months. Two versions are involved, and only one moves.

| Value | Where | Meaning | When it changes |
|---|---|---|---|
| nixpkgs release | `flake.nix`, the `nixpkgs`, `home-manager` and `nix-darwin` URLs | the software every host runs | at each upgrade, all three URLs, since flake inputs only take literal strings |
| `system.stateVersion` | `modules/hosts/<host>/default.nix` | the release whose defaults created the host's data: paths, database formats | never |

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
   nix eval --raw .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath
   nix eval --raw .#darwinConfigurations.<host>.config.system.build.toplevel.drvPath
   ```
4. **Read the release notes** for what evaluation cannot catch, a changed default or behaviour: the "Backward Incompatibilities" and "Other Notable Changes" sections of `nixos/doc/manual/release-notes/rl-<release>.section.md` in nixpkgs, and `docs/release-notes/rl-<release>.md` in home-manager. Look for the options and packages this config and `aenix-private` set.
5. **Clear the `TODO`s** whose condition the new release meets (`grep -rn TODO modules`). See [Take a package or the kernel ahead of stable](#take-a-package-or-the-kernel-ahead-of-stable) for the unstable input.
6. **Commit, then run `update` and switch** each host. Close Zed first: its nixd keeps the store open, and a new Nix that needs the store to itself then blocks home-manager's activation until it times out. If a host misbehaves, boot its previous generation.

Raising `stateVersion` on an installed host switches its services to newer defaults, and they no longer find their data.
