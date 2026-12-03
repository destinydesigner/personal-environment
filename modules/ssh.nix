{ pkgs, runtime, ... }:

{
  programs.ssh = {
    enable = true;
    package = runtime.preferNative pkgs.openssh;
    enableDefaultConfig = false;
    includes = [ "config.d/*" ];
  };
}
