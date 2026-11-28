{
  den.aspects.base.nix.os = {
    # remove nix-channel related tools & configs, we use flakes instead.
    nix.channel.enable = false;
  };
}
