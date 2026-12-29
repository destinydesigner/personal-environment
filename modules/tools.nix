{
  pkgs,
  lib,
  runtime,
  platform,
  ...
}:

{

  home.packages =
    (with pkgs; [
      zellij
      btop
      fd
      gh
      ripgrep
      tree
      uv
    ])
    ++ lib.optionals (platform.isDarwin && platform.isAarch64) [
      pkgs.macmon
    ]
    ++ builtins.filter (package: package != null) [
      (runtime.policy.python3 pkgs.python3)
      (runtime.policy.vim pkgs.vim)
    ];

  home.file.".vimrc".text = ''
    syntax on
    filetype plugin indent on
    set number
    set background=dark

    set expandtab
    set tabstop=2
    set shiftwidth=2
    set softtabstop=2
  '';

  programs.aichat = {
    enable = true;
  };
  programs.bat = {
    enable = true;
  };
  programs.git = {
    enable = true;
    package = runtime.policy.git pkgs.gitMinimal;

    settings = {
      init.defaultBranch = "main";
      user.useConfigOnly = true;
    };
  };
}
