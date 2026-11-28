{ meh, ... }:
{
  den.aspects.gaming.games.app-binds = {
    linux."${meh} + s" = {
      client = "steam";
      launcher = "steam";
    };
  };

  den.aspects.gaming.games.nixos = {
    programs.steam = {
      enable = true;
      gamescopeSession.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
    };

    hardware.steam-hardware.enable = true;
  };

  den.aspects.gaming.games.darwin.homebrew.casks = [ "steam" ];

  den.aspects.gaming.games.homeManager =
    { pkgs, lib, ... }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
      heroicThemeSrc = pkgs.fetchFromGitHub {
        owner = "catppuccin";
        repo = "heroic";
        rev = "1248e2d24721aa1cc54f185b1b851826207a2b46";
        sha256 = "sha256-JcLvp/7F+lmU8FVkrMvgtnu087XLS1T3/3X6OrA/yOg=";
      };
    in
    {
      home.packages = lib.optionals isLinux [ pkgs.heroic ];
      programs.prismlauncher.enable = true;

      xdg.configFile = lib.mkIf isLinux {
        "heroic/CustomThemes/catppuccin".source = heroicThemeSrc + "/themes";
      };

      programs.mangohud = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        enable = true;
        settings = {
          no_display = true; # hide hud by default (Shift_R+F12 to toggle)
          preset = 3; # extended view
        };
      };
    };
}
