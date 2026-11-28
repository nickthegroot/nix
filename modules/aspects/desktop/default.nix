{ den, ... }:
{
  den.aspects.desktop.includes = [
    den.aspects.desktop.compositor
    den.aspects.desktop.keybinds
    den.aspects.desktop.theme
    den.aspects.desktop.xdg
  ];
}
