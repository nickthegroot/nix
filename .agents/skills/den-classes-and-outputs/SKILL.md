---
name: den-classes-and-outputs
description: Extend den with custom Nix classes and flake outputs in this Nix config — den.classes, den.batteries.forward, route/deliver, packages/apps/checks/devShells/legacyPackages, flake-level attributes, and custom entity kinds. Use when a concern does not fit nixos/darwin/homeManager/user/os, when packages or dev shells should come from aspects, or when a custom class must land in perSystem or a flake output.
---

# Den Classes and Outputs

Den routes content by class. The built-ins are `nixos`, `darwin`, `homeManager`, `user`, and `os`. A class can also be a custom domain that forwards into an existing class, or an output bucket such as `packages`.

## Register a custom class

```nix
{ den, ... }:
{
  den.classes.firewall.description = "Firewall ports a user needs on its host";
}
```

The `den.classes` entry is a record, not just a marker:

| Field | Meaning |
|---|---|
| `description` | Human-readable purpose |
| `forwardTo` | Default `{ class; path?; }` for `den.batteries.forward` |
| `parentPath` | For nested classes, `name -> path` inside the owning config |
| `parentArg` | Module argument exposing the owning config, e.g. `osConfig` |

Registering the class only makes keys named `firewall` class content. It does not move that content anywhere.

## Route a custom class

The explicit form:

```nix
{ den, lib, ... }:
{
  den.classes.firewall.description = "Firewall ports";

  den.policies.firewall-to-host = { host, user, home ? null, ... }:
    lib.optional (host ? class && home == null) (
      den.lib.policy.route {
        fromClass = "firewall";
        intoClass = host.class;
        path = [ "networking" "firewall" ];
        receiver = host;
      }
    );

  den.schema.user.includes = [ den.policies.firewall-to-host ];
}
```

```nix
den.aspects.nickthegroot.firewall.allowedTCPPorts = [ 8080 ];
```

The content lands at `okabe-rintarou.networking.firewall.allowedTCPPorts`. The `receiver = host` is what carries it from the user scope to the host. The `home == null` guard keeps standalone homes inert.

For a new module rather than a collected class bucket, use `policy.provide`:

```nix
{ den, ... }:
{
  den.policies.myservice-to-host = { host, user, ... }: [
    (den.lib.policy.provide {
      class = host.class;
      receiver = host;
      module.services.myservice.enable = true;
    })
  ];

  den.schema.user.includes = [ den.policies.myservice-to-host ];
}
```

## Forward a class with the battery

`den.batteries.forward` is the ergonomic constructor. It creates an aspect that reads one class and writes it into a path on another class.

```nix
{ den, lib, ... }:
let
  containerClass = { host, user }:
    den.batteries.forward {
      each = lib.singleton user;
      fromClass = _: "container";
      intoClass = _: host.class;
      intoPath = _: [ "virtualisation" "oci-containers" "containers" user.userName ];
      fromAspect = _: user.aspect;
      receiver = host;
    };
in
{
  den.classes.container.description = "OCI container settings";

  den.schema.user.includes = [ containerClass ];
}
```

```nix
den.aspects.nickthegroot.container = {
  image = "nginx:latest";
  ports = [ "8080:80" ];
};
```

Parameters:

| Parameter | Meaning |
|---|---|
| `each` | Items to forward; usually `[ user ]`, `[ true ]`, or `lib.attrValues host.users` |
| `fromClass` | `item -> class` to read |
| `intoClass` | `item -> class` to write |
| `intoPath` | `item -> attrpath`, or a function receiving target module args and returning a path |
| `fromAspect` | `item -> aspect`; defaults to `item.resolved` |
| `receiver` | Entity that receives across a scope boundary |
| `guard` | `args -> bool` or `args -> item -> mkIf` |
| `adaptArgs` | Transform module args before the forward, e.g. `args: args // { osConfig = args.config; }` |
| `adapterModule` | Custom module for the forwarded submodule |
| `mapModule` | Transform the forwarded module |

If the class declares `forwardTo`, omit `intoClass` and `intoPath`; the forward reads them from the class.

Guard rules:

- `guard = { options, ... }: options ? environment.persistence;` checks whether an option exists.
- `guard = { config, ... }: _: lib.mkIf config.programs.git.enable;` checks a value.

## Output classes

Den registers one class per system-scoped flake output:

| Class | Lands at |
|---|---|
| `packages` | `flake.packages.<system>` |
| `apps` | `flake.apps.<system>` |
| `checks` | `flake.checks.<system>` |
| `devShells` | `flake.devShells.<system>` |
| `legacyPackages` | `flake.legacyPackages.<system>` |
| `flake` | `flake.<anything>` |

The first five fan out over `den.systems`. The `flake` class is evaluated once at the root.

Write output content on an aspect like any other class:

```nix
{ den, ... }:
{
  den.aspects.tools = {
    packages = { pkgs, ... }: {
      inherit (pkgs) hello;
    };

    apps = { pkgs, lib, ... }: {
      hello = { type = "app"; program = lib.getExe pkgs.hello; };
    };

    devShells = { pkgs, ... }: {
      default = pkgs.mkShell { packages = [ pkgs.hello ]; };
    };
  };
}
```

Where it is included decides where it is exported:

| Location | Exports |
|---|---|
| `den.schema.flake-system.includes` | Every system, with no host needed |
| A host aspect, user aspect, or `den.default` | Under that host's system |
| A standalone home aspect | Under the home's system |
| `den.schema.flake.includes` | Only the `flake` class; do not use for `packages` |
| A host with `intoAttr = [ ]` | Nothing, because the host is not walked |

The routes collect from the `flake-system` scope and every scope below it.

With flake-parts, the output options already exist and the direct routes are live. Do not import `inputs.den.flakeOutputs.*` in that case. This repo uses flake-parts.

Without flake-parts, declare the output first:

```nix
{ inputs, ... }:
{
  imports = with inputs.den.flakeOutputs; [
    packages
    apps
    devShells
  ];
}
```

`inputs.den.flakeOutputs` also provides `checks`, `legacyPackages`, `tests`, and `all`.

### perSystem route

To give output modules the full flake-parts `perSystem` arguments, route into `perSystem` instead of the direct output:

```nix
{ den, ... }:
{
  den.schema.flake-system.includes = [ den.policies.system-to-flake-parts ];
  den.schema.flake-parts.includes = [
    den.policies.packages-to-flake-parts
    den.aspects.tools
  ];
  den.schema.flake-system.excludes = [ den.policies.packages-to-flake ];
}
```

Turn off the direct route when using this one. Otherwise the same package can arrive twice and flake-parts reports "defined multiple times while it's expected to be unique".

`packages-to-flake-parts` is the only perSystem route den ships. Register your own class and route for devShells, treefmt, or other perSystem modules.

### Host-dependent outputs

Wrap the output module in a parametric function to read the entity:

```nix
den.aspects.nh-tool.packages = { host }: { pkgs, ... }: {
  "sw-${host.name}" = pkgs.writeText "sw-${host.name}" host.name;
};
```

For top-level attributes such as `deployNodes`, use the `flake` class. It merges only one level deep, so keep per-host keys at the first level. Two aspects writing `flake.deploy.nodes.a` and `flake.deploy.nodes.b` do not merge; the second silently replaces the first.

## Custom entity kinds

A kind is a key of `den.schema`. Three steps:

```nix
{ den, lib, config, ... }:
{
  den.schema.organization = {
    inherits = [ den.schema.conf ];
    options.label = lib.mkOption { type = lib.types.str; };
  };

  options.den.organizations = lib.mkOption {
    type = lib.types.attrsOf (
      den.lib.schema.mkInstanceType {
        strict = den.schema.organization.isStrict;
      } den.schema.organization
    );
    default = { };
  };

  config.den.organizations = {
    acme.label = "Acme";
    globex.label = "Globex";
  };

  den.policies.to-organizations = _:
    lib.mapAttrsToList
      (_: organization: den.lib.policy.resolve.to "organization" { inherit organization; })
      config.den.organizations;

  den.schema.flake.includes = [ den.policies.to-organizations ];
}
```

Aspects and policies then take `{ organization, ... }` like any built-in entity. Set `den.schema.organization.parent = "host"` to nest the kind under hosts instead of resolving it from the flake root.

Use `den.lib.schema.mkInstanceType`; a plain `types.submodule` importing the kind still evaluates but warns and ignores the kind's strict mode.

## This repo's output patterns

`modules/packages.nix`:

- Builds one package per `packages/<name>/package.nix` under `perSystem.packages`.
- Exposes the same set as `flake.overlays.default`.
- Adds both overlays to every host through `den.aspects.packages.os` and `den.schema.host.includes`.

`modules/nh.nix`:

- Exposes one `nh` wrapper package per host and home through `den.lib.nh.denPackages` under `perSystem.packages`.

Follow those files when adding a package source or a system-wide output.

## Pitfalls

- A custom class name colliding with a quirk name is an evaluation error.
- A class aspect that nothing includes exports nothing. Include it from `den.schema.flake-system` when every system should see it.
- `den.schema.flake.includes` is the root scope; the per-system output routes do not collect from it. Use `den.schema.flake-system.includes`.
- `den.classes` registration does not create a route. Add a `route`/`provide`/`forward`.
- A forward into a host from a user scope needs `receiver = host`; without it the content stays in the user scope.
- `policy.route` takes `path`; `den.batteries.forward` takes `intoPath`. Passing both `path` and `intoPath` to `route` throws.
- The `flake` class merges one level. Build deep per-host attributes in one place from `den.hosts` instead of from several aspects.
- `perSystem` and direct output routes duplicate names unless one is excluded.

## Verify

```bash
nix eval --json .#packages.x86_64-linux --apply builtins.attrNames
nix eval --json .#packages.aarch64-darwin --apply builtins.attrNames
nix eval --json .#devShells.x86_64-linux --apply builtins.attrNames

nix eval --raw .#packages.x86_64-linux.ghav.name
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.<path-the-custom-class-writes>
```

For a custom class routed into an OS config, read the target option on the host. For a custom output, read the output attribute, not just `nix flake show`.
