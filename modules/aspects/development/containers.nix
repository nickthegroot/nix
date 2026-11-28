{
  den.aspects.development.containers.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        lazydocker # Docker terminal UI.
      ];

      home.shellAliases = {
        ld = "lazydocker";
        dc = "docker compose";
      };
    };

  den.aspects.development.containers.darwin.homebrew.casks = [ "docker-desktop" ];
}
