{ pkgs, runtime, ... }:

let
  ollama = {
    host = "127.0.0.1";
    port = 11434;
    model = "qwen3.8:27b";
  };
in
{

  home.packages =
    (with pkgs; [
      zellij
      btop
      fd
      ripgrep
      tree
    ])
    ++ builtins.filter (package: package != null) [
      (runtime.preferNative pkgs.vim)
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

    settings = {
      model = "ollama:${ollama.model}";

      clients = [
        {
          type = "openai-compatible";
          name = "ollama";
          api_base = "http://${ollama.host}:${toString ollama.port}/v1";

          models = [
            {
              name = ollama.model;
            }
          ];
          patch = {
            chat_completions = {
              ".*" = {
                body = {
                  reasoning_effort = "none";
                };
              };
            };
          };
        }
      ];
    };
  };
  programs.bat = {
    enable = true;
  };
  programs.git = {
    enable = true;
    package = runtime.preferNative pkgs.git;

    settings = {
      init.defaultBranch = "main";
      user.useConfigOnly = true;
    };
  };
}
