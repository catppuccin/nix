{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.btop;
  enable = config.catppuccin.enable && cfg.enable && config.programs.btop.enable;

  themeFile = "catppuccin_${cfg.flavor}.theme";
  theme = sources.btop + "/${themeFile}";
in

{
  options.catppuccin.btop = catppuccinLib.mkCatppuccinOption {
    name = "btop";
    terminalColorsSupport = true;
  };

  config = lib.mkMerge [
    (lib.mkIf enable {
      xdg.configFile = {
        "btop/themes/${themeFile}".source = theme;
      };

      programs.btop = {
        settings = {
          color_theme = themeFile;
        };
      };
    })

    # The default theme uses fixed colors meant for a dark background, while
    # the built-in TTY theme only uses the 16 terminal colors
    (lib.mkIf (catppuccinLib.useTerminalColors cfg && config.programs.btop.enable) {
      programs.btop.settings.color_theme = lib.mkDefault "TTY";
    })
  ];
}
