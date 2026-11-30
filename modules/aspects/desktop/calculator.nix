{
  den.aspects.desktop.calculator.homeManagerLinux =
    { pkgs, ... }:
    {
      home.packages = [
        pkgs.qalculate-qt
        pkgs.libqalculate
      ];
    };
}
