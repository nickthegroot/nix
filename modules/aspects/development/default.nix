{ den, ... }:
{
  den.aspects.development.includes = [
    den.aspects.development.editors.neovim
    den.aspects.development.git
    den.aspects.development.nix
  ];

  den.aspects.development.nixos =
    { lib, ... }:
    {
      networking.firewall.allowedTCPPorts = [ 3000 ] ++ lib.range 8080 8090;
    };
}
