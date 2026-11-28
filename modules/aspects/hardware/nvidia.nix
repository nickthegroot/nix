{
  den.aspects.hardware.nvidia.nixos = {
    nix = {
      settings = {
        substituters = [ "https://cache.flox.dev" ];
        trusted-public-keys = [ "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs=" ];
      };
    };

    hardware.graphics.enable = true;
    services.xserver.videoDrivers = [ "nvidia" ];
    hardware.nvidia = {
      open = true;
      powerManagement.enable = true;
    };

    environment.variables = {
      LIBVA_DRIVER_NAME = "nvidia";
      "__GLX_VENDOR_LIBRARY_NAME" = "nvidia";
      "NVD_BACKEND" = "direct";
    };
  };
}
