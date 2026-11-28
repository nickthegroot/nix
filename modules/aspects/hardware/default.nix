{ den, ... }:
{
  den.aspects.hardware.includes = [
    den.aspects.hardware.audio
    den.aspects.hardware.bluetooth
    den.aspects.hardware.storage
  ];
}
