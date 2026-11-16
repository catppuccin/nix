{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.micro;
  enable = config.catppuccin.enable && cfg.enable && config.programs.micro.enable;

  themePath =
    "catppuccin-${cfg.flavor}" + lib.optionalString cfg.transparent "-transparent" + ".micro";
in

{
  options.catppuccin.micro =
    catppuccinLib.mkCatppuccinOption {
      name = "micro";
      terminalColorsSupport = true;
    }
    // {
      transparent = lib.mkEnableOption "transparent version of flavor";
    };

  config = lib.mkMerge [
    (lib.mkIf enable {
      programs.micro = {
        settings = {
          colorscheme = lib.removeSuffix ".micro" themePath;
        };
      };

      xdg.configFile = {
        "micro/colorschemes/${themePath}".source = "${sources.micro}/${themePath}";
      };
    })

    # The default colorscheme uses fixed 256 colors meant for a dark background,
    # while the built-in `simple` one only uses the terminal colors
    (lib.mkIf (catppuccinLib.useTerminalColors cfg && config.programs.micro.enable) {
      programs.micro.settings.colorscheme = lib.mkDefault "simple";
    })
  ];
}
