{ config, lib, ... }:

{
  # Home Manager removes the old package set before adding the new one, so a
  # failed add leaves the shell without its tools. Rehearse on a scratch profile.
  home.activation.checkProfileConflicts = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
    function rehearseProfile() {
      ln -s "$(readlink -e "$HOME/.nix-profile")" "$1/profile" \
        && nixProfileList home-manager-path \
          | xargs -r nix profile remove --profile "$1/profile" \
        && nix profile add --profile "$1/profile" ${config.home.path}
    }

    if [[ -e $HOME/.nix-profile/manifest.json ]]; then
      rehearsalDir="$(mktemp -d)"
      if ! rehearsalOutput="$(rehearseProfile "$rehearsalDir" 2>&1)"; then
        rm -rf "$rehearsalDir"
        printf '%s\n' "$rehearsalOutput" >&2
        errorEcho "Activation aborted: the new packages cannot be added to your Nix profile."
        errorEcho "Nothing was changed. Remove the conflicting package shown above"
        errorEcho "(nix profile remove <name>), then activate again."
        exit 1
      fi
      rm -rf "$rehearsalDir"
      unset rehearsalDir rehearsalOutput
    fi
    unset -f rehearseProfile
  '';
}
