{
  den.aspects.hardware.storage.nixos =
    { pkgs, ... }:
    {
      services.udisks2.enable = true;
      environment.systemPackages = [ pkgs.gparted ];
    };

  den.aspects.hardware.storage.homeManager =
    { pkgs, lib, ... }:
    {
      services.udiskie.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
    };
}
