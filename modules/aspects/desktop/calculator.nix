{
  den.aspects.desktop.calculator.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        pkgs.qalculate-qt
        pkgs.libqalculate
      ];
    };
}
