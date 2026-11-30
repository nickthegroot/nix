{
  den.aspects.hardware.bluetooth.nixos = {
    services.blueman.enable = true;
    hardware.bluetooth.enable = true;
  };

  den.aspects.hardware.bluetooth.homeManagerLinux =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.bluetui ];
    };
}
