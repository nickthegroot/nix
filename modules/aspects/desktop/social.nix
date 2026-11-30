{ meh, ... }:
{
  den.aspects.desktop.social.app-binds = {
    linux."${meh} + d" = {
      client = "discord";
      launcher = "discord";
    };
  };

  den.aspects.desktop.social.homeManagerLinux =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.discord ];
    };

  den.aspects.desktop.social.darwin.homebrew.casks = [ "discord" ];
}
