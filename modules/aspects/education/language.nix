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
          enable = true;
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

    # pkgs.anki ships no macOS bundle; home.file avoids a second bin/anki
    # colliding with anki-with-addons in home.packages
    homeManagerDarwin =
      { config, pkgs, ... }:
      let
        launcher = pkgs.writeShellScript "anki" ''
          exec ${config.home.profileDirectory}/bin/anki "$@"
        '';
        ankiApp = pkgs.stdenv.mkDerivation {
          pname = "anki-app";
          inherit (pkgs.anki) version;

          nativeBuildInputs = [ pkgs.desktopToDarwinBundle ];

          dontUnpack = true;

          installPhase = ''
            mkdir -p $out/bin $out/share
            install -m 755 ${launcher} $out/bin/anki
            cp -r ${pkgs.anki}/share/applications ${pkgs.anki}/share/icons $out/share/
          '';
        };
      in
      {
        home.file."Applications/Anki.app".source = "${ankiApp}/Applications/Anki.app";
      };
  };
}
