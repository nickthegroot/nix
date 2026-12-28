{
  den.aspects.education.language = {
    brave-extensions = [
      # To additionally install (manual-only)
      # https://github.com/stephenmk/yomitan-jlpt-vocab/releases/latest
      # https://drive.google.com/drive/u/1/folders/16frMMOiqCtO-1cscRdjxuO5gUn_GmqVe
      # https://raw.githubusercontent.com/catppuccin/yomitan/refs/heads/main/themes/mocha/mauve.css
      { id = "likgccmbimhjbgkjambclfkhldnlhbnn"; } # Yomitan (Popup Dictionary)
    ];

    homeManager =
      {
        pkgs,
        ...
      }:
      {
        programs.anki = {
          addons = with pkgs.ankiAddons; [
            (anki-connect.withConfig {
              config.webCorsOriginList = [
                "chrome-extension://likgccmbimhjbgkjambclfkhldnlhbnn"
                "https://mokuro.home.nickthegroot.com"
              ];
            })
          ];

        };
      };

  };
}
