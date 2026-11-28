{
  den.aspects.terminal.monitor.homeManager = {
    # replacement of htop/nmon
    programs.btop = {
      enable = true;
      settings = {
        theme_background = false; # make btop transparent
      };
    };
  };
}
