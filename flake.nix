{
  description = "A simple ALSA audio selector in Rust";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"; # Or a specific release
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        packages.audselect_rs = pkgs.rustPlatform.buildRustPackage rec {
          pname = "audselect_rs";
          version = "0.1";

          src = self;

          nativeBuildInputs = [pkgs.pkg-config];
          buildInputs = [pkgs.alsa-lib];

          cargoLock.lockFile = ./Cargo.lock;
        };

        packages.default = self.packages.${system}.audselect_rs;

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.audselect_rs}/bin/audselect_rs";
        };
      }
    );
}
