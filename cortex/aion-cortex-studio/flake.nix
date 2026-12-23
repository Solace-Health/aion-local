{
  description = "aion-cortex-studio: a Glamorous Toolkit client for agent sessions";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # The VM builder is taken as the binary upstream releases, and only the
      # one for this system is pinned here.
      systems = [ "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # What upstream's build asks to find on the path. The C compiler is left
      # out on purpose: the build is written against Apple's command line
      # tools, and finds libclang there too.
      buildTools =
        pkgs: with pkgs; [
          cargo
          rustc
          cmake
          ninja
          pkg-config
          gnumake
          perl
          python3
          git
          curl
          unzip
        ];
    in
    {
      packages = forAllSystems (pkgs: rec {
        gtoolkit-vm-builder = pkgs.callPackage ./nix/gtoolkit-vm-builder.nix { };
        build-gtoolkit-vm = pkgs.callPackage ./nix/build-gtoolkit-vm.nix {
          inherit gtoolkit-vm-builder;
          buildTools = buildTools pkgs;
        };
        assemble-image = pkgs.callPackage ./nix/assemble-image.nix { };
      });

      apps = forAllSystems (pkgs: {
        assemble-image = {
          type = "app";
          program = "${
            self.packages.${pkgs.stdenv.hostPlatform.system}.assemble-image
          }/bin/assemble-image";
        };
        build-vm = {
          type = "app";
          program = "${
            self.packages.${pkgs.stdenv.hostPlatform.system}.build-gtoolkit-vm
          }/bin/build-gtoolkit-vm";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = buildTools pkgs ++ [
            self.packages.${pkgs.stdenv.hostPlatform.system}.gtoolkit-vm-builder
            self.packages.${pkgs.stdenv.hostPlatform.system}.build-gtoolkit-vm
            self.packages.${pkgs.stdenv.hostPlatform.system}.assemble-image
          ];
        };
      });
    };
}
