{ lib, pkgs, ... }:

{
  imports = [ ./default.nix ];

  targets.genericLinux.enable = true;
  # Leave host driver integration opt-in for the Linux fallback.
  targets.genericLinux.gpu.enable = lib.mkDefault false;

  home.packages = with pkgs; [
    # Codex sandboxing on Linux and WSL2 needs bwrap available on PATH.
    bubblewrap
  ];

  home.sessionPath = [
    "/home/linuxbrew/.linuxbrew/bin"
    "/home/linuxbrew/.linuxbrew/sbin"
  ];
}
