{pkgs ? import <nixpkgs> {}}:
pkgs.rustPlatform.buildRustPackage rec {
  pname = "audselect_rs";
  version = "0.1";
  cargoLock.lockFile = ./Cargo.lock;
  nativeBuildInputs = [pkgs.pkg-config];
  buildInputs = [pkgs.alsa-lib];
  src = pkgs.lib.cleanSource ./.;
}
