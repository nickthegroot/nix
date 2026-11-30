{ meh, ... }:
{
  den.aspects.desktop.files.app-binds = {
    linux."${meh} + f" = {
      client = "dev.duxlabs.files";
      launcher = "dfiles";
    };
  };

  den.aspects.desktop.files.homeManagerLinux =
    { inputs, ... }:
    {
      imports = [ inputs.dfiles.homeModules.dux-files ];

      programs.dux-files = {
        enable = true;
        systemd.enable = true;

        portal = {
          enable = true;
          preferred = true;
        };
      };

      xdg.mimeApps.defaultApplications."inode/directory" = [ "dev.duxlabs.files.desktop" ];
    };
}
