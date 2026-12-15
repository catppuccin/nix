{ catppuccinLib }:
{
  config,
  lib,
  options,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.herdr;
  enable = config.catppuccin.enable && cfg.enable && config.programs.herdr.enable;

  palette = lib.importJSON "${sources.palette}/palette.json";

  # herdr ships Mocha and Latte themes
  themeName = flavor: if flavor == "latte" then "catppuccin-latte" else "catppuccin";

  # Colors applied on top of the built-in theme. Frappé and Macchiato start
  # from the Mocha theme, so they set all of its colors, mapped to the palette
  # like herdr does for Mocha
  colors =
    flavor:
    let
      hex = name: palette.${flavor}.colors.${name}.hex;
    in
    {
      accent = hex cfg.accent;
    }
    // lib.optionalAttrs (themeName flavor == "catppuccin" && flavor != "mocha") {
      panel_bg = hex "mantle";
      active_row_bg = hex "base";
      selection_bg = hex "surface0";
      surface0 = hex "surface0";
      surface1 = hex "surface1";
      surface_dim = hex "base";
      overlay0 = hex "overlay0";
      overlay1 = hex "overlay1";
      text = hex "text";
      subtext0 = hex "subtext0";
      mauve = hex "mauve";
      green = hex "green";
      yellow = hex "yellow";
      red = hex "red";
      blue = hex "blue";
      teal = hex "teal";
      peach = hex "peach";
    };
in

{
  options.catppuccin.herdr = catppuccinLib.mkCatppuccinOption {
    name = "herdr";
    accentSupport = true;
    darkLightSupport = true;
  };

  # `programs.herdr` isn't available in older home-manager releases
  config = lib.optionalAttrs (options.programs ? herdr) {
    programs.herdr.settings.theme = lib.mkIf enable (
      if cfg.lightFlavor == cfg.darkFlavor then
        {
          name = themeName cfg.darkFlavor;
          custom = colors cfg.darkFlavor;
        }
      else
        # herdr switches between these when the terminal reports a color
        # scheme change, and uses the dark one when it doesn't report one
        {
          name = themeName cfg.darkFlavor;
          auto_switch = true;
          dark_name = themeName cfg.darkFlavor;
          light_name = themeName cfg.lightFlavor;
          custom = {
            dark = colors cfg.darkFlavor;
            light = colors cfg.lightFlavor;
          };
        }
    );
  };
}
