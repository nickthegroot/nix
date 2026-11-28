{
  den.aspects.desktop.input-method.homeManager =
    { pkgs, lib, ... }:
    {
      i18n.inputMethod = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        type = "fcitx5";
        fcitx5 = {
          waylandFrontend = true;
          addons = with pkgs; [
            qt6Packages.fcitx5-configtool
            fcitx5-mozc # jp input
            fcitx5-gtk # im module
          ];

          settings = {
            globalOptions."Hotkey/TriggerKeys" = {
              "0" = "Super+grave";
            };

            inputMethod = {
              GroupOrder."0" = "Default";
              "Groups/0" = {
                Name = "Default";
                "Default Layout" = "us";
                DefaultIM = "mozc";
              };
              "Groups/0/Items/0".Name = "keyboard-us";
              "Groups/0/Items/1".Name = "mozc";
            };
          };
        };
      };
    };
}
