{ den, ... }:
{
  den.aspects.base.includes = [
    den.aspects.base.main
    den.aspects.base.fonts
    den.aspects.base.locale
    den.aspects.base.nix
    den.aspects.base.sudo
  ];

  den.schema.host.includes = [ den.aspects.base ];
}
