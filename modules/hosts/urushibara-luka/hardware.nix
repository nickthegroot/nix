{
  den.aspects.urushibara-luka.hardware =
    { inputs, ... }:
    {
      nixos =
        { pkgs, ... }:
        {
          imports =
            with inputs.nixos-hardware.nixosModules;
            [
              common-cpu-amd
              common-cpu-amd-pstate
              common-gpu-amd
              common-pc-laptop
              common-pc-ssd
            ]
            ++ [
              inputs.jovian.nixosModules.default
            ];

          jovian.devices.steamdeck.enable = true;
          jovian.steamos.enableAutoMountUdevRules = true;

          # Linux 7.0 adds the sysfb_efi quirk for the Deck's software-rotated 1280x800 EFI mode.
          boot.kernelPackages = pkgs.linuxPackages_latest;
          boot.kernelModules = [ "kvm-amd" ];

          services.logind.settings.Login.HandlePowerKey = "suspend";
        };
    };
}
