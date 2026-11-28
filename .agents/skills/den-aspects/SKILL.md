---
name: den-aspects
description: Author, compose, and place den aspects in this Nix config — owned class configs, includes, nested aspects, parametric context, user/host scope rules, the user class, and hasAspect. Use when adding or changing a feature, wiring an aspect into a host or user, deciding whether config belongs in nixos, darwin, os, homeManager, or user, or fixing an aspect that is defined but not taking effect.
---

# Den Aspects

This repo is a den flake: `modules/` is auto-imported by import-tree, every `.nix` file there contributes to one module tree, and den is pinned in `flake.lock`. The APIs below match that pinned revision.

Read `modules/den.nix`, `modules/defaults.nix`, and the relevant `modules/aspects/**` or `modules/hosts/**` file before editing. Existing composition is references in `includes`; follow it.

## Model

| Concept | Job | Where |
|---|---|---|
| Entity | What exists: host, user, home | `den.hosts`, `den.homes` |
| Aspect | What a feature does, across classes | `den.aspects.<path>` |
| Class | Which module system evaluates content | `nixos`, `darwin`, `homeManager`, `user`, `os`, custom |
| Policy | How entities relate and where content is delivered | `den.policies` |

An aspect is an attrset or a context function returning one. Keys matching a registered class are modules, keys matching a registered quirk are data, `includes` is a dependency list, and any other non-structural key is a nested aspect.

## Define an aspect

```nix
{ den, ... }:
{
  den.aspects.hyprland = {
    nixos = { pkgs, ... }: {
      programs.hyprland.enable = true;
      environment.systemPackages = [ pkgs.waybar ];
    };

    homeManager.programs.waybar.enable = true;

    includes = [ den.aspects.terminal ];
  };
}
```

```nix
{ den, ... }:
{
  den.aspects."nickthegroot@okabe-rintarou".homeManager.programs.git.settings.user.email =
    "nick@nickthegroot.com";
}
```

Class modules may be attrsets or functions. A function may mix den context args and module-system args in the flat form:

```nix
den.aspects.hostname.nixos = { host, config, ... }: {
  networking.hostName = host.hostName;
};
```

Flat-form modules must include `...`. Without it the module system passes extra args and evaluation fails. If a class module requests an entity arg that is absent in the current scope, den skips the module with a warning instead of failing.

`inputs`, `den`, and `lib` are available as class-module args because `den.default.includes` contains `den.batteries.flake-scope`.

## Activation: defining is not including

An aspect reaches a configuration only through one of these routes:

```nix
den.aspects.okabe-rintarou.includes = [ den.aspects.hyprland ];
den.schema.host.includes = [ den.aspects.hyprland ];
den.schema.user.includes = [ den.aspects.hyprland ];
den.default.includes = [ den.aspects.hyprland ];
```

- `den.aspects.<host>` is the host's own root aspect. Its `includes` reach that host.
- `den.aspects.<user>` is the user's root aspect. Its `includes` reach that user on every host.
- `den.schema.<kind>.includes` activates for every entity of that kind.
- `den.default` is injected into every host, user, and home.

Including a parent does not include its nested children. Include children explicitly, or include all depth-1 children with `den.aspects.<aspect>._`:

```nix
den.aspects.okabe-rintarou.includes = [ den.aspects.development._ ];
```

That includes `development.agent`, `development.git`, and so on, but not `development.editors.neovim` and not `development`'s own class content.

`excludes` is authoritative for the subtree. A parent exclude cannot be overridden by a child include.

## Placement: where class content lands

Every entity resolves in its own scope. This repo already sets `den.migrations.user-host-content.acknowledged = true`, so the old user-to-host defaults are off.

| Written on | Class | Lands in |
|---|---|---|
| host aspect, its includes, `den.schema.host.includes` | `nixos`, `darwin`, `os` | the host's OS configuration |
| host aspect | `homeManager` | the host's users' homes, through this repo's `host-aspects` battery |
| host aspect | `user` | not delivered here; `host-aspects` would project it only for a user whose `classes` include `user` |
| user aspect | `homeManager` | that user's home |
| user aspect | `user` | `users.users.<userName>` on the host |
| user aspect | `nixos`, `darwin`, `os` | stays in the user scope; it does not reach the host |
| `den.default` | `nixos`, `darwin`, `os` | the host once; `homeManager` once per user; `user` once per user |

This repo sets `den.schema.user.includes = [ den.batteries.host-aspects ]`, so each user re-resolves the host's aspect tree for its own classes. That is why `homeManager` config on a host aspect reaches every user here. The projection covers only the classes in `user.classes`; this repo's users use `homeManager`, so host-side `user` content does not reach them. Do not rely on the projection for per-user differences; put those on the user aspect or use a provider.

Cross-entity delivery:

```nix
den.aspects.okabe-rintarou.provides.to-users.homeManager.programs.helix.enable = true;

den.aspects.okabe-rintarou.provides.nickthegroot.homeManager.programs.tmux.enable = true;

den.aspects.nickthegroot.provides.to-hosts.nixos.programs.nh.enable = true;

den.aspects.nickthegroot.provides.okabe-rintarou.nixos.programs.emacs.enable = true;
```

`provides.to-users` and `provides.<user>` run host to user. `provides.to-hosts` and `provides.<host>` run user to host. A child of a host named after one of its users (`den.aspects.okabe-rintarou.nickthegroot`) belongs to that user on that host, not to the host.

For new code, `den.policies` with `policy.include.at`, `policy.provide`, or `policy.route` is the explicit alternative to `provides`.

## Parametric aspects

A function in `includes` or as a nested aspect receives the context args its signature declares. Dispatch is by shape: a context matches when it has at least the declared entity args.

```nix
den.aspects.okabe-rintarou.includes = [
  ({ host, ... }: lib.optionalAttrs (host ? gpu) {
    nixos.hardware.nvidia.enable = true;
  })
];
```

Rules:

- `{ host }` runs in the host scope and in every user scope on that host, because a user context also carries `host`.
- `{ host, user }` runs only in user scopes.
- A parametric function in `den.default.includes` runs once per matching scope. Writing a singleton option such as `boot.kernelPackages` there produces "defined multiple times".
- For host-only content, put the function in `den.schema.host.includes`, or keep the aspect static and take `host` inside the class module.

```nix
den.aspects.okabe-rintarou.nixos = { host, ... }: {
  networking.hostName = host.hostName;
};
```

Use `lib.optionalAttrs` for freeform host attributes and `lib.mkIf` for evaluated option values.

## Per-host tunables

Prefer a typed schema option over freeform metadata:

```nix
{ den, lib, ... }:
{
  den.schema.host = {
    options.gpu = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };
}
```

```nix
{ den, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou.gpu = "nvidia";

  den.aspects.okabe-rintarou.nixos = { host, ... }: {
    environment.variables.GPU = host.gpu;
  };
}
```

Freeform attributes also work (`host.gpu` after declaring `gpu = "nvidia"` directly on the host), but they are unchecked. Strict mode is per kind and makes undeclared attributes an error.

## Structural queries

`hasAspect` answers whether an aspect's content lands in the current entity's evaluation. Use it in a class-module body or in a `policy.when` guard over an inline aspect.

```nix
den.aspects.impermanence.nixos = { host, lib, ... }: {
  boot.initrd.systemd.enable = host.hasAspect den.aspects.zfs-root;
};
```

- `host.hasAspect ref` uses the host's primary class.
- `host.hasAspect.forClass "nixos" ref` names a class.
- `host.hasAspect.forAnyClass ref` unions the entity's classes.
- `host.aspects` lists resolved aspect nodes.

Never use `hasAspect` to compute an `includes` list. The tree would depend on itself and evaluation recurses. Use `meta.handleWith` constraints, or `policy.when` around an inline aspect.

## Composition pitfalls

- `den.default` owned configs are deduplicated; parametric functions in `den.default.includes` are not.
- A host-scope `homeManager` module on a plain den config has nowhere to land. Here `host-aspects` makes it land; in a different flake it needs `provides.to-users` or the battery.
- A user-scope `nixos` module with the migration acknowledged stays in the user. Use the `user` class for the account, `provides.to-hosts`, or let the host accept user content.
- Two different aspects defining the same singleton option conflict. That is usually correct; move the option to the host or make one definition `lib.mkDefault`.
- Prefer direct nesting (`den.aspects.foo.bar`) over legacy `provides`/`_` nesting. `provides` remains required only for the cross-entity keys.
- Match the existing style: `inherit` for hyphenated names, no `with`, no comments, `lib.optionalAttrs`/`lib.optionals`, and `den:` prefixes on thrown errors.

## Verify

Use the host names declared in `modules/den.nix`:

```bash
nix eval --json .#nixosConfigurations --apply builtins.attrNames
nix eval --json .#darwinConfigurations --apply builtins.attrNames

nix eval --raw .#nixosConfigurations.okabe-rintarou.config.networking.hostName
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.home.username
nix eval --raw .#darwinConfigurations.kurisu-makise.config.system.primaryUser
```

For a list or attrset, use `--json` plus an `--apply` function (`builtins.attrNames`, `builtins.length`, `builtins.elem`). Read the exact path the aspect writes; do not stop at a successful flake evaluation.
