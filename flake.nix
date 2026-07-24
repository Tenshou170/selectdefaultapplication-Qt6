{
  description = "Modern Qt6 GUI tool for managing default applications on Linux";

  nixConfig = {
    extra-substituters = [ "https://sda-qt6.cachix.org" ];
    extra-trusted-public-keys = [ "sda-qt6.cachix.org-1:f+mZPJwYQKpzaAdGWj2DfdHV5uEjnYx1ZoAWfZfEGoA=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    let
      perSystem = flake-utils.lib.eachDefaultSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pkg = pkgs.qt6.callPackage ./nix/package.nix { };
        in
        {
          packages = {
            default = pkg;
            sda-qt6 = pkg;
            selectdefaultapplication-qt6 = pkg;
          };

          apps.default = flake-utils.lib.mkApp {
            drv = pkg;
            name = "sda-qt6";
          };

          checks = {
            default = pkg;
          };

          formatter = pkgs.nixfmt-rfc-style;

          devShells.default = pkgs.mkShell {
            inputsFrom = [ pkg ];
            buildInputs = [
              pkgs.gdb
              pkgs.clang-tools
              pkgs.ninja
              pkgs.nixfmt-rfc-style
            ];

            shellHook = ''
              echo "SelectDefaultApplication-Qt6 development environment"
            '';
          };
        });
    in
    perSystem // {
      overlays = {
        default = final: prev: {
          selectdefaultapplication-qt6 = final.qt6.callPackage ./nix/package.nix { };
          sda-qt6 = final.selectdefaultapplication-qt6;
        };
      };

      homeManagerModules.default = { config, lib, pkgs, ... }:
        let
          cfg = config.programs.sda-qt6;
        in
        {
          options.programs.sda-qt6 = {
            enable = lib.mkEnableOption "Select Default Application (Qt6)";
            package = lib.mkOption {
              type = lib.types.package;
              default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
              description = "The sda-qt6 package to install.";
            };
          };

          config = lib.mkIf cfg.enable {
            home.packages = [ cfg.package ];
          };
        };
    };
}


