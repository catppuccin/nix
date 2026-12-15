{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.gitui;
in

{
  options.catppuccin.gitui = catppuccinLib.mkCatppuccinOption {
    name = "gitui";
    terminalColorsSupport = true;
  };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.gitui.theme = builtins.path {
      name = "${cfg.flavor}.ron";
      path = "${sources.gitui}/catppuccin-${cfg.flavor}.ron";
    };
  };
}
