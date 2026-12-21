# Nix configurations

**Trusted personal machines only.** Switching any profile sets Codex to
`approval_policy = "never"` and `sandbox_mode = "danger-full-access"`.
Codex can run commands without prompts or sandbox isolation. Review
[the managed settings](home/apps/codex.nix) and back up your writable
configuration before switching.

## Setup

Install Nix (standalone mode) with [nix-installer](https://github.com/DeterminateSystems/nix-installer)

```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

Clone this repo to `~/.config/home-manager`

```bash
nix run nixpkgs#git -- clone https://github.com/snake575/nix-config.git $HOME/.config/home-manager


```

Enable [Home Manager](https://github.com/nix-community/home-manager)

```bash
nix run nixpkgs#home-manager -- switch
```

Change the default shell to `zsh`

```bash
echo $(which zsh) | sudo tee -a /etc/shells

sudo chsh -s $(which zsh) $(whoami)
```

Copy Ghostty terminfo to a remote machine

```bash
infocmp -x | ssh YOUR-SERVER -- tic -x -
```

## Host notes

Use the matching output explicitly for the first switch. The generic Linux
fallback remains available as `snake575`.

| Host | Output |
| --- | --- |
| WSL | `snake575@NOMAD-X670` |
| Headless Ubuntu | `snake575@nomad-lab` |
| Apple Silicon | `snake575@NOMAD-MacBook` |

See [development tools](docs/development-tools.md) for native installers,
browser setup, verification and rollback.


- [WSL on NOMAD-X670](docs/wsl.md): host integration decisions and dependencies.
- [Ubuntu development VM on Unraid](docs/unraid-vdo-vm.md): draft XFS-on-VDO
  provisioning and recovery runbook, applied before Home Manager setup.
- [Git commit signing on nomad-lab](docs/nomad-lab-git-signing.md): the
  isolated signer that lets unattended agents sign without holding a key.

## Updating

Update the locked inputs, review the [Home Manager release notes](https://nix-community.github.io/home-manager/release-notes/index.html)
and [Nixpkgs release notes](https://nixos.org/manual/nixpkgs/unstable/release-notes),
then evaluate every platform and build the current platform's home configuration:

```bash
nix flake update
nix flake check --all-systems --no-build
nix flake check
```

The checks include the macOS, Linux, and WSL home configurations. Building other
platforms requires a matching builder. Review major runtime upgrades before
switching; projects that need specific versions should pin them in their own shells.

Apply the checked configuration with `home-manager switch --flake .`.
Keep `home.stateVersion` unchanged unless deliberately migrating the compatibility
defaults described in the Home Manager release notes.

## Store cleanup

Home Manager schedules a weekly cleanup through systemd on Linux and launchd on
macOS. Run `nix-clean --dry` to preview the same [retention policy](home/apps/nh.nix)
or `nix-clean` to run it immediately. Each user profile keeps at least three
generations and everything from the last seven days. Project and direnv roots
stay in place. Nix garbage collection then removes unreachable store paths.
