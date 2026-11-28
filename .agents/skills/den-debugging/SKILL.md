---
name: den-debugging
description: Diagnose den configuration problems in this Nix repo — content that does not land, missing or conflicting options, evaluation errors, skipped class modules, scope and delivery mistakes, exclusions that do nothing, and flake output collisions. Use when a setting has no effect, a host or home fails to evaluate, an option is defined twice, a module is skipped, or a den warning or error names a policy, pipe, aspect, or class.
---

# Debugging a Den Config

Work from the observed symptom to the scope and class that should produce the value. Do not change several layers at once.

## Workflow

1. Reproduce with the narrowest evaluation.
2. Identify where the value is supposed to land: host OS, user account, user home, standalone home, or flake output.
3. Confirm the aspect is included on the entity whose scope delivers that class.
4. Confirm the class is enabled for that entity.
5. Inspect the context and the resolved aspect tree.
6. Make one targeted change and re-evaluate the exact option.

## Reproduce

```bash
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.<option.path>
nix eval --raw .#darwinConfigurations.kurisu-makise.config.<option.path>
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.<option.path>
nix eval --json .#nixosConfigurations.okabe-rintarou.config.<option.path>
```

Add `--show-trace` for the full evaluation stack:

```bash
nix eval --show-trace .#nixosConfigurations.okabe-rintarou.config.<option.path>
```

A missing attribute error means the path is wrong or the module never contributed. An empty list or attrset may mean the module contributed nothing, not that it failed.

## Interactive inspection

```console
nix repl
nix-repl> :lf .
nix-repl> nixosConfigurations.okabe-rintarou.config.networking.hostName
nix-repl> darwinConfigurations.kurisu-makise.config.system.primaryUser
```

To inspect den registries, temporarily add a module under `modules/`:

```nix
{ den, ... }:
{
  flake.den = den;
}
```

Then:

```console
nix-repl> :lf .
nix-repl> den.hosts.x86_64-linux.okabe-rintarou
nix-repl> den.aspects.okabe-rintarou
nix-repl> den.policies
nix-repl> den.quirks
nix-repl> den.classes
```

Remove the temporary output after diagnosis. It is a debugging aid, not a permanent API.

Policy matching:

```console
nix-repl> den.lib.policyInspect.inspect { kind = "host"; context = { host = den.hosts.x86_64-linux.okabe-rintarou; }; }
```

## Symptom table

| Symptom | Likely cause | Action |
|---|---|---|
| Setting evaluates but has no effect | Aspect not included on the delivering entity | Include it on `den.aspects.<host>`, `den.aspects.<user>`, `den.schema.<kind>.includes`, or `den.default` |
| Host aspect `homeManager` has no effect in another flake | Host scope does not deliver `homeManager` | Use `provides.to-users`, `provides.<user>`, or `host-aspects` on the user |
| User aspect `nixos` has no effect on the host | Migration acknowledged in this repo; user content stays in the user scope | Use the `user` class, `provides.to-hosts`, a policy with `receiver = host`, or `user-aspects` on the host |
| User's home config missing | User lacks `homeManager` in `classes` | Set `classes = [ "homeManager" ]` or the schema default |
| `option ... does not exist` | Typo, wrong class, unregistered custom metadata, or strict mode | Check the target class's option namespace; reserve metadata keys with `den.reservedKeys`; declare a schema option |
| `option ... has conflicting definitions` | Two aspects define a singleton option | Move one definition to the host, use `lib.mkDefault`, or remove the duplicate |
| `defined multiple times while it's expected to be unique` | Both the direct flake route and the perSystem route export the name | Exclude one route |
| `class module requests 'user' but no user context is available` | Module written on a host aspect | Move it to a user aspect, `provides.to-users`, or a user-scoped policy |
| Infinite recursion | `hasAspect` used to compute `includes`, or config read during the walk | Make `includes` static; use `policy.when` over an inline aspect or `meta.handleWith` |
| `delivery receiver ... is not an entity on the chain` | `receiver` is not an ancestor, or a standalone home binds a synthetic host | Deliver from a scope that has the receiver as an ancestor |
| `exclude ... names policy ... which never registered` | A constructor built a new policy record for the exclude | Bind the record once and use the same value in both places, or register it in `den.policies` |
| `pipe.as targets its own pipe` | Rename target equals source | Target a distinct quirk name |
| `multiple pipe.for` | Two `pipe.for` stages on one pipe in one scope | Keep one; move the other transform to the consumer |
| `class module arg ... collides with module-system arg` | Den and the module system both provide the name | Set `collisionPolicy` to `"den-wins"` or `"class-wins"`, or rename the arg |
| `receives ... content only through den's transition default` | Another flake has not acknowledged the migration | Include the battery explicitly or set `den.migrations.user-host-content.acknowledged` after auditing content |
| `aspect name ... is reserved` | Aspect name begins with den's provenance marker | Rename the aspect |
| Output is missing from one system | System absent from `den.systems`, or host has `intoAttr = [ ]` | Add the system or include the aspect from `den.schema.flake-system` |

## Trace context

Trace the context a parametric aspect actually receives:

```nix
den.aspects.okabe-rintarou.includes = [
  ({ host, ... }@ctx:
    builtins.trace (builtins.attrNames ctx) {
      nixos.networking.hostName = host.hostName;
    })
];
```

Use `builtins.trace` only while diagnosing and remove every call before finishing. Trace the binding you doubt, not the whole tree.

`builtins.break` drops into the Nix debugger at that value when the debugger is enabled; it is slower and only useful when a trace is not enough.

## Capture the resolution

`den.lib.capture` records pipeline trace entries. Expose `den` first, then in the REPL:

```console
nix-repl> host = den.hosts.x86_64-linux.okabe-rintarou
nix-repl> captured = den.lib.capture.captureWithPathsWith { classes = [ "nixos" "homeManager" ]; root = den.lib.resolveEntity "host" { inherit host; }; ctx = { inherit host; }; }
nix-repl> builtins.length captured.entries
nix-repl> builtins.attrNames captured
```

Rendering requires the separate `den-diagram` flake, which this repo does not input. Capture alone is enough to confirm that an aspect was walked and which entries were produced.

## Narrow the reproduction

Reduce to one host, one aspect, one option. Keep the smallest set of includes that still shows the bug.

For a bug that looks like a den kernel bug rather than a config mistake, reproduce it against a den checkout's `templates/ci` test suite. Do not patch the pinned flake input in this repo. Report the upstream issue with the minimal denTest case.

## Fix and verify

Make one targeted change. Re-evaluate the exact option on every affected entity:

```bash
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.<option>
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.<option>
nix eval --raw .#darwinConfigurations.kurisu-makise.config.<option>
nix eval --raw .#darwinConfigurations.hiyajou-maho.config.<option>
```

If the change touches flake outputs, also check the output names:

```bash
nix eval --json .#packages.x86_64-linux --apply builtins.attrNames
nix eval --json .#packages.aarch64-darwin --apply builtins.attrNames
```

A successful top-level evaluation is not proof that the setting landed. Read the final option path. Remove temporary `flake.den` outputs, traces, and debug aspects before stopping.
