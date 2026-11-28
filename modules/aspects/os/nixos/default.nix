{ den, ... }:
{
  den.aspects.os.nixos.includes = [
    den.aspects.os.nixos.boot
    den.aspects.os.nixos.user-account
  ];
}
