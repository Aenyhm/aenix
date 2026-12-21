# Choices and conventions

The choices behind this config that the code does not show.

## Choosing an app

An app has to meet each of these, in this order:

1. **Light and fast**: little CPU and RAM at rest, a quick start. Native code over a web runtime. foot is the yardstick for a terminal, but tabs are required.
2. **Private**: no ads, and no telemetry, or telemetry that the config turns off.
3. **Not tied to a desktop**: the desktop could change, so a KDE app only when nothing else fits.
4. **On Linux and macOS** when the Mac needs it, so one entry in `modules/apps/desktop.nix` covers both.
5. **Maintained and free**: a release in the last year, no paid tier needed.

Once chosen, an app gets:

- the dark mode, when it offers both;
- the AeTheme palette and the monospace font of `modules/theme.nix`, when it reads them from a config file;
- its updates from Nix or Homebrew at each switch, with its own updater off;
- nothing that changes the screen by itself: no automatic brightness, no animation, no refresh that draws the eye.

## Conventions

- KDE settings and packages stay in `modules/system/kde.nix`, so another desktop replaces one file.
- A value two modules need is written once: in `modules/theme.nix`, `modules/flake-parts.nix`, or a `let` shared by the modules of both systems.
- A value that differs between systems is worked out where it is defined, from `pkgs.stdenv.hostPlatform`, rather than set for one system and forced for the other. A value a host or a user may change is set with `lib.mkDefault`, so that changing it needs no `lib.mkForce`.
- This repository is public: work values and secrets go in `aenix-private` or `~/sync/work`.
- Comments, docs and commit messages are in British English.

## Checking a change

Evaluate every host, the Mac included, before saying a change works:

```
nix eval --raw .#nixosConfigurations.<hostname>.config.system.build.toplevel.drvPath
nix eval --raw .#darwinConfigurations.aenyhm-mac.config.system.build.toplevel.drvPath
```

`treefmt` formats the Nix files.
