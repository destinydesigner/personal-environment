{
  description = "Personal Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      lib = nixpkgs.lib;

      supportedOS = [
        "darwin"
        "linux"
      ];

      supportedArch = [
        "aarch64"
        "x86_64"
      ];

      mkSystem = { os, arch }: "${arch}-${os}";

      supportedSystems = builtins.concatMap (
        os: map (arch: mkSystem { inherit os arch; }) supportedArch
      ) supportedOS;

      forAllSystems = lib.genAttrs supportedSystems;

      currentPlatform = lib.splitString "-" builtins.currentSystem;

      getEnvOr =
        name: fallback:
        let
          value = builtins.getEnv name;
        in
        if value == "" then fallback else value;

      os = getEnvOr "PE_OS" (builtins.elemAt currentPlatform 1);
      arch = getEnvOr "PE_ARCH" (builtins.elemAt currentPlatform 0);

      username = builtins.getEnv "USER";
      homeDirectory = builtins.getEnv "HOME";

      configHome = getEnvOr "XDG_CONFIG_HOME" "${homeDirectory}/.config";
      configPath = "${configHome}/personal-environment/config.json";

      localConfig =
        if builtins.pathExists configPath then builtins.fromJSON (builtins.readFile configPath) else { };

      mkEnvironment =
        {
          os,
          arch,
          username,
          homeDirectory,
          localConfig,
        }:
        assert builtins.elem os supportedOS;
        assert builtins.elem arch supportedArch;
        assert username != "";
        assert homeDirectory != "";

        let
          system = mkSystem { inherit os arch; };

          pkgs = import nixpkgs {
            inherit system;

            config.allowUnfreePredicate =
              pkg:
              builtins.elem (lib.getName pkg) [
                "tart"
              ];
          };

          platform = import ./lib/platform.nix {
            hostPlatform = pkgs.stdenv.hostPlatform;
          };

          runtime = import ./lib/runtime.nix {
            inherit platform;
            policies = localConfig.runtime or { };
          };
        in
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;

          extraSpecialArgs = {
            inherit runtime platform;
          };

          modules = [
            ./home.nix
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
              personal.security.enable = builtins.getEnv "PE_ENABLE_SECURITY" == "1";
            }
          ];
        };
    in
    {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      homeConfigurations.${username} = mkEnvironment {
        inherit
          os
          arch
          username
          homeDirectory
          localConfig
          ;
      };
    };
}
