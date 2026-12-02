{
  den.aspects.development.editors.neovim.plugins.lang.python.nixvim = {
    plugins = {
      venv-selector.enable = true;
      conform-nvim.settings = {
        formatters_by_ft.python = [
          "ruff_format"
          "ruff_organize_imports"
        ];
      };
    };

    lsp.servers =
      let
        baseConfig = {
          root_markers = [ ".venv" ];
        };
        tyConfig = baseConfig // {
          # Use project-defined ty if available, otherwise default to `nixpkgs` version
          cmd = {
            __raw = ''
              function(dispatchers, config)
                local root = config.root_dir
                local project_ty = root and (root .. "/.venv/bin/ty")
                if project_ty and vim.fn.executable(project_ty) == 1 then
                  return vim.lsp.rpc.start(
                    { project_ty, "server" },
                    dispatchers,
                    { cwd = root }
                  )
                end
                return vim.lsp.rpc.start(
                  { "ty", "server" },
                  dispatchers,
                  { cwd = root }
                )
              end
            '';
          };
        };
      in
      {
        ty = {
          enable = true;
          config = tyConfig;
        };
        ruff = {
          enable = true;
          config = baseConfig;
        };
      };

    keymaps = [
      {
        mode = [
          "n"
        ];
        key = "<leader>cv";
        action = ":VenvSelect<CR>";
        options = {
          silent = true;
          desc = "Select python environment";
        };
      }
    ];

  };
}
