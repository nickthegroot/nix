{ den, ... }:
{
  den.aspects.desktop.theme.nixos =
    { inputs, ... }:
    {
      imports = [ inputs.catppuccin.nixosModules.catppuccin ];

      catppuccin.grub.enable = true;
    };

  den.aspects.desktop.theme.homeManager =
    {
      inputs,
      pkgs,
      config,
      lib,
      ...
    }:
    let
      isLinux = pkgs.stdenv.hostPlatform.isLinux;
    in
    {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];

      catppuccin = {
        flavor = "mocha";
        accent = "mauve";
        enable = true;
        lazygit.enable = false; # waiting on catppuccin/nix#1049 backport to release-26.05
        nvim.enable = false; # use our own custom config
        vscode.profiles.default.enable = false; # currently using insecure pnpm. disabled until fixed upstream.
        qt5ct.enable = lib.mkIf isLinux true;
        kvantum.enable = lib.mkIf isLinux false;
      };

      xdg.dataFile."color-schemes".source = lib.mkIf isLinux (
        let
          cat = config.catppuccin;
          pkg = pkgs.catppuccin-kde.override {
            flavour = [ cat.flavor ];
            accents = [ cat.accent ];
          };
        in
        "${pkg}/share/color-schemes"
      );

      home.pointerCursor = lib.mkIf isLinux {
        size = 24;
        name = "catppuccin-mocha-light-cursors";
        package = pkgs.catppuccin-cursors.mochaLight;
      };

      qt = lib.mkIf isLinux (
        {
          enable = true;
          platformTheme.name = "qtct";
        }
        // lib.genAttrs [ "qt5ctSettings" "qt6ctSettings" ] (_: {
          Appearance.icon_theme = "Papirus-Dark";
        })
      );

      home.packages = lib.optionals isLinux [
        (pkgs.catppuccin-papirus-folders.override { inherit (config.catppuccin) accent flavor; })
      ];
    };
}
