{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.bat;

  themeName = flavor: "Catppuccin ${lib.toSentenceCase flavor}";
  mkTheme = flavor: {
    name = themeName flavor;
    value = {
      src = sources.bat;
      file = "${themeName flavor}.tmTheme";
    };
  };
in

{
  options.catppuccin.bat = catppuccinLib.mkCatppuccinOption {
    name = "bat";
    darkLightSupport = true;
  };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.bat = {
      config =
        if cfg.lightFlavor == cfg.darkFlavor then
          { theme = themeName cfg.darkFlavor; }
        else
          # bat picks one of these by querying the terminal background when
          # `theme` is left to its default of `auto`
          {
            theme-dark = themeName cfg.darkFlavor;
            theme-light = themeName cfg.lightFlavor;
          };

      themes = lib.listToAttrs (
        map mkTheme (
          lib.unique [
            cfg.darkFlavor
            cfg.lightFlavor
          ]
        )
      );
    };
  };
}
