{
  pkgs ? import <nixpkgs> { },
  ...
}:
{
  default = pkgs.mkShell {
    nativeBuildInputs = with pkgs; [
      home-manager
      git
    ];
  };
}
