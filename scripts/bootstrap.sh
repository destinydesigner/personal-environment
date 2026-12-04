#!/bin/sh

set -eu

log() {
  printf '[bootstrap] %s\n' "$*"
}

fail() {
  printf '[bootstrap] ERROR: %s\n' "$*" >&2
  exit 1
}

detect_platform() {
  log "Detecting platform"

  os=$(uname -s)
  arch=$(uname -m)

  case "$os" in
    Darwin) os=darwin ;;
    Linux)  os=linux ;;
    *) fail "Unsupported OS: $os" ;;
  esac

  case "$arch" in
    arm64|aarch64) arch=aarch64 ;;
    x86_64)        arch=x86_64 ;;
    *) fail "Unsupported architecture: $arch" ;;
  esac

  log "OS: $os"
  log "Architecture: $arch"
  log "User: $(id -un)"
  log "Home: $HOME"
}

load_nix_environment() {
  if command -v nix >/dev/null 2>&1; then
    return 0
  fi

  for profile in \
    /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh \
    "$HOME/.nix-profile/etc/profile.d/nix.sh"
  do
    if [ -r "$profile" ]; then
      log "Loading Nix environment: $profile"

      set +u
      . "$profile"
      set -u

      if command -v nix >/dev/null 2>&1; then
        return 0
      fi
    fi
  done

  return 1
}

install_nix() {
  log "Installing Nix"

  [ -t 0 ] || fail "Nix installation requires an interactive terminal"

  installer=$(mktemp)
  trap 'rm -f "$installer"' EXIT

  curl --proto '=https' --tlsv1.2 -fsSL \
    https://nixos.org/nix/install \
    -o "$installer"

  sh "$installer" --daemon

  rm -f "$installer"
  trap - EXIT
}

ensure_nix() {
  log "Checking Nix availability"

  if ! load_nix_environment; then
    if [ -e /nix ]; then
      fail "Existing Nix installation detected but unavailable"
    fi

    if [ "$allow_install_nix" != "yes" ]; then
      fail "Nix installation required. Rerun with --install-nix"
    fi

    install_nix

    load_nix_environment || fail "Nix unavailable after installation"
  fi

  log "Nix is available"
  nix --version

  log "Verifying Nix store"
  nix-store --verify --check-contents >/dev/null

  log "Nix is ready"
}

flakes_enabled() {
  features=$(
    nix --extra-experimental-features nix-command config show |
      sed -n 's/^experimental-features = //p'
  )

  case " $features " in
    *" flakes "*) ;;
    *) return 1 ;;
  esac

  # Verify without temporary feature overrides.
  nix config show >/dev/null 2>&1
}

ensure_flakes() {
  log "Checking Nix experimental features"

  if flakes_enabled; then
    log "Nix command and flakes are already enabled"
    return 0
  fi

  config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/nix"
  config_file="$config_dir/nix.conf"

  if [ -L "$config_file" ]; then
    fail "Nix configuration is a symbolic link: $config_file"
  fi

  mkdir -p "$config_dir"

  log "Enabling nix-command and flakes in $config_file"

  printf '\nextra-experimental-features = nix-command flakes\nmax-jobs = auto\n' \
    >> "$config_file"

  flakes_enabled || fail "Failed to enable experimental features"

  log "Nix command and flakes are ready"
}

deploy_environment() {
  log "Building personal environment"

  flake_ref="github:destinydesigner/personal-environment/feature/bootstrap"
  username=$(id -un)

  activation_path=$(nix build \
    --impure \
    --no-link \
    --print-out-paths \
    "${flake_ref}#homeConfigurations.${username}.activationPackage")

  log "Activating personal environment"

  "$activation_path/activate"

  log "Personal environment is ready"
}

main() {
  allow_install_nix=no

  for arg in "$@"; do
    case "$arg" in
      --install-nix) allow_install_nix=yes ;;
      *) fail "Unknown argument: $arg" ;;
    esac
  done

  detect_platform
  ensure_nix
  ensure_flakes
  deploy_environment
}

main "$@"
