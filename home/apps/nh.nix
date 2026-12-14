{ config, ... }:

{
  # nh: nix helper CLI
  programs.nh = {
    enable = true;
    # Linux nh-clean.service still lacks a Nix-aware PATH.
    clean.enable = false;
    # Pass each argument explicitly on both systemd and launchd.
    clean.extraArgs = [
      "--keep-since"
      "7d"
      "--keep"
      "3"
    ];
    homeFlake = "${config.home.homeDirectory}/.config/home-manager";
  };
}
