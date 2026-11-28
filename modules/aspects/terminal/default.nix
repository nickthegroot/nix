{ den, ... }:
{
  den.aspects.terminal.includes = [
    den.aspects.terminal.clipboard
    den.aspects.terminal.emulator
    den.aspects.terminal.files
    den.aspects.terminal.monitor
    den.aspects.terminal.multiplexer
    den.aspects.terminal.shell
    den.aspects.terminal.ssh
    den.aspects.terminal.tools
  ];
}
