{
  config,
  lib,
  pkgs,
  runtime,
  platform,
  ...
}:

{
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
  ];

  programs.zsh = {
    enable = true;
    package = runtime.policy.zsh pkgs.zsh;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh.enable = false;

    envExtra = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
        . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
      fi
    '';

    initContent = ''
      typeset -U path
      path=("$HOME/.nix-profile/bin" $path)
    ''
    + lib.optionalString platform.isDarwin ''
      if [[ -d /run/current-system/sw/bin ]]; then
        path=(/run/current-system/sw/bin $path)
      fi
    '';

    shellAliases = {
      ls = "ls ${platform.commands.lsColor}";
      ll = "ls -lh ${platform.commands.lsColor}";
      l = "ls -lh ${platform.commands.lsColor}";
      la = "ls -a ${platform.commands.lsColor}";
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
    presets = [ "pastel-powerline" ];
  };

  programs.atuin = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      auto_sync = false;
    };
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
