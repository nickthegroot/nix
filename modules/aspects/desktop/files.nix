{ meh, ... }:
{
  den.aspects.desktop.files.app-binds = {
    linux."${meh} + f" = {
      client = "dev.duxlabs.files";
      launcher = "dfiles";
    };
  };

  den.aspects.desktop.files.nixos = {
    programs.dux-files = {
      enable = true;
      systemd.enable = true;
      portal.enable = true;
    };

    xdg.portal.config.common."org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];
  };

  den.aspects.desktop.files.homeManagerLinux.xdg.mimeApps.defaultApplications."inode/directory" = [
    "dev.duxlabs.files.desktop"
  ];
}
