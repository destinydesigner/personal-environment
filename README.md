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
| Bootstrap | Environment initialization and deployment |
| Nix Flakes | Dependency resolution and version locking |
| Home Manager | User-level packages and configuration |
| Runtime Policy | Native capability detection and package provisioning decisions |
| Homebrew | Applications and tools not yet managed by Nix |
| Human | Identity, credentials, and authorization |
| Git | Configuration history and change tracking |

## Repository Structure

```text
.
├── flake.nix
├── flake.lock
├── home.nix
├── lib/
│   ├── platform.nix
│   └── runtime.nix
├── modules/
│   ├── shell.nix
│   ├── tools.nix
│   ├── ssh.nix
│   ├── security.nix
│   └── profile-guard.nix
├── scripts/
│   ├── bootstrap.sh
│   └── discover.sh
└── tests/
    ├── runtime.nix
    └── profile-conflict.sh
```

## Deployment

### Bootstrap

Initialize a new machine from an interactive terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/destinydesigner/personal-environment/main/scripts/bootstrap.sh -o /tmp/bootstrap.sh && sh /tmp/bootstrap.sh --install-nix
```

Bootstrap installs Nix if authorized, enables the required experimental features, and builds and activates the personal environment.

No preinstalled Git, Homebrew, or Home Manager is required.

Bootstrap can be executed repeatedly to converge the environment toward the declared state.

Omit `--install-nix` to prevent Bootstrap from installing Nix.

### Direct Deployment

If Nix is already installed and flakes are enabled, the environment can be deployed directly without Bootstrap.

From a local repository, build without activation:

```sh
nix build --impure ".#homeConfigurations.$(id -un).activationPackage"
```

Initial activation:

```sh
./result/activate
```

Apply subsequent changes:

```sh
home-manager switch --flake ".#$(id -un)" --impure
```

Alternatively, build and activate directly from GitHub without cloning the repository:

```sh
activation_path=$(nix build \
  --impure \
  --no-link \
  --print-out-paths \
  "github:destinydesigner/personal-environment/main#homeConfigurations.$(id -un).activationPackage")

"$activation_path/activate"
```

Both deployment methods use the same declarative configuration and Runtime Policy.

## Runtime Policy

Native first, Nix fallback.

For tools with a Runtime Policy, native availability is evaluated at deployment time. Nix provides the corresponding package when the native implementation is absent.

Runtime policies can be explicitly overridden through a local configuration file:

```text
${XDG_CONFIG_HOME:-$HOME/.config}/personal-environment/config.json
```

Example:

```json
{
  "runtime": {
    "git": "nix"
  }
}
```

Supported policies:

| Policy | Behavior |
|---|---|
| `auto` | Prefer native when present, otherwise use Nix |
| `nix` | Always use the Nix-provided package |

The default policy is `auto`. No local configuration file is required.

Currently managed runtime policies: `git`, `python3`, `zsh`, `ssh`, and `vim`.

The local configuration expresses user intent, not discovered machine state. It is not managed by Home Manager.

Native presence detection does not guarantee executable health.

## Manual Initialization

Personal identity and credentials are intentionally excluded from declarative configuration.

Git reads two global files:

| File | Owner |
|---|---|
| `~/.config/git/config` | Declared by this repository, read-only |
| `~/.gitconfig` | User and tools such as `git config --global`; takes precedence |

Activation creates an empty `~/.gitconfig` when it is missing and never changes an existing one.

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

For GitHub, run `gh auth login`. Git over HTTPS then uses that login; `gh auth setup-git` is not required.

## Dependency Updates

```sh
nix flake update
home-manager build --flake ".#$(id -un)" --impure
```

Review and validate changes before activation.

## Activation Failures

Packages installed manually with `nix profile add` can conflict with packages declared here. Activation checks for this first and aborts before changing anything.

If activation reports `Activation aborted`, the current environment is intact. Remove the conflicting package named in the error, then activate again:

```sh
nix profile remove <name>
```

If commands have already disappeared from the shell, restore the previous profile. Repeat until they return. The full path works even when `PATH` is broken:

```sh
/nix/var/nix/profiles/default/bin/nix profile rollback
```

To avoid conflicts, declare long-lived tools in `modules/tools.nix` instead of using `nix profile add`.

## Rollback

List available generations:

```sh
home-manager generations
```

To restore a previous generation, execute its activation script.

## Current Scope

- Environment initialization and deployment
- Runtime capability detection and package provisioning
- Shell and terminal interaction
- Command-line utilities
- Source code editing and inspection
- Version control
- Persistent interactive sessions
- Local LLM integration

## Platform Validation

| Platform | Status |
|---|---|
| macOS (Apple Silicon) | Bootstrap and direct deployment verified |
| Linux (aarch64) | Not yet verified |
| Linux (x86_64) | Not yet verified |

## Philosophy

Automation establishes capabilities.

Humans establish identity, intent, and authority.

The environment should evolve in response to real problems, not merely the availability of new technologies.
