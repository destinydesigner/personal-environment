{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.personal.security.enable = lib.mkEnableOption "security tools";

  config = lib.mkIf config.personal.security.enable {
    home.packages = with pkgs; [
      nmap
      zenmap
    ];
  };
}
