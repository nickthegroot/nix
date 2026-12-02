{
  den.aspects.urushibara-luka.remote =
    { host, ... }:
    let
      userName = builtins.head (builtins.attrNames host.users);
    in
    {
      nixos = {
        services.openssh = {
          enable = true;
          openFirewall = true;
          settings = {
            PasswordAuthentication = false;
            KbdInteractiveAuthentication = false;
          };
        };

        nix.settings.trusted-users = [ userName ];

        users.users.${userName}.openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILQMdpN1vDM67MmTSEBDLZW2CKeECLfF2AuEt6K64+AH"
        ];
      };
    };
}
