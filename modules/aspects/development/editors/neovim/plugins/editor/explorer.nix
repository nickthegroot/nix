{
  den.aspects.development.editors.neovim.plugins.editor.explorer.nixvim = {
    plugins.snacks = {
      enable = true;
      settings = {
        explorer = { };
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = {
          __raw = "function() Snacks.explorer() end";
        };
        options.desc = "File Explorer";
      }
    ];

  };
}
