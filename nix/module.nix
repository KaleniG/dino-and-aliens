# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.dino-and-aliens;
in
{
  options.programs.dino-and-aliens = {
    enable = lib.mkEnableOption "Dino and Aliens (2004) under Wine. The game itself is installed afterwards, with `dino-and-aliens install`";

    wineFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/DinoAndAliens";
      description = "The Wine folder the game is installed in. null means ~/.local/share/dino-and-aliens/wine.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) wineFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.dino-and-aliens) wineFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
