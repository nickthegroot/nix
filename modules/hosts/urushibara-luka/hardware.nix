{
  den.aspects.urushibara-luka.hardware =
    { inputs, ... }:
    {
      nixos = {
        imports = with inputs.nixos-hardware.nixosModules; [
          common-cpu-amd
          common-cpu-amd-pstate
          common-gpu-amd
          common-pc-laptop
          common-pc-ssd
        ];

        boot.kernelModules = [ "kvm-amd" ];
      };
    };
}
