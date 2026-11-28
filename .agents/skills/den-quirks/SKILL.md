---
name: den-quirks
description: Declare and consume den quirks, and route them with pipes in this Nix config — producers, consumers, scope isolation, expose/collect/collectAll/broadcast, filter/transform/fold, config-dependent thunks, and cross-host aggregation. Use when several aspects must contribute structured data to one consumer, per-aspect persistence or editor settings are needed, or data must cross user/host scopes.
---

# Den Quirks and Pipes

A quirk is a named data channel. Producers emit values on the quirk key; consumers name the quirk as a module argument and receive the collected values as a list. Neither side names the other.

Policies add pipes only when data must be transformed or moved between scopes.

## Declare

```nix
{ den, ... }:
{
  den.quirks.firewall = {
    description = "Firewall port declarations";
  };
}
```

The quirk name must not collide with a registered class name. The pipeline asserts this at evaluation time.

## Produce

```nix
{ den, ... }:
{
  den.aspects.nginx = {
    nixos.services.nginx.enable = true;
    firewall = { ports = [ 80 443 ]; };
  };

  den.aspects.postgres = {
    nixos.services.postgresql.enable = true;
    firewall = { ports = [ 5432 ]; };
  };
}
```

Quirk values may be attrsets, lists, or functions. A list value is flattened one level, so each element becomes an entry in the pool.

## Consume

```nix
{ den, ... }:
{
  den.aspects.networking = {
    nixos = { firewall, lib, ... }: {
      networking.firewall.allowedTCPPorts =
        lib.concatMap (f: f.ports or [ ]) firewall;
    };
  };
}
```

The consumer receives every value emitted in its own scope. If nothing emitted, it receives `[ ]`. Include the consumer and the producers in the same host's tree:

```nix
den.aspects.okabe-rintarou.includes = [
  den.aspects.nginx
  den.aspects.postgres
  den.aspects.networking
];
```

Include order does not matter. Consumers are deferred until producers have emitted.

## Scope rules

Quirk values are scope-local. The aspect's scope decides the pool, not the class that eventually uses the value.

| Emitted on | Consumer on | Sees |
|---|---|---|
| host | host | host's values |
| user | that user | that user's values |
| user | host | nothing by default |
| host | user | nothing by default; a host pipe policy can pass the host's pool down |
| user A | user B | nothing; siblings are isolated |
| host A | host B | nothing by default |

To move data:

- `pipe.expose` sends child data to the parent (user to host).
- `pipe.collect` pulls from sibling scopes.
- `pipe.collectAll` pulls from every matching scope in the fleet.
- `pipe.broadcast` pushes to every matching scope.

A host-scope policy with `pipe.from "q" [ ]` passes the host's pool to user scopes, but only to a user that emits nothing of its own on `q`. If the user also emits, it sees only its own values; use `pipe.as` under a second name when both are needed.

## Pipe policies

Pipes run from a policy. Register the policy and activate it where it should fire.

```nix
{ den, ... }:
{
  den.policies.tcp-only = { host, ... }:
    let inherit (den.lib.policy) pipe; in
    [ (pipe.from "firewall" [
        (pipe.filter (e: e.proto == "tcp"))
      ])
    ];

  den.schema.host.includes = [ den.policies.tcp-only ];
}
```

### Transform stages

| Stage | Effect |
|---|---|
| `pipe.filter predicate` | Drop entries whose predicate is false |
| `pipe.transform fn` | Map each entry |
| `pipe.fold fn init` | Reduce to one value; consumer receives `[ value ]` |
| `pipe.append value` | Add one synthetic entry |
| `pipe.for fn` | Replace the entire list; `fn` must return a list |

`pipe.for` is limited to one per pipe per scope. Two `pipe.for` stages on the same pipe in one scope throw.

### Routing stages

| Stage | Direction | Use |
|---|---|---|
| `pipe.as target` | Rename | Deliver under a different quirk name; source and target must differ |
| `pipe.expose` | child to parent | User preferences reach the host |
| `pipe.collect predicate` | pull siblings | Hosts in the same system or environment see each other |
| `pipe.collectAll predicate` | pull everywhere | Fleet rosters, cross-system aggregation |
| `pipe.broadcast predicate` | push everywhere | Sender decides receivers |
| `pipe.to aspects` | targeted | Only the named aspects receive the changed pool |
| `pipe.withProvenance` | annotate | Entries become `{ value; source; }` |

Transform stages go before routing stages. `pipe.collect` is non-terminal, so filtering collected data works.

## Cross-scope examples

Expose user data to the host:

```nix
{ den, ... }:
{
  den.policies.expose-prefs = { host, user, ... }:
    let inherit (den.lib.policy) pipe; in
    [ (pipe.from "prefs" [ pipe.expose ]) ];

  den.default.includes = [ den.policies.expose-prefs ];
}
```

Collect from sibling hosts:

```nix
{ den, ... }:
{
  den.policies.fleet-backends = { host, ... }:
    let inherit (den.lib.policy) pipe; in
    [ (pipe.from "http-backends" [
        (pipe.collect ({ host, ... }: true))
      ])
    ];

  den.schema.host.includes = [ den.policies.fleet-backends ];
}
```

The predicate must name the scope's **own** entity kind. `({ host, ... }: true)` matches host scopes, not user scopes, even though a user scope also binds `host`. `(_: true)` names no kind and matches no entity scope.

Broadcast to every user:

```nix
{ den, ... }:
{
  den.policies.broadcast-peers = { host, user, ... }:
    let inherit (den.lib.policy) pipe; in
    [ (pipe.from "peer-dev" [ (pipe.broadcast ({ user, ... }: true)) ]) ];

  den.schema.user.includes = [ den.policies.broadcast-peers ];
}
```

A broadcast carries the sender's raw emits after its own transforms. It does not include data exposed up into the sender, and the receiver's transform stages do not reapply to broadcast data.

## Config-dependent values

A quirk value that is a function is called with scope context when all its args are bound (`{ host, ... }`, `_:`, `final: prev:`). If it asks for `config` or `pkgs`, it becomes a config-dependent thunk.

```nix
den.aspects.my-service = {
  nixos.services.my-service.enable = true;
  firewall = { config, ... }: {
    ports = [ config.services.my-service.port ];
  };
};
```

`config` is the producer's config, not the consumer's. A host producer reads the host's NixOS/darwin config; a user producer reads that user's Home Manager config and can also read `osConfig`. Cross-host thunks are resolved against the source's instantiated config.

To emit a function itself, wrap it so den does not call it:

```nix
den.aspects.overlays.nixpkgs-overlays = _: [ inputs.nix-vscode-extensions.overlays.default ];
```

## Recipes

### Editor settings from language aspects

Declare the channels:

```nix
den.quirks.editor-extensions.description = "Editor extension packages";
den.quirks.editor-settings.description = "Editor settings attrsets";
```

Each language aspect emits its own data:

```nix
den.aspects.lang.go = {
  homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.gopls ];
  };

  editor-extensions = { pkgs, ... }: [ pkgs.vscode-extensions.golang.go ];
  editor-settings = [ { "go.useLanguageServer" = true; } ];
};
```

The editor aspect consumes it:

```nix
den.aspects.editor.vscode.homeManager =
  { editor-settings, editor-extensions, lib, ... }: {
    programs.vscode = {
      enable = true;
      profiles.default = {
        userSettings = lib.mkMerge editor-settings;
        extensions = lib.unique (lib.flatten editor-extensions);
      };
    };
  };
```

Adding a language or an editor does not edit the other side.

### Per-aspect persistence

Each aspect declares its paths next to the service that needs them:

```nix
den.quirks.persist.description = "System paths to keep across reboots";

den.aspects.docker = {
  nixos.virtualisation.docker.enable = true;
  persist.directories = [ "/var/lib/docker" ];
};
```

One consumer merges the pool:

```nix
den.aspects.impermanence.nixos = { persist, lib, ... }: {
  environment.persistence."/persist".directories =
    lib.unique (lib.concatMap (e: e.directories or [ ]) persist);
};
```

### Overlays contributed by aspects

```nix
den.quirks.nixpkgs-overlays.description = "nixpkgs overlays collected from aspects";

den.aspects.editor.core.nixpkgs-overlays = _: [ inputs.nix-vscode-extensions.overlays.default ];

den.aspects.nixpkgs-overlays.nixos = { nixpkgs-overlays, lib, ... }: {
  nixpkgs.overlays = lib.unique nixpkgs-overlays;
};
```

The `_:` wrapper is required for function-valued entries.

## Pitfalls

- A quirk key is recognized before a class key of the same name, but the registries forbid collisions. Rename one.
- A consumer's function argument must match the quirk name exactly.
- Consumers only see producers in their own scope plus data routed by pipes. Including both on the host is not enough to share user data up.
- `pipe.as` targeting its own pipe throws. Use a distinct derived name.
- `pipe.for` must return a list. Returning an attrset fails.
- Pipe policies must be activated. Registration in `den.policies` does nothing.
- Cross-scope predicates must name an entity kind (`{ host, ... }`, `{ user, ... }`), or they match no scope.
- A broadcast's receivers do not apply their own transforms to the broadcast data.
- This repo has no quirks yet. Add declarations under `modules/`; import-tree picks the file up automatically.

## Verify

Quirks have no direct output. Verify through a consumer that writes a real option:

```bash
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.networking.firewall.allowedTCPPorts
nix eval --json .#nixosConfigurations.okabe-rintarou.config.<option-the-consumer-writes>
```

For a home-manager consumer, read the forwarded path:

```bash
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.<option>
```

If the consumer sees an empty list, check producer inclusion, scope, and pipe activation in that order.
