{
  den.aspects.desktop.xdg.homeManager =
    {
      config,
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        xdg-utils
        xdg-user-dirs
      ];

      xdg = {
        cacheHome = "${config.home.homeDirectory}/.cache";
        configHome = "${config.home.homeDirectory}/.config";
        dataHome = "${config.home.homeDirectory}/.local/share";
        stateHome = "${config.home.homeDirectory}/.local/state";
        userDirs = {
          enable = true;
          createDirectories = true;
          extraConfig.SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
        };
      };
    };

  den.aspects.desktop.xdg.homeManagerLinux.xdg = {
    configFile."mimeapps.list".force = true;
    mimeApps.enable = true;
  };
}
