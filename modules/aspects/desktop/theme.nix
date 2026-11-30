{
  den.aspects.desktop.theme.nixos =
    { inputs, ... }:
    {
      imports = [ inputs.catppuccin.nixosModules.catppuccin ];

      catppuccin = {
        enable = true;
        autoEnable = true;
        grub.enable = true;
      };
    };

  den.aspects.desktop.theme.homeManager =
    { inputs, ... }:
    {
      imports = [ inputs.catppuccin.homeModules.catppuccin ];

      catppuccin = {
        flavor = "mocha";
        accent = "mauve";
        enable = true;
        autoEnable = true;
        nvim.enable = false; # use our own custom config
      };
    };

  den.aspects.desktop.theme.homeManagerLinux =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cat = config.catppuccin;
      kdeColors = pkgs.catppuccin-kde.override {
        flavour = [ cat.flavor ];
        accents = [ cat.accent ];
      };
    in
    {
      catppuccin = {
        qt5ct.enable = true;
        kvantum.enable = false;
      };

      xdg.dataFile."color-schemes".source = "${kdeColors}/share/color-schemes";

      home.pointerCursor = {
        enable = true;
        size = 24;
        name = "catppuccin-mocha-light-cursors";
        package = pkgs.catppuccin-cursors.mochaLight;
      };

      qt = {
        enable = true;
        platformTheme.name = "qtct";
      }
      // lib.genAttrs [ "qt5ctSettings" "qt6ctSettings" ] (_: {
        Appearance.icon_theme = "Papirus-Dark";
      });

      home.packages = [
        (pkgs.catppuccin-papirus-folders.override { inherit (cat) accent flavor; })
      ];
    };
}
