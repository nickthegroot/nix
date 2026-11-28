{
  den.aspects.base.main =
    { inputs, ... }:
    {
      os =
        { pkgs, lib, ... }:
        {
          nix.package = pkgs.nixVersions.latest;
          environment.variables.EDITOR = "nvim --clean";
          environment.systemPackages = with pkgs; [
            neovim
            git
            git-lfs
            zip
            unzip
            p7zip
            jq
            yq-go
            wget
            curl
            which
            tree
            gnutar
            rsync
          ];
          programs.fish = {
            enable = true;
            useBabelfish = true;
          };
          nix.settings.experimental-features = [
            "nix-command"
            "flakes"
          ];
          nixpkgs.config.allowUnfree = lib.mkForce true;
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "home-manager.backup";
            extraSpecialArgs.inputs = inputs;
          };
        };
    };
}
