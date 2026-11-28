{
  den.aspects.okabe-rintarou.gpu-monitoring.homeManager =
    { pkgs, ... }:
    {
      programs.btop.package = pkgs.btop.override {
        cudaSupport = true;
      };
    };
}
