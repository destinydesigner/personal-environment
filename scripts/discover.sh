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
if command -v brew >/dev/null 2>&1; then
    brew leaves
    brew list --cask
fi
