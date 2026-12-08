{ catppuccinLib }:
{ config, lib, ... }:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.foliate;

  themeName = "catppuccin-${cfg.flavor}";
in

{
  options.catppuccin.foliate = catppuccinLib.mkCatppuccinOption { name = "foliate"; };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.foliate.settings."viewer/view".theme = "${themeName}.json";

    # Not set through `programs.foliate.themes`, since that only accepts a
    # whole store path or an attrset, and the latter would require IFD.
    xdg.configFile."com.github.johnfactotum.Foliate/themes/${themeName}.json".source =
      "${sources.foliate}/${themeName}.json";
  };
}
