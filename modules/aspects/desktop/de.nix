{
  den.aspects.desktop.de.homeManager =
    {
      inputs,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        inputs.dms.homeModules.dank-material-shell
        inputs.dms-plugin-registry.homeModules.default
      ];

      programs.dank-material-shell = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;

        # Disable unneeded modules to save resources
        enableDynamicTheming = false;
        enableCalendarEvents = false;

        plugins = {
          calculator = {
            enable = true;
            settings.calcEngine = "qalc";
          };

          dcalUpcoming.enable = true;
          emojiLauncher.enable = true;
        };

        systemd.enable = true;
      };
    };
}
