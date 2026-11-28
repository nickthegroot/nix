{
  den.aspects.urushibara-luka.steam.homeManager = {
    wayland.windowManager.hyprland.extraConfig = ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("steam -bigpicture")
      end)
    '';
  };
}
