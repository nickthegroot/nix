{
  den.aspects.okabe-rintarou.hardware-configuration.nixos =
    {
      config,
      lib,
      pkgs,
      modulesPath,
      ...
    }:

    {
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "ahci"
        "usb_storage"
        "usbhid"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ "dm-snapshot" ];
      boot.kernelModules = [ ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/mapper/nixos--vg-root";
        fsType = "ext4";
        # https://wiki.nixos.org/wiki/Filesystems
        options = [ "noatime" ];
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/236F-0DC9";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };

      fileSystems."/mnt/hdd" = {
        device = "/dev/disk/by-uuid/53477fd4-276b-4a49-a64d-ff3fd75b8977";
        fsType = "ext4";
        options = [
          # boot options for fstab. Search up fstab mount options you can use
          "nofail" # Prevent system from failing if this drive doesn't mount
        ];
      };

      swapDevices = [ ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
