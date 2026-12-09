{ catppuccinLib }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.fish;
  enable = config.catppuccin.enable && cfg.enable && config.programs.fish.enable;

  staticTheme = flavor: "${sources.fish}/static/catppuccin-${flavor}.theme";

  themeName =
    if cfg.lightFlavor == cfg.darkFlavor then
      "catppuccin-${cfg.darkFlavor}"
    else
      "catppuccin-${cfg.darkFlavor}-${cfg.lightFlavor}";

  # fish picks a section based on the color scheme reported by the terminal,
  # and falls back to `[unknown]` when it doesn't report one. This follows the
  # layout of the upstream dynamic themes, which only pair a flavor with latte
  themeFile =
    if cfg.lightFlavor == cfg.darkFlavor then
      staticTheme cfg.darkFlavor
    else
      pkgs.runCommand "${themeName}.theme" { } ''
        section() {
          printf '\n[%s]\n' "$1"
          # skip the name and url header
          tail -n +4 "$2"
        }

        {
          printf "# name: 'Catppuccin %s / %s'\n" \
            ${lib.escapeShellArg (catppuccinLib.mkFlavorName cfg.darkFlavor)} \
            ${lib.escapeShellArg (catppuccinLib.mkFlavorName cfg.lightFlavor)}
          printf "# url: 'https://github.com/catppuccin/fish'\n"
          section light ${staticTheme cfg.lightFlavor}
          section dark ${staticTheme cfg.darkFlavor}
          section unknown ${staticTheme cfg.darkFlavor}
        } > $out
      '';
in

{
  options.catppuccin.fish = catppuccinLib.mkCatppuccinOption {
    name = "fish";
    darkLightSupport = true;
  };

  config = lib.mkIf enable {
    xdg.configFile."fish/themes/${themeName}.theme".source = themeFile;

    programs.fish.shellInit = ''
      fish_config theme choose "${themeName}"
    '';
  };
}
