{ catppuccinLib }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.foot;

  staticTheme = flavor: "${sources.foot}/static/catppuccin-${flavor}.ini";

  # The static themes only define `[colors-dark]`, so rename the section of the
  # light one. foot switches between the two with the `color-theme-*` key
  # bindings or SIGUSR1/SIGUSR2
  themeFile =
    if cfg.lightFlavor == cfg.darkFlavor then
      staticTheme cfg.darkFlavor
    else
      pkgs.runCommand "catppuccin-${cfg.darkFlavor}-${cfg.lightFlavor}.ini" { } ''
        {
          cat ${staticTheme cfg.darkFlavor}
          echo
          sed 's/^\[colors-dark\]$/[colors-light]/' ${staticTheme cfg.lightFlavor}
        } > $out
      '';
in

{
  options.catppuccin.foot = catppuccinLib.mkCatppuccinOption {
    name = "foot";
    darkLightSupport = true;
  };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.foot = {
      settings = {
        main.include = toString themeFile;
      };
    };
  };
}
