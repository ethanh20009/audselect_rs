{
  description = "A simple ALSA audio selector in Rust";

  # 1. Define all external dependencies here
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable"; # Or a specific release
    flake-utils.url = "github:numtide/flake-utils";
  };

  # 2. Define what your project provides
  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
  # This makes it easy to define packages for different systems (linux, macos, etc.)
    flake-utils.lib.eachDefaultSystem (
      system: let
        # Use the nixpkgs for the specific system (e.g., x86_64-linux)
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        # This is the package you can build or install
        packages.audselect_rs = pkgs.rustPlatform.buildRustPackage rec {
          pname = "audselect_rs";
          version = "0.1";

          # The 'src' is now the flake's own directory
          src = self;

          # We still need the dependencies for the build
          nativeBuildInputs = [pkgs.pkg-config];
          buildInputs = [pkgs.alsa-lib];

          # You'll need to generate this once with 'nix-build --argstr crateName audselect_rs'
          # or a similar command, but it's often more stable than the git hash.
          # For now, let's assume you've generated it.
          cargoLock.lockFile = ./Cargo.lock;
        };

        # A default package to build when you run 'nix build'
        packages.default = self.packages.${system}.audselect_rs;

        # Let users run the app directly with 'nix run'
        apps.default = {
          type = "app";
          program = "${self.packages.${system}.audselect_rs}/bin/audselect_rs";
        };
      }
    );
}
