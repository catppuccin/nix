{
  programs = {
    fish.enable = true;
  };

  # Different global light and dark flavors, which leave the terminal programs
  # that can't switch between them to the terminal colors
  home-manager.users.pepperjack.catppuccin = {
    lightFlavor = "latte";
    darkFlavor = "mocha";
  };
}
