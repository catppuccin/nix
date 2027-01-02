{ catppuccinLib }:
{ config, lib, ... }:
let
  cfg = config.catppuccin.vivid;
in
{
  options.catppuccin.vivid = catppuccinLib.mkCatppuccinOption {
    name = "vivid";
    terminalColorsSupport = true;
  };

  config = lib.mkMerge [
    (lib.mkIf (config.catppuccin.enable && cfg.enable) {
      programs.vivid.activeTheme = "catppuccin-${cfg.flavor}";
    })

    # vivid generates its default theme with fixed true colors, while the
    # built-in `ansi` theme only uses the 16 terminal colors
    (lib.mkIf (catppuccinLib.useTerminalColors cfg) {
      programs.vivid.activeTheme = lib.mkDefault "ansi";
    })
  ];
}
