{
  pkgs,
  runtime,
  platform,
  ...
}:

{
  programs.zsh = {
    enable = true;
    package = runtime.preferNative pkgs.zsh;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    oh-my-zsh.enable = false;

    initContent = ''
      typeset -U path
      path=("$HOME/.nix-profile/bin" $path)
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
