{
  den.aspects.urushibara-luka.desktop =
    { host, ... }:
    let
      userName = builtins.head (builtins.attrNames host.users);
    in
    {
      nixos =
        { lib, pkgs, ... }:
        {
          boot.loader.grub.gfxmodeEfi = "1280x800";

          programs.dms-greeter.enable = lib.mkForce false;

          services.logind.settings.Login.HandlePowerKey = "suspend";

          services.greetd = {
            enable = true;
            settings = {
              default_session = {
                command = "${lib.getExe' pkgs.greetd "agreety"} --cmd ${lib.getExe' pkgs.hyprland "start-hyprland"}";
                user = "greeter";
              };
              initial_session = {
                command = lib.getExe' pkgs.hyprland "start-hyprland";
                user = userName;
              };
            };
          };
        };

      homeManager.wayland.windowManager.hyprland.settings = {
        monitor = [
          {
            output = "eDP-1";
            mode = "preferred";
            position = "auto";
            scale = 1;
            transform = 3;
          }
          {
            output = "";
            mode = "preferred";
            position = "auto";
            scale = "auto";
          }
        ];

        config.input.touchdevice = {
          transform = 3;
          output = "eDP-1";
        };
      };
    };
}
