{
  den.aspects.media.sports.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        playball
      ];
    };
}
