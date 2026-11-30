{
  den.aspects.development.editors.neovim.main.homeManager =
    { inputs, ... }:
    {
      imports = [ inputs.nixvim.homeModules.nixvim ];

      home.shellAliases = {
        "n" = "nvim";
      };
    };

  den.aspects.development.editors.neovim.main.homeManagerLinux.xdg.mimeApps.defaultApplications = {
    "text/plain" = [ "nvim.desktop" ];
    "text/xml" = [ "nvim.desktop" ];
    "application/json" = [ "nvim.desktop" ];
    "application/xml" = [ "nvim.desktop" ];
  };

  den.aspects.development.editors.neovim.main.nixvim =
    { pkgs, ... }:
    {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      nixpkgs.useGlobalPackages = true;

      luaLoader.enable = true;
      extraPackages = with pkgs; [
        ripgrep
        lazygit
        fzf
        fd
      ];
    };
}
