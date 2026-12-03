# Personal Environment

A declarative, reproducible, and continuously evolving personal computing environment for humans and AI agents.

## Design Principles

- **Declarative by default** — Define the desired state instead of maintaining imperative installation scripts.
- **Reproducibility** — Pin dependencies and track configuration changes through version control.
- **Minimal complexity** — Introduce tools only when they solve actual problems. Prefer native capabilities over unnecessary dependencies.
- **Explicit human authority** — Identity, credentials, permissions, and sensitive decisions must be explicitly initialized or authorized by humans.
- **Fail closed** — Operations requiring human initialization must not silently bypass missing prerequisites.
- **Composability** — Prefer independent, composable tools over tightly coupled frameworks.
- **Continuous evolution** — Evaluate changes against actual needs, verify their outcomes, and retain the ability to roll back.

## Management Boundaries

| Component | Responsibility |
|---|---|
| Nix Flakes | Dependency resolution and version locking |
| Home Manager | User-level packages and configuration |
| Homebrew | Applications and tools not yet managed by Nix |
| Human | Identity, credentials, and authorization |
| Git | Configuration history and change tracking |

## Repository Structure

```text
.
├── flake.nix
├── flake.lock
├── home.nix
└── modules/
    ├── shell.nix
    └── tools.nix
```

## Deployment

Prerequisites:

- Nix installed
- Flakes and nix-command enabled
- Access to this repository

Build without activation:

```sh
nix build .#homeConfigurations.fangguojian.activationPackage
```

Initial activation:

```sh
HOME_MANAGER_BACKUP_EXT=pre-nix ./result/activate
```

Apply subsequent changes:

```sh
home-manager switch --flake .#fangguojian
```

## Manual Initialization

Personal identity and credentials are intentionally excluded from declarative configuration.

Git identity must be initialized manually in `~/.gitconfig`.

```ini
[user]
    name = YOUR_NAME
    email = YOUR_EMAIL
```

Verify the identity:

```sh
git var GIT_AUTHOR_IDENT
```

Authentication and service authorization must be performed explicitly by the user.

## Dependency Updates

```sh
nix flake update
home-manager build --flake .#fangguojian
```

Review and validate changes before activation.

## Rollback

List available generations:

```sh
home-manager generations
```

To restore a previous generation, execute its activation script.

## Current Scope

- Shell and terminal interaction
- Command-line utilities
- Source code editing and inspection
- Version control
- Persistent interactive sessions
- Local LLM integration

## Philosophy

Automation establishes capabilities.

Humans establish identity, intent, and authority.

The environment should evolve in response to real problems, not merely the availability of new technologies.
