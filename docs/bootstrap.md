# Bootstrap & Readiness Check

- **Status:** Draft
- **Branch:** `feature/bootstrap`
- **Created:** 2026-12-03

## 1. Motivation

The personal environment is currently managed through Nix Flakes and Home Manager. Its packages and configurations are declarative, version-controlled, and reproducible.

However, deploying the environment on a new machine still requires manual knowledge of the installation sequence and prerequisites.

The goal is to provide a standardized installation entry point that makes the environment distributable, repeatable, and easy to initialize.

## 2. Target Experience

A user should eventually be able to initialize the environment through a single installation entry point:

```sh
curl -fsSL <installer-url> | sh
```

Downloading, reviewing, and executing the installer separately must also be supported.

The distribution URL and implementation are not yet decided.

## 3. Design Principles

### Declarative by Default

The installer must not duplicate package definitions or configuration logic already managed by Nix and Home Manager.

### Minimal Bootstrap

Bootstrap should establish only the prerequisites necessary to deploy the declarative environment.

### Explicit Human Authority

Identity, credentials, permissions, and authorization must be provided or approved by humans.

Automation must not invent identities, silently grant permissions, or bypass required human decisions.

### Fail Closed

When a required prerequisite is missing, the corresponding operation must stop with an actionable explanation.

### Idempotency

Repeated execution must not corrupt, duplicate, or unnecessarily modify an existing environment.

### Resumability

Users must be able to complete missing prerequisites and rerun the installer without restarting the entire process from scratch.

### Verifiability

Installation code must be inspectable and version-controlled. Dependency sources and versions should be pinned where practical.

### Minimal Complexity

Introduce abstractions and dependencies only when justified by actual requirements.

## 4. Proposed Lifecycle

```text
Preflight Check
      |
      v
Bootstrap
      |
      v
Declarative Deployment
      |
      v
Human Initialization
      |
      v
Readiness Check
      |
      v
Operational Environment
```

This is a conceptual lifecycle. Some human authorization, particularly private repository access, may be required before deployment.

## 5. Responsibility Boundaries

| Component | Responsibility |
|---|---|
| Installer | Installation entry point and orchestration |
| Preflight | Validate platform and prerequisites |
| Bootstrap | Establish required infrastructure |
| Nix Flakes | Dependency resolution and version locking |
| Home Manager | Declarative environment deployment |
| Human | Identity, credentials, and authorization |
| Readiness Check | Validate operational capabilities |

## 6. Initial Scope

The first implementation targets Apple Silicon macOS.

Potential capabilities:

- Operating system and architecture detection.
- Nix installation and availability checks.
- Flake support verification.
- Repository access verification.
- Home Manager deployment.
- Git identity initialization checks.
- Clear failure messages and recovery instructions.

Linux support may be introduced later when there is an actual deployment requirement.

## 7. Security Considerations

The personal environment repository is private.

The installer distribution mechanism must be separated from private repository authorization where necessary.

The installer must not:

- Embed credentials or access tokens.
- Automatically weaken system security settings.
- Overwrite unmanaged user configuration without explicit approval.
- Assume authorization to access private resources.
- Execute arbitrary unverified remote code as an implicit dependency.

## 8. Open Design Questions

- Where should the installer be hosted?
- How should installer releases be versioned and verified?
- Should Nix installation be automated or treated as a human-approved prerequisite?
- How should private repository authentication be established?
- Which missing capabilities should block installation?
- Which capabilities should remain optional?
- How should existing unmanaged configurations be handled?
- How should installation, upgrade, and recovery differ?

## 9. Non-Goals

- Reimplementing Nix or Home Manager.
- Building a general-purpose package manager.
- Automatically provisioning personal identities or credentials.
- Supporting every operating system from the beginning.
- Introducing an orchestration framework before it is needed.

## 10. Implementation Roadmap

- [x] Create a dedicated development branch.
- [x] Document motivation, scope, and design principles.
- [ ] Define the installer interface and execution contract.
- [ ] Resolve installer distribution and repository authentication.
- [ ] Define preflight requirements.
- [ ] Implement a minimal preflight check.
- [ ] Implement bootstrap operations.
- [ ] Integrate declarative deployment.
- [ ] Define human initialization requirements.
- [ ] Implement readiness checks.
- [ ] Verify idempotency and resumability.
- [ ] Test installation in a clean environment.
- [ ] Review security boundaries.
- [ ] Merge into the main branch.

## 11. Development Handoff

No implementation has been started.

The existing environment on the main branch is operational. Bootstrap development must not unnecessarily disrupt it.

The next development session should begin by defining the installer interface and execution contract, rather than immediately writing installation scripts.

All implementation decisions should be evaluated against the design principles documented above.

## 12. Core Philosophy

Automation establishes capabilities.

Humans establish identity, intent, and authority.

A reproducible environment must preserve human control, not eliminate it.

## 13. Convergence Model

Bootstrap is not merely an installation procedure. It is a constrained state convergence mechanism.

Given a supported initial environment, Bootstrap should converge its managed state toward the declaratively defined desired state while preserving unmanaged resources and respecting human authority.

A greenfield deployment is a special case of brownfield deployment.

### Required Properties

- Convergence
- Idempotency
- Non-destructiveness
- Resumability
- Drift correction
- Fail-closed behavior
- Portability

### Experimental Environment

An existing Mac mini without Nix management will serve as the initial brownfield deployment target.

The MacBook Pro remains the stable reference environment.

The Mac mini must not be reset or artificially cleaned before the experiment. Its existing state is part of the test input.

Bootstrap must distinguish between managed state, unmanaged state, and state requiring explicit human intervention.

Successful convergence must be verified through observable postconditions rather than installation exit codes alone.
