{
  den.aspects.development.agent.homeManager =
    {
      config,
      lib,
      inputs,
      pkgs,
      ...
    }:
    let
      dirsIn =
        dir:
        map (name: dir + "/${name}") (
          builtins.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir))
        );

      filesIn = dir: map (name: dir + "/${name}") (builtins.attrNames (builtins.readDir dir));

      skillFile =
        skillDir:
        lib.nameValuePair ".omp/agent/skills/${baseNameOf skillDir}/SKILL.md" {
          source = skillDir + "/SKILL.md";
        };

      extensionFile =
        extension:
        lib.nameValuePair ".omp/agent/extensions/${baseNameOf extension}" {
          source = extension;
        };

      enabledLspServers =
        if config.programs ? nixvim then
          lib.filterAttrs (name: server: name != "*" && server.enable) config.programs.nixvim.lsp.servers
        else
          { };
    in
    {
      imports = [ inputs.oh-my-pi.homeManagerModules.default ];

      programs.omp.enable = true;

      home = {
        file = {
          ".omp/agent/AGENTS.md".source = ./AGENTS.md;
          ".omp/agent/RULES.md".source = ./RULES.md;
        }
        // builtins.listToAttrs (map skillFile (dirsIn ./skills))
        // builtins.listToAttrs (map extensionFile (filesIn ./extensions));

        shellAliases = {
          ompr = "omp --resume";
          gcmai = "omp --print --no-session '/skill:commit Generate and create a commit from ONLY the staged changes (git diff --cached). Never stage files (no git add).'";
        };

        # omp registers a language server only when its binary resolves on $PATH, so mirror nixvim's packages
        # Add typescript-language-server for dual projects, where otherwise nothing is activated
        packages =
          lib.unique (
            lib.filter (package: package != null) (
              lib.mapAttrsToList (_: server: server.package) enabledLspServers
            )
          )
          ++ [ pkgs.typescript-language-server ];
      };
    };

  den.aspects.development.agent.homeManagerDarwin =
    { inputs, pkgs, ... }:
    {
      programs.omp.package = inputs.oh-my-pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };

  den.aspects.development.agent.homeManagerLinux =
    { inputs, pkgs, ... }:
    let
      ompPackage = inputs.oh-my-pi.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      programs.omp.package =
        pkgs.runCommand "omp-linux-browser" { nativeBuildInputs = [ pkgs.makeWrapper ]; }
          ''
            makeWrapper ${ompPackage}/bin/omp $out/bin/omp \
              --set-default PUPPETEER_EXECUTABLE_PATH ${pkgs.chromium}/bin/chromium
          '';
    };
}
