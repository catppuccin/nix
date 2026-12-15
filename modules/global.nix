{ catppuccinModules }:
{
  options,
  config,
  lib,
  pkgs,
  ...
}:

let
  catppuccinLib = import ./lib {
    inherit
      options
      config
      lib
      pkgs
      ;
  };

  autoEnabledSet = options.catppuccin.autoEnable.highestPrio != 1500;

  enable =
    if ((lib.versionAtLeast catppuccinLib.getModuleRelease "27.05") || autoEnabledSet) then
      config.catppuccin.enable
    else
      true;

  minimumVersion = "26.05";
  isMinimumVersion = lib.versionAtLeast catppuccinLib.getModuleRelease minimumVersion;
in

{
  imports = catppuccinLib.applyToModules catppuccinModules;

  options.catppuccin = {
    enable = lib.mkEnableOption ''
      Catppuccin global toggle.

      If you intend for auto enrolling ports then you want to see
      {option}`catppuccin.autoEnable`
    '';

    autoEnable = lib.mkEnableOption "all Catppuccin integrations by default" // {
      default = config.catppuccin.enable;
      defaultText = "catppuccin.enable";
    };

    flavor = lib.mkOption {
      type = catppuccinLib.types.flavor;
      default = "mocha";
      description = "Global Catppuccin flavor";
    };

    darkFlavor = lib.mkOption {
      type = lib.types.nullOr catppuccinLib.types.flavor;
      default = null;
      description = "Global Catppuccin flavor for the dark theme of ports that support separate light and dark themes. When null, each port uses its own flavor";
    };

    lightFlavor = lib.mkOption {
      type = lib.types.nullOr catppuccinLib.types.flavor;
      default = null;
      description = "Global Catppuccin flavor for the light theme of ports that support separate light and dark themes. When null, each port uses its own flavor";
    };

    useTerminalColors =
      lib.mkEnableOption ''
        the terminal's ANSI colors for terminal programs that can't switch
        between a light and a dark theme.

        A single Catppuccin flavor would look out of place, or be hard to read,
        once the terminal switches to the other one. So their Catppuccin theme
        is disabled by default, and the ones whose default colors don't come
        from the terminal are set to an ANSI color scheme instead, so they
        follow the terminal. Set `catppuccin.<port>.enable` to keep the
        Catppuccin theme of a port.

        Enabled by default when the global light and dark flavors differ
      ''
      // {
        default =
          let
            inherit (config.catppuccin) flavor lightFlavor darkFlavor;
          in
          (if lightFlavor != null then lightFlavor else flavor)
          != (if darkFlavor != null then darkFlavor else flavor);
        defaultText = lib.literalExpression ''
          (if catppuccin.lightFlavor != null then catppuccin.lightFlavor else catppuccin.flavor)
          != (if catppuccin.darkFlavor != null then catppuccin.darkFlavor else catppuccin.flavor)
        '';
      };

    accent = lib.mkOption {
      type = catppuccinLib.types.accent;
      default = "mauve";
      description = "Global Catppuccin accent";
    };

    sources =
      let
        defaultSources = (import ../default.nix { inherit pkgs; }).packages;
      in
      lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = defaultSources;
        defaultText = "{ ... }";
        # HACK!
        # without this, overriding one source will delete all others. -@getchoo
        apply = lib.recursiveUpdate defaultSources;
        description = "Port sources used across all options";
      };

    cache.enable = lib.mkEnableOption "the usage of Catppuccin's binary cache";

    enableReleaseCheck = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        This option is used to determine wether to check the
        Nixpkgs/NixOS/home-manager release version and create a eval warning if
        the version does not match catppuccin/nix's minimum supported version.
      '';
    };
  };

  config = lib.mkIf enable {
    warnings =
      lib.optionals (config.catppuccin.enableReleaseCheck && !isMinimumVersion) [
        "catppuccin/nix will soon require version ${minimumVersion} of Nixpkgs/NixOS/home-manager."
      ]
      ++ lib.optionals (!autoEnabledSet) [
        ''
          catppuccin/nix will soon auto enroll ports using
          `catppuccin.autoEnable` and `catppuccin.enable` will act as a global
          toggle to disable all ports and catppuccin modifications.

          you can supress this warning by explicitly setting
          `catppuccin.autoEnable` to match your current value of
          `catppuccin.enable` and change `catppuccin.enable` to true
        ''
      ];

    assertions = lib.mkIf (!config.catppuccin.enableReleaseCheck) [
      {
        assertion = isMinimumVersion;
        message = "catppuccin/nix requires version ${minimumVersion} of Nixpkgs/NixOS/home-manager.";
      }
    ];

    nix.settings = lib.mkIf config.catppuccin.cache.enable {
      extra-substituters = [ "https://catppuccin.cachix.org" ];
      extra-trusted-public-keys = [
        "catppuccin.cachix.org-1:noG/4HkbhJb+lUAdKrph6LaozJvAeEEZj4N732IysmU="
      ];
    };
  };
}
