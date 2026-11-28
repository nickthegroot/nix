{
  den.aspects.work.digs.app-binds = {
    darwin.ctrl-alt-shift-s = {
      app = "Slack";
    };

    darwin.ctrl-alt-shift-x = {
      app = "Xcode";
    };
  };

  den.aspects.work.digs.brave-extensions = [
    { id = "aeblfdkhhhdcdjpifhhbdiojplfjncoa"; } # 1Password
  ];

  den.aspects.work.digs.homeManager = {
    # Required for SkyPilot
    programs.ssh.includes = [ "~/.sky/generated/ssh/*" ];
  };

  den.aspects.work.digs.darwin = {
    homebrew = {
      casks = [
        "loom"
        "slack"
        "ea"
      ];
      masApps = {
        "Xcode" = 497799835;
      };
    };
  };
}
