{ meh, ... }:
{
  den.aspects.desktop.social.app-binds = {
    linux."${meh} + d" = {
      client = "discord";
      launcher = "discord";
    };
  };

  den.aspects.desktop.social.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.discord ];
    };

  den.aspects.desktop.social.darwin.homebrew.casks = [ "discord" ];
}
