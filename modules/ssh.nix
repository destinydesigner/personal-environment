{
  pkgs,
  runtime,
  ...
}:

{
  programs.ssh = {
    enable = true;
    package = runtime.policy.ssh pkgs.openssh;
    enableDefaultConfig = false;
    includes = [ "config.d/*" ];
  };
}
