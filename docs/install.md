# Installing a machine

## SSH keys

Every build fetches `aenix-private` over SSH through the `github-aenyhm` alias, with the personal key. Restore the keys first, with `chmod 600` on the private ones. Add a new key (`ssh-keygen -t ed25519 -f <file>`) to its GitHub account first.

| Session | Key | GitHub account | Used for |
|---|---|---|---|
| personal, and the main account of the Mac | `~/.ssh/id_ed25519` | personal, `Aenyhm` | `github.com` and the `github-aenyhm` alias |
| work | `~/.ssh/id_ed25519` | work | `github.com`, the company repositories |
| work | `~/.ssh/id_ed25519_aenyhm` | personal, `Aenyhm` | the `github-aenyhm` alias |

home-manager writes the alias into `~/.ssh/config`, but the first switch already needs it: write it by hand, with `~/.ssh/id_ed25519_aenyhm` in the work session. GitHub must answer `Hi Aenyhm!`. Another name means the key belongs to another account, and fetching `aenix-private` fails with "Repository not found":
```
printf 'Host github-aenyhm\n  HostName github.com\n  User git\n  IdentityFile ~/.ssh/id_ed25519\n  IdentitiesOnly yes\n' >> ~/.ssh/config
ssh -T git@github-aenyhm
```
`IdentitiesOnly` stops ssh from offering another key first.

## NixOS

The config describes each disk with disko and keeps the secrets encrypted with sops-nix, so the install places nothing by hand.

### Before a host's first install with disko

The current hosts were partitioned by hand: their partitions lack the labels disko expects, and a disko description would leave an installed host unbootable. Each host gets its own at its next install:

1. **Add the `disko` and `sops-nix` inputs** to `flake.nix`, each with `inputs.nixpkgs.follows = "nixpkgs"`.
2. **Describe the disk** in `modules/hosts/<host>/disk.nix`, a `<host>-disk` module that imports `inputs.disko.nixosModules.disko`, imported by the host. Refer to the disk by its `/dev/disk/by-id/` path, which stays the same across boots. The layout, after disko's `example/luks-btrfs-subvolumes.nix`:
   - a 1 GB EFI partition, mounted at `/boot`;
   - the rest in one partition, encrypted with LUKS on a work machine, as the company policy requires;
   - on it, Btrfs with the subvolumes `/root`, `/home`, `/nix`, and `/swap`, which holds a swapfile of the size below.
3. **Remove `fileSystems`, `swapDevices` and `boot.initrd.luks`** from the host's `hardware.nix`: disko sets them.
4. **Move the secrets to sops-nix**: an age key, kept with the SSH keys; its public key in `.sops.yaml`; the NAS account and each user's password hash (`mkpasswd`) in an encrypted file of the repository, read through `sops.secrets` with `users.mutableUsers = false`. The work module's secrets go in `aenix-private`'s own encrypted file.

| RAM | Swap |
|---|---|
| 16 GB or less | the same size as the RAM |
| More than 16 GB | 8 GB |

Hibernation is off (`modules/system/boot.nix`), so the swap only absorbs peaks.

### Steps

1. **Boot the NixOS ISO** and connect to the network. Any ISO release works: the install takes the nixpkgs of `flake.nix`.
2. **Restore the SSH keys and the alias** ([SSH keys](#ssh-keys)), and the age key to `~/age-key.txt`.
3. **Clone the repository.** The live system has no git, and flakes are off:
   ```
   nix-shell -p git
   export NIX_CONFIG="experimental-features = nix-command flakes"
   git clone git@github-aenyhm:Aenyhm/aenix ~/aenix && cd ~/aenix
   ```
4. **For a new host**, copy the folder of the closest host, then rename its modules, its `networking.hostName` and its `nixosConfigurations` entry. Put the output of `nixos-generate-config --no-filesystems --show-hardware-config` in its `hardware.nix`, keeping the nixos-hardware imports. `git add` the new files: a flake only sees the files git tracks.
5. **Check `system.stateVersion`** in `modules/hosts/<host>/default.nix`: the nixpkgs release of `flake.nix` at install, never changed afterwards ([Upgrade NixOS](how-to.md#upgrade-nixos)).
6. **Erase, partition and mount the disk** at `/mnt`. The script builds as the user, whose SSH key fetches `aenix-private`, and runs as root. With LUKS, it asks for the passphrase:
   ```
   nix build .#nixosConfigurations.<hostname>.config.system.build.diskoScript -o disko
   sudo ./disko
   ```
7. **Place the age key**, which decrypts the secrets from the first boot: `sudo install -D -m 600 ~/age-key.txt /mnt/var/lib/sops-nix/key.txt`.
8. **Install, then reboot**:
   ```
   nix build .#nixosConfigurations.<hostname>.config.system.build.toplevel
   sudo nixos-install --system ./result --no-root-passwd
   ```

### After the first login

Each user does these in their own session: the settings live in the home directory or on remote services.

| Task | How |
|---|---|
| The config, for `update` and Zed | `git clone git@github-aenyhm:Aenyhm/aenix ~/aenix`: the clone of the install stayed on the ISO |
| The `gh` CLI, and git over HTTPS | `gh auth login` |
| Syncthing | pair the devices from `127.0.0.1:8384`, or the port the host sets for a second session. Each user runs their own Syncthing: share only the folders they need |
| Login screen | apply the session's display settings, see [Change a KDE setting](how-to.md#change-a-kde-setting) |

The work session also needs:

| Task | How |
|---|---|
| Work files | before accepting the `work` folder, create `~/sync/work/.stignore` with the single line `#include .stglobalignore`, then accept it at `~/sync/work` ([Sync the work files](how-to.md#sync-the-work-files)). If `~/.claude` existed before the first switch, it is now `~/.claude.backup`: move its config to `~/sync/work/claude-config` |
| `.env` files of the repositories | copy each from another machine into `~/sync/work/env/`, which keeps it on this machine only, then link it after each clone: `ln -s ~/sync/work/env/<file> ~/github/<repo>/<name>` |
| Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash`, which installs to `~/.local/bin` and keeps it up to date |
| Tools a repository installs outside Nix | the script its README gives |

## The Mac

1. **Install Nix.** First give Terminal Full Disk Access (System Settings > Privacy & Security), or the installer fails with `chown: /nix/.Trashes: Operation not permitted`. Then run, and open a new terminal:
   ```
   curl -L https://nixos.org/nix/install | sh
   ```
2. **Install Homebrew**: nix-darwin drives it but does not install it. It brings the Xcode command line tools, git included:
   ```
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
3. **Restore the SSH key and the alias**, see [SSH keys](#ssh-keys). Put a passphrase-protected key in the keychain, since Nix runs git without a terminal: `ssh-add --apple-use-keychain ~/.ssh/id_ed25519`.
4. **Clone the repository**: `git clone git@github-aenyhm:Aenyhm/aenix ~/aenix`.
5. **Remove the listed apps installed by hand** (the casks of `modules/apps/desktop.nix`): drag them from `/Applications` to the Bin. Homebrew does not overwrite an app it did not install, and the activation stops. Their settings in `~/Library` stay.
6. **Build as the user, then activate as root.** If the activation stops on an `/etc` file written by the Nix installer, add the `.before-nix-darwin` suffix it names and run it again:
   ```
   export NIX_CONFIG="experimental-features = nix-command flakes"
   nix build ~/aenix#darwinConfigurations.aenyhm-mac.system
   sudo ./result/activate
   ```
   In a new terminal, `nh darwin switch` then finds `~/aenix` through `NH_FLAKE`.
7. **Let Ghostty modify apps**: System Settings > Privacy & Security > App Management, enable Ghostty. Without it, macOS blocks Homebrew from upgrading or removing an app when `nh darwin switch` runs from Ghostty.
8. **Use Nix's bash as login shell**: `chsh -s /run/current-system/sw/bin/bash`, then log out and back in.
9. **Log in to GitHub**: `gh auth login`.
10. **Start the Syncthing app**, turn on its launch at login in its preferences, and pair the devices from `127.0.0.1:8384`.
