# Portable workstation - Steam Deck OLED

{ den, ... }:
{
  den.aspects.urushibara-luka.includes = [
    den.aspects.os.nixos
    den.aspects.hardware
    den.aspects.desktop
    den.aspects.desktop.de
    den.aspects.desktop.files
    den.aspects.desktop.wallpapers
    den.aspects.development
    den.aspects.development.agent
    den.aspects.development.runtimes
    den.aspects.terminal
    den.aspects.browsing
    den.aspects.security
    den.aspects.networking
    den.aspects.gaming
    den.aspects.media
    den.aspects.media.music
    den.aspects.media.youtube
    den.aspects.urushibara-luka.hardware
    den.aspects.urushibara-luka.hardware-configuration
    den.aspects.urushibara-luka.desktop
    den.aspects.urushibara-luka.remote
    den.aspects.urushibara-luka.steam
  ];
}
