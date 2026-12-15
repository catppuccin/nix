{ catppuccinLib }:
{
  config,
  lib,
  options,
  ...
}:
let
  cfg = config.catppuccin.nvim;

  defaultConfig = {
    compile_path = lib.generators.mkLuaInline "compile_path";
  }
  // (
    if cfg.lightFlavor == cfg.darkFlavor then
      { flavour = cfg.darkFlavor; }
    else
      # Pick the flavor from `background`, which neovim detects from the terminal
      {
        flavour = "auto";
        background = {
          dark = cfg.darkFlavor;
          light = cfg.lightFlavor;
        };
      }
  );
in
{
  options.catppuccin.nvim =
    catppuccinLib.mkCatppuccinOption {
      name = "neovim";
      darkLightSupport = true;
      flavorOption = options.catppuccin.nvim.flavor;
    }
    // {
      settings = lib.mkOption {
        description = "Extra settings that will be passed to the setup function.";
        default = { };
        type = lib.types.submodule { freeformType = lib.types.attrsOf lib.types.anything; };
        apply = lib.recursiveUpdate defaultConfig;
      };
    };

  config = lib.mkIf (config.catppuccin.enable && cfg.enable) {
    programs.neovim = {
      plugins = [
        {
          plugin = config.catppuccin.sources.nvim;
          type = "lua";
          config = ''
            local compile_path = vim.fn.stdpath("cache") .. "/catppuccin-nvim"
            vim.fn.mkdir(compile_path, "p")
            vim.opt.runtimepath:append(compile_path)

            require("catppuccin").setup(${lib.generators.toLua { } cfg.settings})

            vim.api.nvim_command("colorscheme catppuccin")
          '';
        }
      ];
    };
  };
}
