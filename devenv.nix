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
    default = audselect_rs;
  };

  packages = [
    pkgs.alsa-lib
  ];
}
