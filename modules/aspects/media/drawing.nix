{
  den.aspects.media.drawing.homeManagerLinux =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.krita ];
    };
}
