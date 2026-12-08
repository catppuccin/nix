{ buildCatppuccinPort, jq }:

buildCatppuccinPort {
  port = "foliate";

  whiskersTemplates = [ "templates/foliate.tera" ];

  nativeBuildInputs = [ jq ];

  # Each upstream theme pairs Latte (light) with a dark flavor. There is no
  # Latte file, so take the light side of one of them and use it for both.
  postInstall = ''
    jq '{label: "Catppuccin Latte", light: .light, dark: .light}' \
      $out/catppuccin-mocha.json > $out/catppuccin-latte.json
  '';
}
