{
  den.aspects.development.editors.neovim.plugins.lsp.words.nixvim = {
    plugins.snacks = {
      enable = true;
      settings = {
        words.enabled = true;
      };
    };

    lsp.servers.typos_lsp.enable = true;

    keymaps = [
      {
        mode = "n";
        key = "]]";
        action = {
          __raw = ''function() Snacks.words.jump(vim.v.count1) end, has = "documentHighlight"'';
        };
        options = {
          desc = "Next Reference";
        };
      }
      {
        mode = "n";
        key = "[[";
        action = {
          __raw = ''function() Snacks.words.jump(-vim.v.count1) end, has = "documentHighlight"'';
        };
        options = {
          desc = "Prev Reference";
        };
      }
    ];

  };
}
