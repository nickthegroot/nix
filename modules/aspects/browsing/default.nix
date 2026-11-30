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
      ...
    }:
    {
      programs.brave = {
        enable = true;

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

  # homebrew cask
  den.aspects.browsing.homeManagerDarwin.programs.brave.package = null;

  den.aspects.browsing.homeManagerLinux =
    { pkgs, ... }:
    {
      programs.brave.package = pkgs.brave;

      xdg.mimeApps.defaultApplications = {
        "text/html" = [ "brave-browser.desktop" ];
        "application/pdf" = [ "brave-browser.desktop" ];
        "x-scheme-handler/http" = [ "brave-browser.desktop" ];
        "x-scheme-handler/https" = [ "brave-browser.desktop" ];
      };
    };

  den.aspects.browsing.darwin.homebrew.casks = [ "brave-browser" ];
}
