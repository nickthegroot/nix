{
  den.aspects.development.editors.neovim.plugins.editor.permalink.nixvim = {
    plugins.snacks = {
      enable = true;
      settings.gitbrowse = {
        enable = true;
        what = "permalink";
      };
    };

    keymaps = [
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>go";
        action = {
          __raw = "function() Snacks.gitbrowse.open() end";
        };
        options = {
          desc = "Open permalink";
        };
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>gy";
        action = {
          __raw = ''
            function()
              Snacks.gitbrowse.open({
                open = function(url)
                  vim.fn.setreg("+", url, "c")
                end
              })
            end
          '';
        };
        options = {
          desc = "Copy permalink";
        };
      }
    ];

  };
}
