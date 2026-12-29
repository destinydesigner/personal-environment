{ hostPlatform }:

let
  inherit (hostPlatform) isDarwin;
in
{
  inherit (hostPlatform)
    isDarwin
    isLinux
    isAarch64
    isx86_64
    ;

  commands = {
    lsColor = if isDarwin then "-G" else "--color=auto";
  };

  nativePaths = {
    git =
      if isDarwin then
        [
          "/Library/Developer/CommandLineTools/usr/bin/git"
          "/Applications/Xcode.app/Contents/Developer/usr/bin/git"
        ]
      else
        [
          "/usr/bin/git"
          "/bin/git"
        ];

    python3 =
      if isDarwin then
        [
          "/Library/Developer/CommandLineTools/usr/bin/python3"
          "/Applications/Xcode.app/Contents/Developer/usr/bin/python3"
        ]
      else
        [
          "/usr/bin/python3"
          "/bin/python3"
        ];

    zsh = [
      "/bin/zsh"
      "/usr/bin/zsh"
    ];
    vim = [
      "/usr/bin/vim"
      "/bin/vim"
    ];
    ssh = [
      "/usr/bin/ssh"
      "/bin/ssh"
    ];
  };
}
