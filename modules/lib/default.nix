{
  options,
  config,
  lib,
  pkgs,
  ...
}:

let
  inherit (lib)
    flip
    importJSON
    mkEnableOption
    mkOption
    optionalAttrs
    types
    toSentenceCase
    ;

  inherit (lib.modules) importApply;

  inherit (pkgs)
    runCommand
    ;
in

lib.makeExtensible (ctp: {
  types = {
    flavor = types.enum [
      "latte"
      "frappe"
      "macchiato"
      "mocha"
    ];

    accent = types.enum [
      "blue"
      "flamingo"
      "green"
      "lavender"
      "maroon"
      "mauve"
      "peach"
      "pink"
      "red"
      "rosewater"
      "sapphire"
      "sky"
      "teal"
      "yellow"
    ];
  };

  /**
    Capitalize the first letter in a string, and change the final "e" into "é" if the
    original string is "frappe"

    # Example

    ```nix
    mkFlavorName "frappe"
    => "Frappé"
    ```

    # Type

    ```
    mkFlavorName :: String -> String
    ```

    # Arguments

    - [str] String to capitalize
  */
  mkFlavorName = str: if str == "frappe" then "Frappé" else toSentenceCase str;

  /**
    Reads a YAML file

    # Example

    ```nix
    importYAML ./file.yaml
    ```

    # Type

    ```
    importYAML :: Path -> Any
    ```

    # Arguments

    - [path] Path to YAML file
  */
  importYAML =
    path:
    importJSON (
      runCommand "converted.json" { nativeBuildInputs = [ pkgs.yj ]; } ''
        yj < ${path} > $out
      ''
    );

  /**
    Reads an INI file

    # Example

    ```nix
    importINI ./file.ini
    ```

    # Type

    ```
    importINI :: Path -> Any
    ```

    # Arguments

    - [path] Path to INI file
  */
  importINI =
    path:
    importJSON (
      runCommand "converted.json" { nativeBuildInputs = [ pkgs.jc ]; } ''
        jc --ini < ${path} > $out
      ''
    );

  /**
    Reads a raw INI file

    # Example

    ```nix
    importINIRaw ./file.ini
    ```

    # Type

    ```
    importINIRaw :: Path -> Any
    ```

    # Arguments

    - [path] Path to INI file
  */
  importINIRaw =
    path:
    importJSON (
      runCommand "converted.json" { nativeBuildInputs = [ pkgs.jc ]; } ''
        jc --ini -r < ${path} > $out
      ''
    );

  /**
    Creates an attribute set of standard Catppuccin module options

    # Example

    ```
    mkCatppuccinOption { name = "myProgram"; }
    ```

    # Type

    ```
    mkCatppuccinOption :: AttrSet -> AttrSet
    ```

    # Arguments

    - [name] Name of the module
    - [useGlobalEnable] Whether to enable the module by default when `catppuccin.enable` is set (recommended, defaults to `true`)
    - [default] Default `enable` option value (defaults to `if useGlobalEnable then config.catppuccin.autoEnable else false`)
    - [defaultText] Default `enable` option text (automatic if `null`, defaults to `if useGlobalEnable then "config.catppuccin.autoEnable" else null`)
    - [accentSupport] Add an `accent` option (defaults to `false`)
    - [darkLightSupport] Add `lightFlavor` and `darkFlavor` options, for ports that can switch between a light and a dark theme (defaults to `false`)
    - [flavorOption] The port's `flavor` option, used by `lightFlavor` and `darkFlavor` (defaults to `options.catppuccin.${name}.flavor`)
    - [terminalColorsSupport] Whether the program can use the terminal's ANSI colors instead, which disables the port by default when `catppuccin.useTerminalColors` is set (defaults to `false`)
  */
  mkCatppuccinOption =
    {
      name,
      useGlobalEnable ? true,
      default ?
        if useGlobalEnable then
          (
            if
              (
                (lib.versionAtLeast ctp.getModuleRelease "27.05")
                || (options.catppuccin.autoEnable.highestPrio != 1500)
              )
            then
              config.catppuccin.autoEnable
            else
              config.catppuccin.enable
          )
        else
          false,
      defaultText ? if useGlobalEnable then "catppuccin.autoEnable" else null,
      accentSupport ? false,
      darkLightSupport ? false,
      flavorOption ? options.catppuccin.${name}.flavor,
      terminalColorsSupport ? false,
    }:

    {
      enable =
        mkEnableOption "Catppuccin theme for ${name}"
        // (
          if terminalColorsSupport then
            {
              default = default && !config.catppuccin.useTerminalColors;
            }
            // optionalAttrs (defaultText != null) {
              defaultText = "${defaultText} && !catppuccin.useTerminalColors";
            }
          else
            {
              inherit default;
            }
            // optionalAttrs (defaultText != null) { inherit defaultText; }
        );

      flavor = mkOption {
        type = ctp.types.flavor;
        default = config.catppuccin.flavor;
        defaultText = "catppuccin.flavor";
        description = "Catppuccin flavor for ${name}";
      };
    }
    // optionalAttrs accentSupport {
      accent = mkOption {
        type = ctp.types.accent;
        default = config.catppuccin.accent;
        defaultText = "catppuccin.accent";
        description = "Catppuccin accent for ${name}";
      };
    }
    // optionalAttrs darkLightSupport (
      let
        # A flavor set on the port wins over the global light/dark flavor, which
        # wins over the global flavor. This keeps existing
        # `catppuccin.<port>.flavor` settings working.
        mkVariantOption =
          variant:
          let
            global = "${variant}Flavor";
          in
          mkOption {
            type = ctp.types.flavor;
            default =
              if flavorOption.highestPrio == 1500 && config.catppuccin.${global} != null then
                config.catppuccin.${global}
              else
                flavorOption.value;
            defaultText = "the flavor of ${name} if set, otherwise catppuccin.${global} if not null, otherwise catppuccin.flavor";
            description = "Catppuccin ${variant} flavor for ${name}";
          };
      in
      {
        darkFlavor = mkVariantOption "dark";
        lightFlavor = mkVariantOption "light";
      }
    );

  /**
    Whether a port created with `terminalColorsSupport` should set its
    program to an ANSI color scheme, which follows the terminal colors

    # Example

    ```
    mkIf (useTerminalColors config.catppuccin.btop) { ... }
    ```

    # Type

    ```
    useTerminalColors :: AttrSet -> Bool
    ```

    # Arguments

    - [cfg] The port's options
  */
  useTerminalColors =
    cfg: config.catppuccin.enable && config.catppuccin.useTerminalColors && !cfg.enable;

  /**
    Returns the current release version of nixos or home-manager.
    Throws an evaluation error if neither are found

    # Example

    ```nix
    getModuleRelease
    => "24.11"
    ```

    # Type

    ```
    getModuleRelease :: String
    ```
  */
  getModuleRelease =
    config.home.version.release or config.system.nixos.release or config.system.darwinRelease
      or (throw "Couldn't determine release version!");

  /**
    Imports the given modules with the current library

    # Example

    ```nix
    applyToModules [ ./module.nix ]
    => [ { ... } ]
    ```

    # Type

    ```
    applyToModules :: [ Module ] -> [ Module ]
    ```

    # Arguments

    - [modules] Modules to import
    ```
  */
  applyToModules = map (flip importApply { catppuccinLib = ctp; });
})
