{
  den.aspects.hardware.phone.nixos = {
    networking.firewall = rec {
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
  };

  den.aspects.hardware.phone.homeManager =
    { pkgs, lib, ... }:
    {
      services.kdeconnect.enable = lib.mkIf pkgs.stdenv.hostPlatform.isLinux true;
    };
}
