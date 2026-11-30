{
  den.aspects.desktop.de.homeManagerLinux =
    { inputs, ... }:
    {
      imports = [
        inputs.dms.homeModules.dank-material-shell
        inputs.dms-plugin-registry.homeModules.default
      ];

      programs.dank-material-shell = {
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
