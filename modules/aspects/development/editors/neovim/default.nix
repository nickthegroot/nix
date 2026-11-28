{ den, ... }:
{
  den.classes.nixvim.description = "Nixvim configuration routed into Home Manager's programs.nixvim";

  den.policies.nixvim-to-homeManager = _: [
    (den.lib.policy.route {
      fromClass = "nixvim";
      intoClass = "homeManager";
      path = [
        "programs"
        "nixvim"
      ];
      reinstantiate = true;
    })
  ];

  den.schema.user.includes = [ den.policies.nixvim-to-homeManager ];

  den.aspects.development.editors.neovim.includes = [
    den.aspects.development.editors.neovim.main
    den.aspects.development.editors.neovim.settings
    den.aspects.development.editors.neovim.keymap
    den.aspects.development.editors.neovim.autocmd
    den.aspects.development.editors.neovim.colorscheme
    den.aspects.development.editors.neovim.plugins
  ];
}
