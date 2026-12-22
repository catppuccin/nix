{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.starship;
in

{
  options.catppuccin.starship = catppuccinLib.mkCatppuccinOption { name = "starship"; };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.starship = {
      presets = lib.mkBefore [ "${sources.starship}/${cfg.flavor}.toml" ];
      settings = {
        format = lib.mkDefault "$all";
        palette = "catppuccin_${cfg.flavor}";
      };
    };
  };
}
