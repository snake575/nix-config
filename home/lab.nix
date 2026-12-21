{ lib, ... }:

{
  imports = [ ./lab-git-signing.nix ];

  # This VM has no SSH key for GitHub, and the owner's personal key is never
  # forwarded here. Git authenticates over HTTPS through gh's token, so clones
  # made by gh must use HTTPS too.
  programs.gh.settings.git_protocol = lib.mkForce "https";

  # The VM is headless. Ubuntu's Chrome profile allows sandboxed user namespaces.
  targets.genericLinux.gpu.enable = false;
  home.sessionVariables.AGENT_BROWSER_EXECUTABLE_PATH = "/usr/bin/google-chrome";

  # Noninteractive SSH sessions miss the system's interactive Zsh initialization.
  programs.zsh.envExtra = ''
    if ! command -v nix >/dev/null && [[ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
      source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
    fi
  '';
}
