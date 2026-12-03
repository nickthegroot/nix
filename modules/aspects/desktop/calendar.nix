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

  den.aspects.desktop.calendar.nixos = {
    programs.dux-calendar = {
      enable = true;
      systemd.enable = true;
    };
  };

  den.aspects.desktop.calendar.darwin.homebrew.casks = [ "notion-calendar" ];
}
