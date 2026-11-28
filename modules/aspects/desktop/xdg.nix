{ den, ... }:
{
  den.aspects.desktop.xdg.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      home.packages = lib.optionals isLinux (
        with pkgs;
        [
          xdg-utils
          xdg-user-dirs
        ]
      );

      xdg = lib.mkIf isLinux {
        cacheHome = "${config.home.homeDirectory}/.cache";
        configHome = "${config.home.homeDirectory}/.config";
        dataHome = "${config.home.homeDirectory}/.local/share";
        stateHome = "${config.home.homeDirectory}/.local/state";
        configFile."mimeapps.list".force = true;
        mimeApps.enable = true;
        userDirs = {
          enable = true;
          createDirectories = true;
          extraConfig.SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
        };
      };
    };
}
