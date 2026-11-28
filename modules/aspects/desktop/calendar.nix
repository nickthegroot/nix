{ meh, ... }:
{
  den.aspects.desktop.calendar.app-binds = {
    linux."${meh} + c" = {
      client = "dev.duxlabs.calendar";
      launcher = "dcal";
    };

    darwin.ctrl-alt-shift-c = {
      app = "Notion Calendar";
    };
  };

  den.aspects.desktop.calendar.homeManager =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [ inputs.dankcalendar.homeModules.default ];

      programs.dank-calendar = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        systemd.enable = true;
      };
    };

  den.aspects.desktop.calendar.darwin.homebrew.casks = [ "notion-calendar" ];
}
