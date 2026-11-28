{
  den.aspects.development.editors.neovim.plugins.editor.git.nixvim = {
    plugins = {
      snacks = {
        enable = true;
        settings = {
          lazygit = { };
        };
      };

      which-key.settings.spec = [
        {
          __unkeyed-1 = "<leader>g";
          mode = "n";
          icon = "";
          group = "+git";
        }
      ];
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>gg";
        action = {
          __raw = "function() Snacks.lazygit() end";
        };
        options.desc = "Lazygit";
      }
    ];

  };
}
