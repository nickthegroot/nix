{
  den.aspects.media.tools.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        ffmpeg
        imagemagick
      ];
    };
}
