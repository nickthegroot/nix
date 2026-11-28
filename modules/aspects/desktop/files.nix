{ den, meh, ... }:
{
  den.aspects.desktop.files.app-binds = {
    linux."${meh} + f" = {
      client = "dev.duxlabs.files";
      launcher = "dfiles";
    };
  };

  den.aspects.desktop.files.homeManager =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      imports = [ inputs.dfiles.homeModules.dux-files ];

      programs.dux-files = lib.mkIf isLinux {
        enable = true;
        systemd.enable = true;

        portal = {
          enable = true;
          preferred = true;
        };
      };

      xdg.mimeApps.defaultApplications."inode/directory" = lib.mkIf isLinux [
        "dev.duxlabs.files.desktop"
      ];
    };
}
