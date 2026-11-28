{
  den.aspects.development.editors.neovim.plugins.lang.typst.nixvim = { pkgs, ... }: {
    plugins = {
      conform-nvim.settings = {
        formatters_by_ft.typ = [ "typstyle" ];
        formatters.typstyle.command = "${pkgs.typstyle}/bin/typstyle";
      };
    };

    lsp.servers.tinymist.enable = true;

  };
}
