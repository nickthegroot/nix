{ den, ... }:
{
  den.aspects.os.darwin.includes = [
    den.aspects.os.darwin.homebrew
    den.aspects.os.darwin.system
    den.aspects.os.darwin.zsh
  ];
}
