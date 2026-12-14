{ lib, ... }:

{
  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autosuggestion.enable = true; # accept suggestions with right arrow

    # Let Oh My Zsh discover completions from user-installed CLIs.
    initContent = lib.mkOrder 550 ''
      if [[ -d "$HOME/.local/share/zsh/site-functions" ]]; then
        fpath+=("$HOME/.local/share/zsh/site-functions")
      fi
    '';

    oh-my-zsh = {
      enable = true;
      theme = "robbyrussell";
      plugins = [
        "git"
      ];
    };
  };
}
