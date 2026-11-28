{ den, ... }:
{
  den.aspects.base.fonts.os =
    { pkgs, ... }:
    {
      fonts = {
        packages = with pkgs; [
          # icon fonts
          material-design-icons
          noto-fonts-color-emoji

          source-sans
          source-serif
          source-han-sans # CJK Support
          source-han-serif # CJK Support

          nerd-fonts.jetbrains-mono
          nerd-fonts.lilex
          julia-mono
        ];
      };
    };

  den.schema.user.includes = [ den.aspects.base.fonts.defaults ];

  den.aspects.base.fonts.defaults.homeManager = {
    fonts.fontconfig = {
      enable = true;
      defaultFonts = {
        serif = [
          "Source Han Serif"
          "Noto Color Emoji"
        ];
        sansSerif = [
          "Source Han Sans"
          "Noto Color Emoji"
        ];
        monospace = [
          "Lilex Nerd Font"
          "Noto Color Emoji"
        ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
