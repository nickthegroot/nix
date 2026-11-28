{
  den.aspects.okabe-rintarou.hardware =
    { inputs, ... }:
    {
      nixos = {
        imports = with inputs.nixos-hardware.nixosModules; [
          common-cpu-amd
          common-cpu-amd-pstate
          common-pc
          common-pc-ssd
        ];

        boot.kernelModules = [ "kvm-amd" ];
      };
    };
}
