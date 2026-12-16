{
  config,
  lib,
  pkgs,
  ...
}:

{
  # nh: nix helper CLI
  programs.nh = {
    enable = true;
    clean.enable = true;
    # Keep rollback points and leave project-owned roots to their worktrees.
    clean.extraArgs = [
      "--keep-since"
      "7d"
      "--keep"
      "3"
      "--no-gcroots"
      "--no-direnv"
    ];
    homeFlake = "${config.home.homeDirectory}/.config/home-manager";
  };

  home.shellAliases.nix-clean = "nh clean user ${lib.escapeShellArgs config.programs.nh.clean.extraArgs}";

  # The systemd user manager doesn't inherit the login shell's Nix PATH.
  systemd.user.services.nh-clean = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    Service.Environment = [ "PATH=/nix/var/nix/profiles/default/bin:/usr/bin:/bin" ];
  };
}
