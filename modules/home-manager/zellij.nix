{ catppuccinLib }:
{ config, lib, ... }:

let
  cfg = config.catppuccin.zellij;
  themeName = flavor: "catppuccin-${flavor}";
in

{
  options.catppuccin.zellij = catppuccinLib.mkCatppuccinOption {
    name = "zellij";
    darkLightSupport = true;
  };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.zellij = {
      settings = {
        theme = themeName cfg.darkFlavor;
      }
      # zellij switches between these when the terminal reports a color scheme change
      // lib.optionalAttrs (cfg.lightFlavor != cfg.darkFlavor) {
        theme_dark = themeName cfg.darkFlavor;
        theme_light = themeName cfg.lightFlavor;
      };
    };
  };
}
