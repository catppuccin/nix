{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.rio;
  enable = config.catppuccin.enable && cfg.enable && config.programs.rio.enable;

  themeName = flavor: "catppuccin-${flavor}";
  themeFile = flavor: "${sources.rio}/${themeName flavor}.toml";
in

{
  options.catppuccin.rio = catppuccinLib.mkCatppuccinOption {
    name = "rio";
    darkLightSupport = true;
  };

  config = lib.mkMerge [
    (lib.mkIf (config.catppuccin.enable && cfg.enable && cfg.lightFlavor == cfg.darkFlavor) {
      programs.rio = {
        settings = lib.importTOML (themeFile cfg.darkFlavor);
      };
    })

    # rio follows the system color scheme between these themes
    (lib.mkIf (enable && cfg.lightFlavor != cfg.darkFlavor) {
      xdg.configFile = {
        "rio/themes/${themeName cfg.darkFlavor}.toml".source = themeFile cfg.darkFlavor;
        "rio/themes/${themeName cfg.lightFlavor}.toml".source = themeFile cfg.lightFlavor;
      };

      programs.rio.settings.adaptive-theme = {
        dark = themeName cfg.darkFlavor;
        light = themeName cfg.lightFlavor;
      };
    })
  ];
}
