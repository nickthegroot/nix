# Based on https://skiletro.com/posts/2025-06-20-vr-plus-nixos-plus-nvidia/
{
  den.aspects.gaming.vr = {
    homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        steam = "${config.xdg.dataHome}/Steam";
      in
      {
        xdg.configFile."openvr/openvrpaths.vrpath" = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          text = builtins.toJSON {
            version = 1;
            jsonid = "vrpathreg";
            external_drivers = null;
            config = [ "${steam}/config" ];
            log = [ "${steam}/logs" ];
            runtime = [ "${pkgs.opencomposite}/lib/opencomposite" ];
          };
        };
      };

    nixos =
      { pkgs, ... }:
      {
        services.wivrn = {
          enable = true;
          openFirewall = true;
          steam.importOXRRuntimes = true;
        };

        environment.systemPackages = with pkgs; [
          android-tools # Wired WiVRn
          wayvr # In-VR overlay (formerly wlx-overlay-s)
        ];
      };
  };
}
