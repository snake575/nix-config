{
  description = "Home Manager configuration of snake575";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/triplet";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      systems,
      ...
    }:
    let
      lib = nixpkgs.lib // home-manager.lib;
      forEachSystem = f: lib.genAttrs (import systems) (system: f pkgsFor.${system});
      pkgsFor = lib.genAttrs (import systems) (
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
        }
      );
    in
    {
      homeConfigurations = {
        snake575 = lib.homeManagerConfiguration {
          pkgs = pkgsFor.x86_64-linux;
          modules = [ ./home/linux.nix ];
        };
        "snake575@nomad-lab" = lib.homeManagerConfiguration {
          pkgs = pkgsFor.x86_64-linux;
          modules = [
            ./home/linux.nix
            ./home/lab.nix
          ];
        };
        "snake575@NOMAD-X670" = lib.homeManagerConfiguration {
          pkgs = pkgsFor.x86_64-linux;
          modules = [ ./home/wsl.nix ];
        };
        "snake575@NOMAD-MacBook" = lib.homeManagerConfiguration {
          pkgs = pkgsFor.aarch64-darwin;
          modules = [ ./home/macos.nix ];
        };
      };
      devShells = forEachSystem (pkgs: import ./shell.nix { inherit pkgs; });
      # flake check does not validate homeConfigurations unless exposed as checks.
      checks = forEachSystem (
        pkgs:
        lib.mapAttrs (_: home: home.activationPackage) (
          lib.filterAttrs (
            _: home: home.pkgs.stdenv.hostPlatform.system == pkgs.stdenv.hostPlatform.system
          ) self.homeConfigurations
        )
      );
    };
}
