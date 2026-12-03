{
  den.aspects.urushibara-luka.steam = {
    nixos = {
      programs.steam.extest.enable = true;
    };

    homeManager = {
      wayland.windowManager.hyprland.extraConfig = ''
        hl.on("hyprland.start", function()
          hl.exec_cmd("steam -bigpicture")
        end)
      '';
    };
  };
}
