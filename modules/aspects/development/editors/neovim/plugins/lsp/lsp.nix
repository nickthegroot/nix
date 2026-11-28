{
  den.aspects.development.editors.neovim.plugins.lsp.lsp.nixvim = { pkgs, ... }: {
    plugins = {
      lint.enable = true;
      lspconfig = {
        enable = true; # default configs
        package = pkgs.unstable.vimPlugins.nvim-lspconfig;
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>cl";
        action = "<cmd>LspInfo<cr>";
        options.desc = "Lsp Info";
      }
      {
        mode = "n";
        key = "K";
        action = {
          __raw = "function() vim.lsp.buf.hover() end";
        };
        options.desc = "Hover";
      }
      {
        mode = "n";
        key = "T";
        action = {
          __raw = "function() vim.diagnostic.open_float() end";
        };
        options.desc = "Hover Diagnostics";
      }
      {
        mode = [
          "n"
          "v"
        ];
        key = "<leader>ca";
        action = {
          __raw = "function() vim.lsp.buf.code_action() end";
        };
        options.desc = "Code action";
      }
      {
        mode = "n";
        key = "<leader>cr";
        action = {
          __raw = "function() vim.lsp.buf.rename() end";
        };
        options.desc = "Rename Symbol";
      }
      {
        mode = "n";
        key = "<leader>cR";
        action = {
          __raw = "function() Snacks.rename.rename_file() end";
        };
        options.desc = "Rename File";
      }
      {
        mode = "n";
        key = "gd";
        action = {
          __raw = "function() Snacks.picker.lsp_definitions() end";
        };
        options.desc = "Goto Definition";
      }
      {
        mode = "n";
        key = "gr";
        action = {
          __raw = "function() Snacks.picker.lsp_references() end";
        };
        options.desc = "Goto References";
      }
    ];

  };
}
