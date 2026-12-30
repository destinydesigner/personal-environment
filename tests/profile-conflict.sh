#!/bin/sh
# A conflicting package must abort activation before anything changes.
# Runs against a temporary HOME; the real environment is not touched.

set -eu

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

repo=$(cd "$(dirname "$0")/.." && pwd)
cache=${XDG_CACHE_HOME:-$HOME/.cache}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

USER=$(id -un)
HOME="$work/home"
NIX_CONFIG="extra-experimental-features = nix-command flakes"
export USER HOME NIX_CONFIG
unset XDG_CONFIG_HOME XDG_STATE_HOME XDG_DATA_HOME XDG_CACHE_HOME
mkdir "$HOME"

# Prints the store path of a fake package named $1 that provides bin/$2.
fake_package() {
  mkdir -p "$work/$1/bin"
  echo "fake $2" > "$work/$1/bin/$2"
  nix store add --name "$1" "$work/$1"
}

activation=$(XDG_CACHE_HOME="$cache" nix build --impure --no-link --print-out-paths \
  --no-update-lock-file "$repo#homeConfigurations.$USER.activationPackage")

nix profile add "$(fake_package home-manager-path starship)"
nix profile add "$(fake_package gh gh)"
before=$(readlink -f "$HOME/.nix-profile")

if "$activation/activate" > "$work/log" 2>&1; then
  fail "activation succeeded despite the conflict"
fi
grep -q "Activation aborted" "$work/log" || {
  cat "$work/log" >&2
  fail "activation was not stopped by the profile guard"
}
[ "$(readlink -f "$HOME/.nix-profile")" = "$before" ] || fail "profile was modified"
[ ! -e "$HOME/.zshrc" ] || fail ".zshrc was linked"

nix profile remove gh
"$activation/activate"
[ -e "$HOME/.zshrc" ] || fail ".zshrc is missing"
"$HOME/.nix-profile/bin/starship" --version > /dev/null || fail "starship is missing"
git config --global test.writable true || fail "global Git configuration is not writable"

echo "PASS"
