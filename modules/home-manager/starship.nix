{ catppuccinLib }:
{
  config,
  lib,
  options,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.starship;

  supportsPresetPaths =
    (options.programs.starship ? presets) && (options.programs.starship.presets.type.check [ ./. ]);
in

{
  options.catppuccin.starship = catppuccinLib.mkCatppuccinOption { name = "starship"; };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.starship =
      if supportsPresetPaths then
        {
          presets = lib.mkBefore [ "${sources.starship}/${cfg.flavor}.toml" ];
          settings = {
            format = lib.mkDefault "$all";
            palette = "catppuccin_${cfg.flavor}";
          };
        }
      else
        {
          settings = {
            format = lib.mkDefault "$all";
            palette = "catppuccin_${cfg.flavor}";
          }
          // lib.importTOML "${sources.starship}/${cfg.flavor}.toml";
        };
  };
}
