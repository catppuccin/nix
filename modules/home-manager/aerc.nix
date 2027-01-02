{ catppuccinLib }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.aerc;
  enable = config.catppuccin.enable && cfg.enable && config.programs.aerc.enable;

  themeName = "catppuccin-${cfg.flavor}";

  # NOTE: Same directory as Home Manager's aerc module uses
  configDirectory =
    if pkgs.stdenv.hostPlatform.isDarwin && !config.xdg.enable then
      "Library/Preferences/aerc"
    else
      "${config.xdg.configHome}/aerc";
in

{
  options.catppuccin.aerc = catppuccinLib.mkCatppuccinOption { name = "aerc"; };

  config = lib.mkIf enable {
    # Not set through `programs.aerc.stylesets`, since that only accepts the
    # content of the file, and reading it would require IFD.
    home.file."${configDirectory}/stylesets/${themeName}".source = "${sources.aerc}/${themeName}";

    programs.aerc = {
      extraConfig = {
        ui = {
          styleset-name = themeName;
          border-char-vertical = "│";
          border-char-horizontal = "─";
        };
      };
    };
  };
}
