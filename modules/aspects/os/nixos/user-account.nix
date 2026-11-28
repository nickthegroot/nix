{
  den.aspects.os.nixos.user-account =
    { user, ... }:
    {
      nixos.users.groups.${user.userName} = { };
      nixos.users.users.${user.userName}.extraGroups = [
        "users"
        "dialout"
        user.userName
      ];
    };
}
