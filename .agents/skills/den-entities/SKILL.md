---
name: den-entities
description: Declare and evolve den entities in this Nix config — hosts, users, standalone homes, schema defaults, home-manager classes, and host/user names. Use when adding a machine or user, changing a platform or class, enabling home-manager on a user, creating a standalone home, adding typed host/user metadata, or fixing an output that is missing or named unexpectedly.
---

# Den Entities

Entities are the data layer. This repo declares them in `modules/den.nix`, gives them shared defaults in `modules/defaults.nix`, and gives each one its behavior through an aspect in `modules/hosts/<host>/host.nix` or `modules/users/<user>.nix`.

Current outputs:

| Entity | System | Output |
|---|---|---|
| `okabe-rintarou` | `x86_64-linux` | `nixosConfigurations.okabe-rintarou` |
| `kurisu-makise` | `aarch64-darwin` | `darwinConfigurations.kurisu-makise` |
| `hiyajou-maho` | `aarch64-darwin` | `darwinConfigurations.hiyajou-maho` |

## Declare a host

```nix
{ den, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou = {
    users.nickthegroot = {
      fullName = "Nick DeGroot";
      mail = "nick@nickthegroot.com";
    };
  };

  den.hosts.aarch64-darwin.kurisu-makise.users.nickthegroot = { };
}
```

The system level may be omitted when the host carries `system`:

```nix
{ den, ... }:
{
  den.hosts.okabe-rintarou = {
    system = "x86_64-linux";
    users.nickthegroot = { };
  };
}
```

Host options:

| Option | Default | Meaning |
|---|---|---|
| `name` | attrset key | Configuration name |
| `hostName` | `name` | Network hostname |
| `system` | parent system key | Platform |
| `class` | derived from system | `nixos` or `darwin` |
| `aspect` | `den.aspects.<name>` | Root aspect |
| `users` | `{ }` | User declarations |
| `instantiate` | class-dependent builder | Override the OS builder |
| `intoAttr` | class-dependent output path | Each element is an attrpath segment |
| `description` | `<class>.<hostName>@<system>` | Description |
| `collisionPolicy` | `null` | Class-module arg collision strategy |

Class detection maps `*-linux` to `nixos` and `*-darwin` to `darwin`. Set `class` explicitly only when that mapping is wrong.

Freeform attributes are allowed by default:

```nix
{ den, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou.gpu = "nvidia";
}
```

Aspects read them as `host.gpu`. For attributes that every host should have, prefer a typed schema option.

## Declare users

Users live inside a host:

```nix
{ den, lib, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou.users = {
    nickthegroot = {
      classes = [ "homeManager" ];
      fullName = "Nick DeGroot";
    };
  };
}
```

User options:

| Option | Default | Meaning |
|---|---|---|
| `name` | attrset key | Configuration name |
| `userName` | `name` | System account name |
| `classes` | `[ "user" ]` | Nix classes this user participates in |
| `aspect` | `den.aspects.<name>` plus `den.aspects."<name>@<host>"` | Root aspect(s) |
| `host` | parent host | Host record |
| `collisionPolicy` | `null` | Collision strategy |

The repo sets `den.schema.user.classes = lib.mkDefault [ "homeManager" ]`, so every user gets Home Manager unless a user overrides `classes`. The `user` class still routes to the OS account because `den.policies.user-to-host` is active through `den.default`.

Host-qualified content applies in addition to the bare user aspect:

```nix
{ den, ... }:
{
  den.aspects.nickthegroot.homeManager.programs.git.enable = true;

  den.aspects."nickthegroot@okabe-rintarou".homeManager.programs.git.settings.user.email =
    "nick.degroot@digs.com";
}
```

Both apply. This is composition, not override. The same two names serve a user declared under a host and a standalone `user@host` home.

## Declare a standalone home

```nix
{ den, ... }:
{
  den.homes.x86_64-linux.nickthegroot = { };
  den.homes.aarch64-darwin."nickthegroot@kurisu-makise" = { };
}
```

- A bare home produces `homeConfigurations.<name>`.
- A `user@host` home produces `homeConfigurations."user@host"` and binds to that user on the named host, which need not be a host managed by den.
- `home.name` is the registry key (`"user@host"`), `home.userName` is the account, `home.hostName` is the bound host or `null`.
- Host-side deliveries (`provides.<user>`, host policies) do not reach a standalone home. Put host-specific content on the user side with `provides.<host>`.

Standalone homes are currently not used in this repo; the user configurations are host-managed.

## Schema: shared options for a kind

`den.schema` defines what every host, user, or home carries. It is metadata, not an aspect.

```nix
{ den, lib, ... }:
{
  den.schema.conf = {
    options.copyright = lib.mkOption { default = "Copy-Left"; };
  };

  den.schema.host = {
    options.gpu = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
    };
  };

  den.schema.user = {
    options.workMail = lib.mkOption { type = lib.types.str; default = ""; };
  };
}
```

```nix
{ den, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou = {
    gpu = "nvidia";
    users.nickthegroot.workMail = "nick.degroot@digs.com";
  };
}
```

Kinds read these as `host.gpu` and `user.workMail`.

Schema entries also take activation and behavior controls:

| Attribute | Meaning |
|---|---|
| `includes` | Aspects and policies active for every entity of the kind |
| `excludes` | Aspects and policies suppressed for every entity of the kind |
| `isEntity` | Mark a content-free kind as a real entity |
| `parent` | Enclosing entity kind for fan-out and context promotion |
| `inherits` | Other kinds whose declarations this kind includes |
| `isStrict` | Refuse undeclared attributes on instances |
| `collisionPolicy` | Class-module arg collision strategy |
| `admits` | Which deliveries this kind accepts |
| `policyEnforcement` | Who may exclude the kind's policies |

This repo uses:

```nix
den.schema.host.includes = [ den.aspects.os.base ];
den.schema.user.includes = [ den.batteries.host-aspects ];
```

The first applies the base OS aspect to every host. The second projects each host's `homeManager` content into every user's home.

Strict mode:

```nix
den.schema.host = den.lib.strict;
```

Now `den.hosts.x86_64-linux.okabe-rintarou.gpu = "nvidia"` fails unless `gpu` is declared. Use it for large fleets; this repo is currently open.

## Home environments

Available home classes are `homeManager`, `hjem`, and `maid`. The `user` class is the built-in OS account layer and does not need enabling.

```nix
{ den, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou.users.nickthegroot.classes = [ "homeManager" ];
}
```

Enabling `homeManager` on any user makes the host import the Home Manager OS module and forward that user's `homeManager` class to `home-manager.users.<userName>`. Override the module only when necessary:

```nix
{ den, inputs, ... }:
{
  den.hosts.x86_64-linux.okabe-rintarou.home-manager.module =
    inputs.home-manager.nixosModules.home-manager;
}
```

Content placement:

```nix
den.aspects.nickthegroot.homeManager.programs.git.enable = true;

den.aspects.nickthegroot.user.extraGroups = [ "wheel" ];
```

The first reaches `home-manager.users.nickthegroot`. The second reaches `users.users.nickthegroot` on whichever OS hosts the user.

## Migration state

`modules/den.nix` sets:

```nix
den.migrations.user-host-content.acknowledged = true;
```

Consequences:

- A user aspect's `nixos`, `darwin`, or `os` content stays in the user scope. It does not reach the host.
- A host aspect's `homeManager` content reaches users only because this repo includes `den.batteries.host-aspects` for every user.
- To put host-class content on a host from a user, use `provides.to-hosts` / `provides.<host>`, a policy with `receiver = host`, or move the content to the host aspect.
- To accept a user's own host-class content wholesale, add `den.batteries.user-aspects` on the host. This repo does not.

Without the acknowledgement, den keeps transition defaults and warns about content that reaches the host only through them. Do not add the flag casually to another flake; it changes where existing content lands.

## Entity pitfalls

- `host.name` is the registry/configuration name; `host.hostName` is the network name.
- `user.name` is the registry name; `user.userName` is the account name.
- `home.name` is the full registry key (`user@host`), not the account name.
- Users are not top-level entities. Declare them under a host or use `den.homes` for a standalone home.
- Adding a host requires both the `den.hosts` entry and (normally) an aspect at `den.aspects.<name>`. Without the aspect, the host evaluates with only defaults and schema content.
- A host entry with `intoAttr = [ ]` is not instantiated or walked. Its aspects contribute nothing to outputs.
- `den.systems` defaults to the union of host and home systems. Set it explicitly only when you need outputs for systems with no entity.

## Verify

```bash
nix eval --json .#nixosConfigurations --apply builtins.attrNames
nix eval --json .#darwinConfigurations --apply builtins.attrNames

nix eval --raw .#nixosConfigurations.okabe-rintarou.config.networking.hostName
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.users.users.nickthegroot.name
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.home.username
nix eval --raw .#darwinConfigurations.kurisu-makise.config.system.primaryUser
```

Check output names and the exact option path the entity should produce. A flake that evaluates is not proof that a new entity landed where intended.
