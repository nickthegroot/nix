{
  den.aspects.desktop.compositor =
    { host, ... }:
    {
      nixos =
        { config, lib, ... }:
        let
          userName = builtins.head (builtins.attrNames host.users);
          hyprlandSettings = config.home-manager.users.${userName}.wayland.windowManager.hyprland.settings;
          greeterMonitorConfig = lib.concatMapStrings (
            monitor: "hl.monitor(${lib.generators.toLua { } monitor})\n"
          ) (lib.attrByPath [ "monitor" ] [ ] hyprlandSettings);
          greeterInputConfig = lib.optionalString (hyprlandSettings ? config.input) ''
            hl.config({ input = ${lib.generators.toLua { } hyprlandSettings.config.input} })
          '';
        in
        {
          programs.hyprland.enable = true;
          security.pam.services.greetd.enableGnomeKeyring = true;
          services.displayManager.dux-greeter = {
            enable = true;
            compositor.name = "hyprland";
            compositor.customConfig = greeterMonitorConfig + greeterInputConfig;
            configHome = "/home/${userName}";
          };
          environment.sessionVariables.NIXOS_OZONE_WL = "1";
        };

      homeManagerLinux =
        { lib, ... }:
        {
          wayland.windowManager.hyprland = {
            enable = true;
            configType = "lua";

            settings = {
              config = {
                general = {
                  gaps_in = 5;
                  gaps_out = 5;
                  border_size = 2;
                  "col.active_border" = lib.generators.mkLuaInline "colors.accent";
                };

                decoration = {
                  rounding = 8;
                  active_opacity = 1.0;
                  inactive_opacity = 0.9;
                  fullscreen_opacity = 1.0;
                };

                misc = {
                  disable_hyprland_logo = true;
                  disable_splash_rendering = true;
                };
              };

              window_rule = [
                {
                  name = "float-dms";
                  match.class = "^(org.quickshell)$";
                  float = true;
                }
              ];
            };
          };
        };

      darwin.services = {
        aerospace = {
          enable = true;
          settings = {
            gaps = {
              outer = {
                left = 10;
                bottom = 10;
                top = 10;
                right = 10;
              };
              inner = {
                horizontal = 10;
                vertical = 10;
              };
            };

            workspace-to-monitor-force-assignment = (
              builtins.foldl' (acc: elem: acc // elem) { } (
                (builtins.genList (i: { "${toString (i + 1)}" = "primary"; }) 5)
                ++ (builtins.genList (i: { "${toString (i + 6)}" = "secondary"; }) 4)
              )
            );

            on-focus-changed = [ "move-mouse window-lazy-center" ];

            on-window-detected = [
              {
                "if".app-name-regex-substring = "qutebrowser";
                run = "layout tiling";
              }
            ];
          };
        };

        jankyborders = {
          enable = true;

          width = 8.0;
          active_color = "0xFFCBA6F7";
          inactive_color = "0x40CBA6F7";

          blacklist = [
            "Loom"
          ];
        };
      };
    };
}
