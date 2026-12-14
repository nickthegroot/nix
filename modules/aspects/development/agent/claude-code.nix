{ den, ... }:
{
  den.aspects.development.agent.claude-code.homeManager.programs.claude-code = {
    enable = true;

    context = builtins.concatStringsSep "\n\n" [
      (builtins.readFile ./AGENTS.md)
      (builtins.readFile ./RULES.md)
    ];

    skills = ./skills;

    settings.permissions.deny = [
      "Read(./.env)"
      "Read(./.env.*)"
    ];
  };
}
