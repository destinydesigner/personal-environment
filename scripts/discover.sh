#!/bin/sh

set -eu

echo "=== Platform ==="
sw_vers
uname -m

echo "=== User Environment ==="
whoami
echo "HOME=$HOME"
echo "SHELL=${SHELL:-unknown}"

echo "=== Installed Tools ==="
for tool in nix home-manager brew git gh; do
    if location=$(command -v "$tool"); then
        printf '%s: %s\n' "$tool" "$location"
    else
        printf '%s: not found in PATH\n' "$tool"
    fi
done

echo "=== Existing Configuration ==="
for file in .zshrc .zshenv .zprofile .gitconfig .config; do
    if [ -e "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
        ls -ld "$HOME/$file"
    fi
done

echo "=== Homebrew Packages ==="

brew_bin=""

if command -v brew >/dev/null 2>&1; then
  brew_bin=$(command -v brew)
else
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$candidate" ]; then
      brew_bin="$candidate"
      break
    fi
  done
fi

if [ -n "$brew_bin" ]; then
  echo "Homebrew executable: $brew_bin"
  "$brew_bin" --version
  "$brew_bin" leaves
  "$brew_bin" list --cask
else
  echo "Homebrew not found"
fi

echo "=== Known Installation Paths ==="

for path in \
  /nix \
  /nix/var/nix/profiles/default/bin/nix \
  "$HOME/.nix-profile/bin/nix" \
  /usr/local/bin/brew \
  /opt/homebrew/bin/brew
do
  if [ -e "$path" ] || [ -L "$path" ]; then
    printf 'FOUND: %s\n' "$path"
  else
    printf 'ABSENT: %s\n' "$path"
  fi
done
