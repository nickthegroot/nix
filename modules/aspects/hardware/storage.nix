{
  den.aspects.hardware.storage.nixos =
    { pkgs, ... }:
    {
      services.udisks2.enable = true;
      environment.systemPackages = [ pkgs.gparted ];
    };

  den.aspects.hardware.storage.homeManagerLinux.services.udiskie.enable = true;
}
