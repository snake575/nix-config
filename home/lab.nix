{ ... }:

{
  imports = [ ./lab-git-signing.nix ];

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
