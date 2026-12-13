{
  den.aspects.development.agent.homeManager =
    {
      config,
      lib,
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

        packages = [
          pkgs.omp
        ]
        # omp registers a language server only when its binary resolves on $PATH, so mirror nixvim's packages
        ++ lib.unique (
          lib.filter (package: package != null) (
            lib.mapAttrsToList (_: server: server.package) enabledLspServers
          )
        )
        # Add typescript-language-server for dual projects, where otherwise nothing is activated
        ++ [ pkgs.typescript-language-server ];
      };
    };
}
