{
  den.aspects.development.editors.neovim.plugins.lang.json.nixvim = { pkgs, ... }: {
    plugins = {
      conform-nvim.settings = {
        formatters_by_ft = {
          json = [ "prettierd" ];
          jsonc = [ "prettierd" ];
        };

        formatters.prettierd = {
          command = "${pkgs.prettierd}/bin/prettierd";
        };
      };
    };

    lsp.servers.jsonls.enable = true;

  };
}
