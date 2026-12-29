{
  imports = [
    ./modules/shell.nix
    ./modules/tools.nix
    ./modules/ssh.nix
    ./modules/security.nix
    ./modules/profile-guard.nix
  ];

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;
}
