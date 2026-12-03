{
  imports = [
    ./modules/shell.nix
    ./modules/tools.nix
    ./modules/ssh.nix
  ];

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
