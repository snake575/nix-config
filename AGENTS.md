# Local conventions

Global development runtimes are intentional everyday tools; projects own their
pinned environments in separate flakes.

Keep the [tools installed separately](docs/development-tools.md) and global
skills outside Home Manager activation. Keep private configuration out of
this public flake.

Use `nix flake check` for validation. Updating inputs and switching are
separate operations. A switch reapplies full Codex access without approval
prompts, so [back up writable settings](docs/development-tools.md#verification-and-recovery) first.

For WSL networking, Windows credentials, or host services on NOMAD-X670, read
[the host integration notes](docs/wsl.md) for the dependencies behind those choices.
