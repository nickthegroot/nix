{
  den.aspects.hardware.xppen-drawing-tablet.nixos =
    { config, ... }:
    {
      programs.xppen.enable = true;

      systemd.user.services.xppen-daemon = {
        description = "XPPen Pen Tablet Service";
        wantedBy = [ "graphical-session.target" ];
        serviceConfig.ExecStart = "${config.programs.xppen.package}/bin/PenTablet /mini";
      };
    };
}
