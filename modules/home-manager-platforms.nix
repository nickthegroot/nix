{ den, lib, ... }:
{
  den.classes.homeManagerDarwin.description = "Darwin-only Home Manager configuration";
  den.classes.homeManagerLinux.description = "Linux-only Home Manager configuration";

  den.policies.homeManagerDarwin-to-homeManager =
    { host, ... }:
    lib.optional (lib.hasSuffix "-darwin" host.system) (
      den.lib.policy.route {
        fromClass = "homeManagerDarwin";
        intoClass = "homeManager";
        path = [ ];
      }
    );

  den.policies.homeManagerLinux-to-homeManager =
    { host, ... }:
    lib.optional (lib.hasSuffix "-linux" host.system) (
      den.lib.policy.route {
        fromClass = "homeManagerLinux";
        intoClass = "homeManager";
        path = [ ];
      }
    );

  den.schema.user.includes = [
    den.policies.homeManagerDarwin-to-homeManager
    den.policies.homeManagerLinux-to-homeManager
  ];
}
