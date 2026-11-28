{
  den.aspects.education.language = {
    brave-extensions = [
      { id = "likgccmbimhjbgkjambclfkhldnlhbnn"; } # Yomitan (Popup Dictionary)
    ];

    homeManager =
      {
        config,
        pkgs,
        ...
      }:
      {
        programs.anki = {
          # https://github.com/NixOS/nixpkgs/issues/514179
          # On darwin, the Homebrew cask is installed here.
          enable = !pkgs.stdenv.hostPlatform.isDarwin;
          addons = with pkgs; [
            (ankiAddons.anki-connect.withConfig {
              config.webCorsOriginList = [
                "chrome-extension://likgccmbimhjbgkjambclfkhldnlhbnn"
                "https://mokuro.home.nickthegroot.com"
              ];
            })
          ];

          profiles."User 1".sync = {
            url = "https://anki-sync.home.nickthegroot.com";
            username = "nickthegroot";
            # TODO: use agenix to manage secrets
            # For now, just create the key file manually
            keyFile = "${config.xdg.configHome}/anki/key.txt";
          };
        };
      };
  };

  den.aspects.education.language.darwin.homebrew.casks = [ "anki" ];
}
