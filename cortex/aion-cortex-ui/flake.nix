{
  description = "aion-cortex-ui: a Pharo client for agent sessions";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # nixpkgs packages the Pharo VM for Linux only, so the macOS build lives
      # here. The Linux VM in nixpkgs is too old for current images and is not
      # used.
      packages = forAllSystems (
        pkgs:
        nixpkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          pharo-vm = pkgs.callPackage ./nix/pharo-vm.nix { };
        }
      );

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = nixpkgs.lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
            self.packages.${pkgs.stdenv.hostPlatform.system}.pharo-vm
          ];
        };
      });
    };
}
