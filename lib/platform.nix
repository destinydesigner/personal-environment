{ hostPlatform }:

{
  inherit (hostPlatform)
    isDarwin
    isLinux
    isAarch64
    isx86_64
    ;

  commands = {
    lsColor = if hostPlatform.isDarwin then "-G" else "--color=auto";
  };
}
