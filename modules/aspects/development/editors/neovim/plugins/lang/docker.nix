{
  den.aspects.development.editors.neovim.plugins.lang.docker.nixvim = { pkgs, ... }: {
    plugins = {
      lint = {
        lintersByFt = {
          docker = [ "hadolint" ];
        };

        linters = {
          hadolint = {
            cmd = "${pkgs.unstable.hadolint}/bin/hadolint";
          };
        };
      };
    };

    lsp.servers = {
      dockerls.enable = true;
      docker_compose_language_service.enable = true;
    };

  };
}
