{ inputs, ... }:
{
  den.aspects.desktop.de.nixos = {
    imports = [ inputs.dms-plugin-registry.nixosModules.default ];

    programs.dux-shell = {
      enable = true;
      systemd.enable = true;

      plugins = {
        calculator.enable = true;
        dcalUpcoming.enable = true;
        emojiLauncher.enable = true;
      };
    };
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
