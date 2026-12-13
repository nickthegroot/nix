{ inputs, ... }:
{
  den.aspects.desktop.de.nixos =
    { pkgs, ... }:
    {
    imports = [ inputs.dms-plugin-registry.nixosModules.default ];

    programs.dux-shell = {
      enable = true;
      systemd.enable = true;

      excludePackages = [ pkgs.matugen ];

      plugins = {
        calculator.enable = true;
        dcalUpcoming.enable = true;
        emojiLauncher.enable = true;
      };
    };

    systemd.user.services.dms.environment.DMS_DISABLE_MATUGEN = "1";
  };

  den.aspects.desktop.de.homeManagerLinux.xdg.configFile."dms/plugin_settings.json".text =
    builtins.toJSON
      {
        calculator = {
          enabled = true;
          calcEngine = "qalc";
        };
        dcalUpcoming.enabled = true;
        emojiLauncher.enabled = true;
      };
}
