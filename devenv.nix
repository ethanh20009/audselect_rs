{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  audselect_rs = config.languages.rust.import ./. {};
in {
  languages.rust.enable = true;

  outputs = {
    # The name 'default' is a convention for the primary package.
    # You could also name it 'my-rust-app = my-rust-app;'.
    default = audselect_rs;
  };

  packages = [
    pkgs.alsa-lib
  ];
}
