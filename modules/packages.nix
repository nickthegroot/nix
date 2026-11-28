{ den, lib, ... }:
let
  packageFiles = builtins.filter (f: builtins.baseNameOf f == "package.nix") (
    lib.filesystem.listFilesRecursive ../packages
  );
  packageName = file: builtins.baseNameOf (builtins.dirOf file);
in
{
  perSystem =
    { pkgs, ... }:
    {
      packages = builtins.listToAttrs (
        map (file: lib.nameValuePair (packageName file) (pkgs.callPackage file { })) packageFiles
      );
    };

  flake.overlays.default =
    final: _:
    builtins.listToAttrs (
      map (file: lib.nameValuePair (packageName file) (final.callPackage file { })) packageFiles
    );

  den.aspects.packages.os =
    { inputs, ... }:
    {
      nixpkgs.overlays = [
        inputs.self.overlays.default
        (final: _: {
          unstable = import inputs.nixpkgs-unstable {
            inherit (final.stdenv.hostPlatform) system;
            inherit (final) config;
          };
        })
      ];
    };

  den.schema.host.includes = [ den.aspects.packages ];
}
