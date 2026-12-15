{ catppuccinLib }:
{
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (config.catppuccin) sources;

  cfg = config.catppuccin.lazygit;
  enable = config.catppuccin.enable && cfg.enable && config.programs.lazygit.enable;

  # NOTE: On MacOS specifically, lazygit expects its configuration to be in
  # `~/Library/Application Support` when not using XDG
  enableXdgConfig = !pkgs.stdenv.hostPlatform.isDarwin || config.xdg.enable;

  configDirectory =
    if enableXdgConfig then
      config.xdg.configHome
    else
      "${config.home.homeDirectory}/Library/Application Support";
  configFile = "${configDirectory}/lazygit/config.yml";

  themeFile = flavor: "${sources.lazygit}/${flavor}/${cfg.accent}.yml";

  # lazygit applies these over `gui.theme` depending on whether the terminal
  # background is dark or light, and switches when the terminal does
  darkLightThemeFile =
    pkgs.runCommand "catppuccin-lazygit-${cfg.darkFlavor}-${cfg.lightFlavor}-${cfg.accent}.yml"
      { nativeBuildInputs = [ pkgs.yq ]; }
      ''
        yq -y -s '{gui: {darkTheme: .[0].gui.theme, lightTheme: .[1].gui.theme}}' \
          ${themeFile cfg.darkFlavor} ${themeFile cfg.lightFlavor} > $out
      '';
in

{
  options.catppuccin.lazygit = catppuccinLib.mkCatppuccinOption {
    name = "lazygit";
    accentSupport = true;
    darkLightSupport = true;
  };

  config = lib.mkIf enable {
    home.sessionVariables =
      let
        configFiles = [
          (if cfg.lightFlavor == cfg.darkFlavor then themeFile cfg.darkFlavor else "${darkLightThemeFile}")
        ]
        ++ lib.optional (config.programs.lazygit.settings != { }) configFile;
      in
      {
        # Ensure that the default config file is still sourced
        LG_CONFIG_FILE = lib.concatStringsSep "," configFiles;
      };
  };
}
