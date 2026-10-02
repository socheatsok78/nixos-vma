{
  description = "A collections of NixOS VMA for Proxmox";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/release-26.05";
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;

      buildPlatforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      targetPlatforms = [
        "aarch64"
        "x86_64"
      ];

      toLinux = builtins.replaceStrings [ "darwin" ] [ "linux" ];

      forEachSystem = lib.genAttrs buildPlatforms;
      forAllSystems = lib.genAttrs lib.systems.flakeExposed;

      buildImage =
        {
          image,
          hostPlatform,
          buildPlatform,
        }:
        (image.extendModules {
          modules = [
            {
              nixpkgs = { inherit hostPlatform buildPlatform; };
            }
          ];
        }).config.system.build.image;
    in
    {
      packages = forEachSystem (
        system: nixpkgs.lib.filterAttrs (_: v: nixpkgs.lib.isDerivation v) self.legacyPackages.${system}
      );

      legacyPackages = forAllSystems (
        system:
        import ./packages.nix {
          pkgs = nixpkgs.legacyPackages.${system};
        }
      );

      # Development shells for all systems
      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              nixos-rebuild-ng
            ];
          };
        }
      );

      # nix fmt (experimental)
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
