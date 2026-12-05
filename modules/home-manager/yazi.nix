{ catppuccinLib }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.yazi;
  enable = config.catppuccin.enable && cfg.enable && config.programs.yazi.enable;

  tomlFormat = pkgs.formats.toml { };

  flavors = lib.unique [
    cfg.darkFlavor
    cfg.lightFlavor
  ];

  themeFile = flavor: "${sources.yazi}/${flavor}/catppuccin-${flavor}-${cfg.accent}.toml";
  tmTheme = flavor: "${sources.bat}/Catppuccin ${lib.toSentenceCase flavor}.tmTheme";
  flavorName = flavor: "catppuccin-${flavor}";
in

{
  options.catppuccin.yazi = catppuccinLib.mkCatppuccinOption {
    name = "yazi";
    accentSupport = true;
    darkLightSupport = true;
  };

  config = lib.mkIf enable {
    xdg.configFile = lib.mkMerge (
      [
        {
          "yazi/theme.toml".source =
            if cfg.lightFlavor == cfg.darkFlavor then
              themeFile cfg.darkFlavor
            else
              # yazi picks one of these flavors based on the terminal background
              tomlFormat.generate "yazi-theme.toml" {
                flavor = {
                  dark = flavorName cfg.darkFlavor;
                  light = flavorName cfg.lightFlavor;
                };
              };
        }
      ]
      ++ map (flavor: {
        # Referenced by `mgr.syntect_theme` in the theme
        "yazi/Catppuccin-${flavor}.tmTheme".source = tmTheme flavor;
      }) flavors
      ++ lib.optionals (cfg.lightFlavor != cfg.darkFlavor) (
        map (flavor: {
          "yazi/flavors/${flavorName flavor}.yazi/flavor.toml".source = themeFile flavor;
          "yazi/flavors/${flavorName flavor}.yazi/tmtheme.xml".source = tmTheme flavor;
        }) flavors
      )
    );
  };
}
