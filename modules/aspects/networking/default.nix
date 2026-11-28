{ den, ... }:
{
  den.aspects.networking.includes = [ den.aspects.networking.netnames ];

  den.aspects.networking.nixos =
    { pkgs, ... }:
    {
      networking.networkmanager.enable = true;

      environment.systemPackages = [ pkgs.nfs-utils ];
    };

  den.aspects.networking.netnames.darwin =
    { host, ... }:
    {
      networking.computerName = host.hostName;
      system.defaults.smb.NetBIOSName = host.hostName;
    };

  den.aspects.networking.darwin.homebrew.masApps."WireGuard" = 1451685025;

  den.aspects.networking.protonvpn.darwin.homebrew.casks = [ "protonvpn" ];

  den.aspects.networking.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        wireguard-tools
      ];
    };
}
