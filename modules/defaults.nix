{ den, ... }:
{
  den.default.includes = [
    den.batteries.hostname
    den.batteries.define-user
    den.batteries.flake-scope
  ];

  den.default = {
    nixos.system.stateVersion = "24.11";
    darwin.system.stateVersion = 5;
    homeManager = {
      home.stateVersion = "24.11";
      programs.home-manager.enable = true;
      xdg.enable = true;
      xdg.userDirs.setSessionVariables = true;
    };
  };

  den.schema.user.includes = [ den.batteries.host-aspects ];
}
