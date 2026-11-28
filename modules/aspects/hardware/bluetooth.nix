{
  den.aspects.hardware.bluetooth.nixos = {
    services.blueman.enable = true;
    hardware.bluetooth.enable = true;
  };

  den.aspects.hardware.bluetooth.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.bluetui ];
    };
}
