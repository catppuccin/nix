{ catppuccinLib }:
{
  config,
  lib,
  ...
}:
let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.broot;
  enable = config.catppuccin.enable && cfg.enable && config.programs.broot.enable;

  themeFile = flavor: "catppuccin-${flavor}-${cfg.accent}.hjson";
in
{
  options.catppuccin.broot = catppuccinLib.mkCatppuccinOption {
    name = "broot";
    accentSupport = true;
    darkLightSupport = true;
  };

  config = lib.mkIf enable {
    xdg.configFile = lib.mergeAttrsList (
      map
        (flavor: {
          "broot/skins/${themeFile flavor}".source = "${sources.broot}/${flavor}/${themeFile flavor}";
        })
        (
          lib.unique [
            cfg.darkFlavor
            cfg.lightFlavor
          ]
        )
    );

    # broot picks a skin based on the luma of the terminal background
    programs.broot = {
      settings = {
        imports = [
          {
            file = "skins/${themeFile cfg.lightFlavor}";
            luma = "light";
          }
          {
            file = "skins/${themeFile cfg.darkFlavor}";
            luma = [
              "dark"
              "unknown"
            ];
          }
        ];
      };
    };
  };
}
