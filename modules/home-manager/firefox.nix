{ catppuccinLib }:
{
  config,
  pkgs,
  lib,
  ...
}:
let
  inherit (lib)
    attrNames
    foldl'
    hasAttr
    importJSON
    toSentenceCase
    mapAttrs
    mkIf
    mkOption
    optional
    getAttrFromPath
    setAttrByPath
    types
    ;

  inherit (config.catppuccin) sources;
  themes = importJSON "${sources.firefox}/themes.json";

  mkFirefoxModule =
    {
      name,
      prettyName ? toSentenceCase name,
      hmModulePath ? [
        "programs"
        name
      ],
    }:
    let
      modulePath = [
        "catppuccin"
        name
      ];

      getAttrStringFromPath = lib.concatStringsSep ".";

      cfg = getAttrFromPath modulePath config;
      firefoxCfg = getAttrFromPath hmModulePath config;

      extensionIds = {
        frappe = {
          blue = "{0f28d17a-46f0-4fe1-8696-1676de0a87f2}";
          flamingo = "{cb69ead4-b74b-4efa-a49b-8d921eca8947}";
          green = "{106ca6d4-1fbf-4665-b968-88a3ff31de3a}";
          lavender = "{5ee380f7-abda-467c-ae9a-d30bf8f0d1d6}";
          maroon = "{d2b153b6-07ae-46ea-8f79-cae317fd8be0}";
          mauve = "{5630de1f-49cb-41ef-934d-2343026b25a5}";
          peach = "{89d0f64f-9088-4b50-861e-35c50c0ef909}";
          pink = "{b6129aa9-e45d-4280-aac8-3654e9d89d21}";
          red = "{32577cb5-8803-4b2b-8d9c-f962ef0ce277}";
          rosewater = "{d39d5a2f-2f99-4744-b904-793881cbc306}";
          sapphire = "{c52d6318-7734-4ac5-a909-2f12b0f0f3b1}";
          sky = "{c7cf6786-24b7-4bd2-ae71-b985fcc98f20}";
          teal = "{615b2812-7ab8-4ea5-bb8a-c62bf4b1a4b1}";
          yellow = "{0146c14f-d2b3-4b1e-8e93-7cb301c231fc}";
        };
        latte = {
          blue = "{68f3538d-3881-45f4-aa73-288b010b39a1}";
          flamingo = "{80a64fa5-f058-482c-a2fc-ec0c329a5910}";
          green = "{98439b1c-46b2-4e72-8b58-7b996112f199}";
          lavender = "{bc6fdbef-4c18-4967-9899-7803fdcaf3b4}";
          maroon = "{1f6e25ab-cdbe-4a7a-90fb-911ced38df69}";
          mauve = "{c827c446-3d00-4160-a992-3ebcbe6d81a6}";
          peach = "{6ea607a1-ee07-4f56-8349-5a257725b6c9}";
          pink = "{7f327fa3-57ad-4f5a-a638-0c8620df3cad}";
          red = "{7d4f99bc-5b1c-4e97-b1c1-cae24282eb71}";
          rosewater = "{42698af3-f4a0-4864-8a72-236e99d30345}";
          sapphire = "{fe7fd83c-01c2-4de1-b055-fdcc122e94fb}";
          sky = "{0711a452-8a57-4697-9ee2-5161fc77fe89}";
          teal = "{556ffa71-63b9-4ab8-822d-feb18097f961}";
          yellow = "{fbf67366-a9d5-40fb-aa10-5e2eb7d74d08}";
        };
        macchiato = {
          blue = "{d49033ac-8969-488c-afb0-5cdb73957f41}";
          flamingo = "{03f8dbf5-5054-44b3-9443-4bb24d981e90}";
          green = "{5dff4698-8117-41cd-8377-de57f671d736}";
          lavender = "{15cb5e64-94bd-41aa-91cf-751bb1a84972}";
          maroon = "{4c302124-e622-4a6a-9a9e-55ffde4e80a9}";
          mauve = "{998d0435-a079-4dcc-ad24-7333b3463bca}";
          peach = "{4dfd877b-8072-4d5b-b271-768bbdc78e53}";
          pink = "{e554e180-24a4-40a2-911d-bf48d5b1629c}";
          red = "{a5c9c2ff-855c-4c6e-a0f0-52e7c1b48a01}";
          rosewater = "{a5726845-3a00-4076-8601-b9b943dfcddc}";
          sapphire = "{32ff0ff3-110d-4c2e-9134-005bba3f1b64}";
          sky = "{5d96985c-7004-413b-bd17-3a0e334d898b}";
          teal = "{658bd4ed-c245-454a-8fd6-fd9de5e1b046}";
          yellow = "{b7582732-61a1-4708-b726-73691837fedd}";
        };
        mocha = {
          blue = "{2adf0361-e6d8-4b74-b3bc-3f450e8ebb69}";
          flamingo = "{49783482-0579-4c89-9b46-674b2c8d3c53}";
          green = "{f4363cd3-9ba9-453d-b2b2-66e6e1bafe73}";
          lavender = "{8446b178-c865-4f5c-8ccc-1d7887811ae3}";
          maroon = "{48a265ac-f603-4262-b0e7-2a55c159aaef}";
          mauve = "{76aabc99-c1a8-4c1e-832b-d4f2941d5a7a}";
          peach = "{3a271e29-2654-4dcc-9186-745deca0b17f}";
          pink = "{0a2d1098-69a9-4e98-a62c-a861766ac24d}";
          red = "{6f70b243-f2a4-4e65-ab41-4e75a6efb65a}";
          rosewater = "{5b78178f-135d-4df2-821f-1f289be7f348}";
          sapphire = "{b2e54022-c8a0-444f-8d7c-bc7282cadbd2}";
          sky = "{1ac25999-353e-49bf-a064-1d0690bb3ec9}";
          teal = "{409be3b6-54bf-47c8-83d2-9bd43e0730e3}";
          yellow = "{b99d94a7-f494-49b1-8dc1-face82d0a941}";
        };
      };

      mkProfileOptions =
        {
          forceDefault ? false,
          enableDefault ? null,
        }:
        catppuccinLib.mkCatppuccinOption (
          {
            inherit name;
            accentSupport = true;
          }
          // (lib.optionalAttrs (enableDefault != null) {
            default = enableDefault;
          })
        )
        // {
          force = mkOption {
            type = types.bool;
            default = forceDefault;
            description = "Forcibly override any existing configuration for Firefox Color.";
            example = true;
          };
        };
    in
    {
      options =
        (setAttrByPath modulePath (
          (mkProfileOptions { })
          // {
            mode = mkOption {
              type = types.enum [
                "firefox-color"
                "policy"
              ];
              default = "firefox-color";
              description = ''
                - `firefox-color`  - Configure the theme through the Firefox Color extension.
                - `policy`         - Install the theme as an extension through an enterprise policy.
              '';
              example = "policy";
            };
            extensionPolicies = mkOption {
              type = types.attrsOf (pkgs.formats.json { }).type;
              default = { };
              description = "Additional settings to include in the extension policy.";
              example.installation_mode = "force_installed";
            };
            profiles = mkOption {
              type = types.attrsOf (
                types.submodule {
                  options = mkProfileOptions {
                    enableDefault = cfg.enable;
                    forceDefault = cfg.force;
                  };
                  config = {
                    flavor = lib.mkDefault cfg.flavor;
                    accent = lib.mkDefault cfg.accent;
                  };
                }
              );
              default = mapAttrs (_: _: { }) firefoxCfg.profiles;
              defaultText = "<profiles declared in `${getAttrStringFromPath hmModulePath}.profiles`>";
              description = "Catppuccin settings for ${prettyName} profiles.";
            };
          }
        ))
        # home-manager browser config
        // (setAttrByPath hmModulePath {
          profiles = mkOption {
            type = types.attrsOf (
              types.submodule (
                { name, ... }:
                let
                  profile = cfg.profiles.${name} or { enable = false; };
                in
                {
                  config = mkIf (config.catppuccin.enable && profile.enable && cfg.mode == "firefox-color") {
                    extensions.settings."FirefoxColor@mozilla.com" = {
                      inherit (profile) force;
                      settings = {
                        firstRunDone = true;
                        theme = themes.${profile.flavor}.${profile.accent};
                      };
                    };
                  };
                }
              )
            );
          };
        });

      config = {
        warnings = foldl' (
          acc: name:
          acc
          ++
            optional (!(hasAttr name firefoxCfg.profiles))
              "${prettyName} profile '${name}' is defined in '${getAttrStringFromPath modulePath}', but not '${getAttrStringFromPath hmModulePath}'. This will have no effect."
        ) [ ] (attrNames cfg.profiles);
      }
      // setAttrByPath hmModulePath {
        policies = mkIf (cfg.enable && cfg.mode == "policy") {
          ExtensionSettings."${extensionIds.${cfg.flavor}.${cfg.accent}}" = {
            install_url = "https://github.com/catppuccin/firefox/releases/download/old/catppuccin_${cfg.flavor}_${cfg.accent}.xpi";
            installation_mode = "normal_installed";
          }
          // cfg.extensionPolicies;
        };
      };
    };
in
{
  imports = map mkFirefoxModule [
    { name = "firefox"; }
    {
      name = "librewolf";
      prettyName = "LibreWolf"; # W in LibreWolf is uppercase
    }
    { name = "floorp"; }
  ];
}
