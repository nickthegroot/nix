{
  den.aspects.media.players.homeManagerDarwin =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.iina ];
    };

  den.aspects.media.players.homeManagerLinux =
    { pkgs, ... }:
    {
      programs.mpv = {
        enable = true;
        defaultProfiles = [ "gpu-hq" ];
        config = {
          hwdec = "auto-safe";
          vo = "gpu";
          profile = "gpu-hq";
          keep-open = "yes";
          gpu-context = "wayland";
        };
        scripts = with pkgs.mpvScripts; [
          mpris
          modernz
          thumbfast
        ];
      };

      programs.imv.enable = true;
      programs.cava.enable = true;

      xdg.mimeApps.defaultApplications = {
        "audio/mpeg" = [ "mpv.desktop" ];
        "audio/mp3" = [ "mpv.desktop" ];
        "audio/ogg" = [ "mpv.desktop" ];
        "audio/wav" = [ "mpv.desktop" ];
        "audio/flac" = [ "mpv.desktop" ];
        "audio/x-wav" = [ "mpv.desktop" ];

        "video/mp4" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ];
        "video/webm" = [ "mpv.desktop" ];
        "video/ogg" = [ "mpv.desktop" ];
        "video/avi" = [ "mpv.desktop" ];
        "video/x-msvideo" = [ "mpv.desktop" ];
        "video/mpeg" = [ "mpv.desktop" ];

        "image/png" = [ "imv-dir.desktop" ];
        "image/jpeg" = [ "imv-dir.desktop" ];
        "image/gif" = [ "imv-dir.desktop" ];
        "image/webp" = [ "imv-dir.desktop" ];
        "image/bmp" = [ "imv-dir.desktop" ];
        "image/svg+xml" = [ "imv-dir.desktop" ];
      };
    };
}
