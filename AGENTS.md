# Repository Guidelines

Personal Nix configuration for four machines, built as one flake with `flake-parts`, the `den` aspect framework, and `import-tree`. NixOS and nix-darwin are both first-class; Home Manager is enabled for every user.

## Project Overview

- One flake, one user (`nickthegroot`), four hosts.
- Everything is a Nix module: OS, Home Manager, packages, CI-facing outputs.
- Configuration is composed from small "aspects" (feature bundles) rather than per-host duplication.
- `README.md` is credits only. The vendored `.agents/skills/den-*` files are the authoritative den API reference.

| Host | System | Class | Root aspect |
|---|---|---|---|
| `okabe-rintarou` | `x86_64-linux` | `nixos` | `den.aspects.okabe-rintarou` |
| `urushibara-luka` | `x86_64-linux` | `nixos` | `den.aspects.urushibara-luka` |
| `kurisu-makise` | `aarch64-darwin` | `darwin` | `den.aspects.kurisu-makise` |
| `hiyajou-maho` | `aarch64-darwin` | `darwin` | `den.aspects.hiyajou-maho` |

## Architecture & Data Flow

`flake.nix` is the only entry point:

```nix
outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
```

`import-tree` recursively imports **every** `.nix` file under `modules/`. There are no manual `imports` of the tree, so **file placement is the only registration mechanism** — but aspect names are always written explicitly inside the file (`den.aspects.desktop.calculator`), not derived from the path. Keep the two in sync.

```mermaid
flowchart TD
  F[flake.nix] --> IT[import-tree ./modules]
  IT --> DEN[modules/den.nix: den.hosts]
  DEN --> NC[nixosConfigurations]
  DEN --> DC[darwinConfigurations]
  NC --> HA[host root aspect includes]
  DC --> HA
  HA --> FA[feature aspects]
  FA --> CLS["class keys: nixos / darwin / os / homeManager / user"]
  CLS --> OS[host OS config]
  CLS --> HM[home-manager.users.nickthegroot]
  FA --> Q[quirks: data channels]
  Q --> CON[consumer aspect args]
  IT --> PS[perSystem: packages, formatter]
  PS --> OUT[flake outputs]
```

Dependency direction: aspect → class module → system config. Nothing reads another host's config. Cross-scope data moves only through quirks + pipes or policies with an explicit `receiver`.

Key wiring:

- `modules/den.nix` imports `inputs.den.flakeModule`, declares all hosts/users, sets `den.schema.user.classes = lib.mkDefault [ "homeManager" ]`, and acknowledges `den.migrations.user-host-content`.
- `modules/defaults.nix` installs global batteries (`hostname`, `define-user`, `flake-scope`) and `den.schema.user.includes = [ den.batteries.host-aspects ]`. **That last line is why `homeManager` content declared on a host aspect reaches the user.** Remove it and host-side HM config silently stops landing.
- `modules/aspects/**` defines features. `modules/hosts/<host>/{host,hardware,...}.nix` defines per-host aspects. `modules/users/nickthegroot.nix` defines the user aspect.
- `modules/packages.nix` discovers `packages/*/package.nix`, exposes them both as `perSystem.packages` and `flake.overlays.default`, and applies that overlay plus a `pkgs.unstable` set to every host.

## Key Directories

| Path | Purpose |
|---|---|
| `modules/` | Entire flake-parts + den module tree; auto-imported |
| `modules/den.nix` | Host/user registry; the only place entities are declared |
| `modules/defaults.nix` | Global batteries, class defaults, `host-aspects` projection |
| `modules/aspects/<domain>/` | Feature aspects by domain (`base`, `desktop`, `development`, `terminal`, `hardware`, `media`, `networking`, `gaming`, …) |
| `modules/aspects/<domain>/default.nix` | Aggregator: `den.aspects.<domain>.includes = [ … ]` |
| `modules/hosts/<host>/` | Host root aspect (`host.nix`) plus `hardware*.nix`, `displays.nix`, `steam.nix`, … |
| `modules/users/` | User root aspects |
| `modules/packages.nix`, `modules/nh.nix`, `modules/formatter.nix` | Flake outputs (`perSystem.packages`, overlay, formatter) |
| `packages/<name>/package.nix` | Local packages; directory name becomes `packages.<system>.<name>` |
| `.agents/skills/den-*/SKILL.md` | Vendored den API rules; read before non-trivial aspect changes |
| `.github/workflows/` | CI: `test.yml`, `flake-update.yml`, `oh-my-pi-bump.yml` |

## Development Commands

Run from the repo root. Flakes only see **Git-tracked** files — `git add` new files before any `nix` command or they are invisible.

```bash
nix fmt                       # nixfmt-tree over all .nix files
nix flake check               # CI gate (x86_64-linux only)
nix flake check --all-systems # also evaluates aarch64-darwin per-system outputs

# Evaluate exactly what CI forces
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.system.build.toplevel.drvPath
nix eval --raw .#nixosConfigurations.urushibara-luka.config.system.build.toplevel.drvPath

# Build a whole host
nix build .#nixosConfigurations.okabe-rintarou.config.system.build.toplevel

# Single package
nix build .#packages.x86_64-linux.ghav

# Probe a specific option (do this instead of trusting evaluation success)
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.networking.hostName
nix eval --raw .#nixosConfigurations.okabe-rintarou.config.home-manager.users.nickthegroot.home.username
nix eval --raw .#darwinConfigurations.kurisu-makise.config.system.primaryUser
nix eval --json .#nixosConfigurations --apply builtins.attrNames
```

**Never deploy.** Do not run `nixos-rebuild switch`, `darwin-rebuild switch`, `nh os switch`, or any other activation/rollout command. Build and evaluate only; deployment is the user's action.

## Code Conventions & Common Patterns

**Aspect definitions.** Define under an explicit nested path that mirrors the directory, and scope content by class:

```nix
{ den, ... }:
{
  den.aspects.desktop.calculator.homeManager =
    { pkgs, lib, ... }:
    {
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.qalculate-qt ];
    };
}
```

Rules that prevent real breakage:

- Class-named keys (`nixos`, `darwin`, `os`, `homeManager`, `user`) take modules; `includes` takes dependencies; any other key is a nested aspect or quirk data.
- Flat-form class modules **must** end in `...` (`{ pkgs, lib, ... }:`); omitting it gives "called with unexpected argument".
- A module requesting an entity arg it does not have (`user` on a host scope) is **skipped with a warning**, not an error.
- Defining an aspect activates nothing. Activate via `den.aspects.<host>.includes`, `den.schema.host.includes`, `den.schema.user.includes`, or `den.default.includes`.
- Including a parent does **not** include children. `den.aspects.<x>._` includes depth-1 children — used as `den.aspects.development.editors.neovim.plugins.lang._`.
- Never compute `includes` with `host.hasAspect`; that recurses. Use `hasAspect` only inside a class module or a policy guard.
- Put host-only logic on a host aspect or in `den.schema.host.includes`, never in a parametric snippet that also runs per user scope.
- Prefer `lib.mkDefault`/`lib.mkIf` over fighting multiple definitions; a singleton conflict usually means the option belongs on the host.

**Aggregators.** `default.nix` in a domain only lists children:

```nix
{ den, ... }:
{
  den.aspects.terminal.includes = [
    den.aspects.terminal.shell
    den.aspects.terminal.emulator
  ];
}
```

**Quirks (data channels).** A quirk is declared once and produced by writing the key, consumed by naming it as a module argument:

```nix
den.quirks.app-binds.description = "Application launch keybinds contributed by aspects";
# producer
den.aspects.browsing.app-binds.linux."ALT + Space" = { client = "brave-browser"; launcher = "brave"; };
# consumer
den.aspects.desktop.keybinds.homeManager = { app-binds, pkgs, ... }: { … };
```

Consumers receive `[ ]` when nobody produced. Scope is isolated (host vs user, user vs user); use `pipe.expose`/`pipe.collect`/`pipe.broadcast` in a policy when data must cross scopes. A quirk name must not collide with a class name.

**Policies and custom classes.** Policies return a **list** of effects and must be included to run. Existing examples to copy: `den.policies.app-binds-to-host` (`modules/aspects/desktop/keybinds.nix`) uses `pipe.expose`; `den.policies.nixvim-to-homeManager` (`modules/aspects/development/editors/neovim/default.nix`) registers `den.classes.nixvim` and routes it into `programs.nixvim` with `policy.route`. Upward (user→host) delivery requires `receiver = host`; without it the content stays in the user scope.

**Style.**

- No comments: identifiers and structure carry the intent. (Existing files contain comments; do not add more.)
- Full words, kebab-case for aspect/option names, `camelCase` for Nix identifiers.
- `inherit` for hyphenated names; `with pkgs;` is common inside package lists, otherwise qualify `pkgs.`/`lib.`.
- Platform gating uses `pkgs.stdenv.hostPlatform.isLinux` / `isDarwin` with `lib.mkIf` or `lib.optionals`, not host-name checks.
- Shared values are exposed as module args, e.g. `_module.args.meh = "SUPER + SHIFT + CTRL";` in `modules/aspects/desktop/keybinds.nix`.

**Adding things.**

- Feature: `modules/aspects/<domain>/<name>.nix` defining `den.aspects.<domain>.<name>`, then include it from the domain aggregator or the affected host.
- Host: add the `den.hosts.<system>.<name>` entry in `modules/den.nix`, create `modules/hosts/<name>/host.nix` with a `den.aspects.<name>.includes` list, and generate `hardware-configuration.nix` on the target machine.
- Package: `packages/<name>/package.nix` using `stdenv.mkDerivation` or `writeShellScriptBin`; it is picked up automatically.
- User-facing default: edit `modules/defaults.nix`; per-user content: `modules/users/<user>.nix`.

## Important Files

| File | Role |
|---|---|
| `flake.nix` | Inputs, pinned channels, `mkFlake` + `import-tree` |
| `modules/den.nix` | Host/user registry, den import, default classes, migration flag |
| `modules/defaults.nix` | Global `den.default`, batteries, `host-aspects` projection |
| `modules/packages.nix` | Package discovery, `flake.overlays.default`, `pkgs.unstable`, host overlay wiring |
| `modules/nh.nix` | `nh` wrapper packages via `den.lib.nh.denPackages` |
| `modules/formatter.nix` | `perSystem.formatter = pkgs.nixfmt-tree` |
| `modules/users/nickthegroot.nix` | User aspect: identity, git settings, work email condition |
| `.github/workflows/test.yml` | PR gate: `nix flake check` on `ubuntu-latest` |

## Runtime/Tooling Preferences

- Nix flakes only. No Node/Bun/Python build layer; no `devShells`, `checks`, or `apps` outputs exist.
- `nixpkgs` = stable `nixos-26.05`; unstable is available per host as `pkgs.unstable` (see `modules/packages.nix`), used for fast-moving packages such as `proton-pass`.
- Formatting is `nixfmt-tree`; there is no treefmt module, pre-commit hook, deadnix, or statix in CI.
- `oh-my-pi` is tag-pinned in `flake.nix` and bumped by `.github/workflows/oh-my-pi-bump.yml`; do not bump it by hand without updating that pin.
- The `den` input is pinned. Do not patch it locally; reproduce suspected framework bugs against den's own test suite and report upstream.

## Testing & QA

There are **no tests and no `checks`**. `nix flake check` is the only automated gate, and on the Linux runner it:

- fully evaluates both NixOS hosts (`nixosConfigurations.*.config.system.build.toplevel`),
- instantiates `packages.x86_64-linux.*` without building,
- builds nothing (the checks set is empty),
- does **not** evaluate the two Darwin hosts, `packages.aarch64-darwin`, or formatting.

Consequences: a green CI run does not mean macOS hosts or package builds work. Minimum verification for a change:

1. `nix fmt` (then re-stage files).
2. `nix flake check` — must pass; expect only the Linux hosts to be covered.
3. Probe the exact option the edit targets with `nix eval --raw .#<config>.config.<path>`, on every host and in `home-manager.users.nickthegroot` when the change is HM-side.
4. For Darwin changes, at minimum `nix eval --raw .#darwinConfigurations.<host>.system.drvPath`; ideally `darwin-rebuild build --flake .#<host>` on the Mac (build only, never switch).
5. For package changes, `nix build .#packages.<system>.<name>`.

Expected coverage is a full evaluation of the affected host(s) plus a targeted option probe; empty lists or attrsets usually mean the aspect was never included, not that the option is absent.
