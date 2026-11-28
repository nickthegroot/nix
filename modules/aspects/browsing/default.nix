{ den, ... }:
{
  den.quirks.brave-extensions.description = "Brave browser extensions contributed by aspects";

  den.aspects.browsing.app-binds = {
    linux."ALT + Space" = {
      client = "brave-browser";
      launcher = "brave";
    };

    darwin.alt-space = {
      app = "Brave Browser";
    };
  };

  den.aspects.browsing.homeManager =
    {
      brave-extensions,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (pkgs) stdenv;
    in
    {
      programs = {
        brave = {
          enable = true;

          # Use brew version on darwin
          package = if stdenv.hostPlatform.isDarwin then null else pkgs.brave;

          extensions = lib.unique (
            [
              { id = "dbepggeogbaibhgnhhndojpepiihcmeb"; } # Vimium (manual: ./vimium-options.json)
              { id = "fmkadmapgofadopljbjfkapdkoienihi"; } # React Developer Tools
              { id = "clngdbkpkpeebahjckkjfobafhncgmne"; } # Stylus (manual: https://github.com/catppuccin/userstyles/releases/download/all-userstyles-export/import.json)
            ]
            ++ brave-extensions
          );
        };
      };

      xdg.mimeApps.defaultApplications = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "text/html" = [ "brave-browser.desktop" ];
        "application/pdf" = [ "brave-browser.desktop" ];
        "x-scheme-handler/http" = [ "brave-browser.desktop" ];
        "x-scheme-handler/https" = [ "brave-browser.desktop" ];
      };
    };

  den.aspects.browsing.darwin.homebrew.casks = [ "brave-browser" ];
}
