{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.gh-dash;
  theme = "${sources.gh-dash}/${cfg.flavor}/catppuccin-${cfg.flavor}-${cfg.accent}.yml";
in

{
  options.catppuccin.gh-dash = catppuccinLib.mkCatppuccinOption {
    name = "gh-dash";
    terminalColorsSupport = true;
    accentSupport = true;
  };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.gh-dash = {
      settings.include = [ theme ];
    };
  };
}
