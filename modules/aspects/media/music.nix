{ meh, ... }:
{
  den.aspects.media.music.app-binds = {
    linux."${meh} + m" = {
      client = "com.github.th_ch.youtube_music";
      launcher = "pear-desktop";
    };

    darwin.ctrl-alt-shift-m = {
      app = "YouTube Music";
      homeManager = true;
    };
  };

  den.aspects.media.music.homeManager =
    { pkgs, lib, ... }:
    let
      youtubeMusicThemeSrc = pkgs.fetchFromGitHub {
        owner = "catppuccin";
        repo = "youtubemusic";
        rev = "dc35fc46232e389ff761adec8242f956af405880";
        sha256 = "sha256-K5iwNBA/6/JDmmt/u9Dnsk0lvWY12YpY+BIScrRaDGw=";
      };
    in
    {
      home.packages = with pkgs; [
        pear-desktop # renamed: youtube-music
      ];

      xdg.configFile = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        "YouTube Music/CustomThemes/catppuccin".source = youtubeMusicThemeSrc + "/src";
      };
    };
}
