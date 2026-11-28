---
name: den-policies
description: Write, activate, and debug den policies in this Nix config — entity topology, resolve/include/provide/route/deliver effects, cross-scope delivery with receiver, conditional policies, excludes, and admission. Use when content must move between hosts and users, a feature must be injected at a specific scope, a policy fires too often or not at all, or a delivery is refused.
---

# Den Policies

A policy is a function from context to a list of effects. Policies are registered in `den.policies` but do nothing until something includes them.

```nix
{ den, ... }:
{
  den.policies.nvidia-support = { host, ... }:
    [ (den.lib.policy.include den.aspects.nvidia) ];

  den.schema.host.includes = [ den.policies.nvidia-support ];
}
```

Context args gate dispatch: `{ host, ... }` fires where `host` is bound, `{ host, user, ... }` only in user scopes, `{ flake, ... }` at the flake root.

## Activation

```nix
den.default.includes = [ den.policies.p ];
den.schema.host.includes = [ den.policies.p ];
den.aspects.okabe-rintarou.includes = [ den.policies.p ];
```

`den.default`, schema includes, and aspect includes all mix aspects and policies. Registration alone is not activation.

Excludes prevent a policy from firing in a subtree:

```nix
den.aspects.okabe-rintarou.excludes = [ den.policies.nvidia-support ];
```

Excludes are authoritative; a child include cannot undo a parent exclude. `policy.exclude` is the effect form inside a policy.

Conditional activation:

```nix
den.schema.host.includes = [
  (den.lib.policy.when ({ host, ... }: host ? gpu) den.policies.nvidia-support)
  (den.lib.policy.for den.hosts.x86_64-linux.okabe-rintarou den.policies.local-only)
];
```

`policy.for` and `policy.when` preserve the wrapped policy's identity, so an exclude written against the inner policy still reaches the wrapper.

`policy.when` means two different things depending on the argument:

- Wrapping a **registered policy** gates that policy's dispatch.
- Wrapping an **inline aspect** compiles a conditional aspect whose guard can call `hasAspect` structurally and exclude-aware.

```nix
den.aspects.okabe-rintarou.includes = [
  (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.git) {
    nixos.environment.variables.GIT_ENABLED = "true";
  })
];
```

Inline policies do not need the registry:

```nix
den.default.includes = [
  (den.lib.policy.mkPolicy "host-guards" ({ host, ... }: [
    (den.lib.policy.resolve { isNixos = host.class == "nixos"; })
  ]))
];
```

## Choose an effect

| Effect | Use when | Cost |
|---|---|---|
| `policy.include aspect` | Content should walk the full aspect tree | Subject to include dedup and constraints |
| `policy.provide { class; module; receiver?; path?; }` | A module goes straight into a class | Bypasses the tree |
| `policy.route { fromClass; intoClass; path; receiver?; ... }` | Move a class bucket into another class or scope | Routes collected content |
| `policy.deliver { from; to; at; mode; ... }` | Explicit delivery edge with mode control | Low-level primitive behind route/provide |
| `policy.include.at entity aspect` | Content attaches to a named entity | Receiver admission applies |
| `policy.include.atClass class entity aspect` | Deliver a specific class to an entity | For entities with no class of their own |
| `policy.resolve bindings` | Add bindings to the current scope | Enrichment, no new scope |
| `policy.resolve.to kind bindings` | Create a child entity scope | New scope with its own emissions |
| `policy.exclude ref` | Remove an aspect or policy | Identity-based |
| `policy.instantiate spec` | Build an output from collected class modules | Post-pipeline |
| `policy.spawn spec` | Resolve a deferred node after the walk | Advanced; needs full scope-tree state |

### Enrichment vs a new entity

```nix
den.policies.office-site = { host, ... }:
  lib.optional (host.name == "okabe-rintarou")
    (den.lib.policy.resolve { site = "office"; });

den.schema.host.includes = [ den.policies.office-site ];

den.aspects.nickthegroot.includes = [
  ({ site, ... }: { homeManager.home.sessionVariables.SITE = site; })
];
```

`policy.resolve` with non-entity keys widens the current scope. `policy.resolve.to "user" { inherit host user; }` creates a user scope. Only entity-kind keys create scopes.

### Cross-scope delivery

A delivery that crosses upward must name its receiver. The receiver must be the source entity or an ancestor.

```nix
den.policies.user-motd = { host, user, ... }: [
  (den.lib.policy.provide {
    class = host.class;
    receiver = host;
    module.environment.etc."motd.d/${user.userName}".text = "Hello, ${user.userName}";
  })
];

den.schema.user.includes = [ den.policies.user-motd ];
```

```nix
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
```

The `home == null` guard keeps the route inert for a standalone home, whose synthetic host is not an ancestor.

`include.at` names the entity directly:

```nix
den.aspects.nickthegroot.policies.to-host = { host, user, ... }: [
  (den.lib.policy.include.at host {
    nixos.environment.etc.at.text = user.name;
  })
];

den.aspects.nickthegroot.includes = [ den.aspects.nickthegroot.policies.to-host ];
```

The entity must be bound in the policy's context. Naming a host the policy does not know is an error. `include.atClass` is for entities without a class of their own.

A `policy.include` at user scope keeps its `nixos` content in the user scope. It is not a delivery to the host. Use `provide`, `route`, or `include.at host` for that.

### Explicit delivery

`policy.deliver` is the primitive; `provide` and `route` are sugar over it.

```nix
den.lib.policy.deliver {
  from = "firewall";
  to = "nixos";
  at = [ "networking" "firewall" ];
  mode = "nest";
}
```

`mode` is one of:

- `merge`: union the source into the target class bucket, usually with `at = [ ]`.
- `nest`: evaluate and place the source at `at`.
- `verbatim`: place collected module wrappers by reference, for targets that re-instantiate modules.

A module source (`from = { module = ...; }`) has no `verbatim` mode. `guard` and `adaptArgs` are available on class sources.

## Built-in topology

Most built-in policies are active through batteries, not through your includes.

| Policy | Direction | Job |
|---|---|---|
| `host-to-users` | host to user | One `{ host, user }` scope per `host.users` entry |
| `os-to-host` | user/home to host | Route `os` content to the host's class |
| `user-to-host` | user to host | Route `user` content to `users.users.<userName>` |
| `host-to-hm-users`, `hm-user-detect` | host to user | Import Home Manager and forward each user's `homeManager` class |
| `host-to-wsl-host`, `wsl-to-host` | host to WSL host | WSL resolution and routing |
| `flake-to-systems` | flake to system | One scope per `den.systems` entry |
| `system-to-os-outputs` | system to host | Instantiate hosts |
| `system-to-hm-outputs` | system to home | Instantiate homes |
| `packages-to-flake`, `apps-to-flake`, etc. | system and below | Route output classes |

`den.lib.policyInspect.inspect { kind = "host"; context = { host = ...; }; }` reports which policies match a context and where they route.

## Admission

A receiver can refuse deliveries:

```nix
den.aspects.okabe-rintarou.admits = {
  default = "deny";
  allow = [ den.policies.user-motd ];
  deny = [ den.aspects.untrusted.policies.deliver ];
};
```

- `default` is `"allow"` unless set; any layer that sets `"deny"` sticks.
- `deny` wins over `allow`.
- Entries match by value, not by name. A policy built by a constructor is a new value on every call.
- Den's own channels (Home Manager, hjem, maid, the `user` class, user shells) always land.
- `user-aspects` is gated as a whole battery under default-deny and must be allowed.

`policyEnforcement` controls who may exclude policies registered by an entity:

```nix
den.schema.host.policyEnforcement = "strict";
den.policies.hp = den.lib.policy.strict (
  { host, user, ... }: [ (den.lib.policy.include { homeManager.home.sessionVariables.HP = "x"; }) ]
);
```

Values are `"lenient"`, `"per-policy"`, and `"strict"`. The strictest layer wins.

## Pitfalls

- A policy that returns a bare effect instead of a list fails with `policy '<name>' returned invalid effect`. Return `[ effect ]` or `lib.optional cond effect`.
- A function that builds a policy record returns a new value each call. Bind it once if an exclude must match it.
- `policy.route` takes `path`; `den.batteries.forward` takes `intoPath`. Passing both `path` and `intoPath` to `route` is an error.
- Excluding an aspect also removes the policies that aspect carries. Excluding a policy removes exactly that record.
- `excludes` on a host's `provides.<user>` or `provides.to-users` is refused: that content is delivered too late to affect the user's includes.
- A policy that reads its own host's registry `hasAspect` can recurse. Declare a capability on the entity and read that instead.
- The repository has no custom policies yet. Add them under `modules/`, use `lib` from the module args, and activate them explicitly.

## Verify

```bash
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.<option-the-policy-writes>
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.<option>
nix eval --raw .#darwinConfigurations.kurisu-makise.config.<option>
```

To see the policy registry and matching policies, temporarily expose `den`:

```nix
{ den, ... }:
{
  flake.den = den;
}
```

Then use `nix repl`:

```console
nix-repl> :lf .
nix-repl> den.policies
nix-repl> den.lib.policyInspect.inspect { kind = "host"; context = { host = den.hosts.x86_64-linux.okabe-rintarou; }; }
```

Remove the temporary output after diagnosis.
