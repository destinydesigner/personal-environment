let
  platform.nativePaths = {
    existing = [ (toString ./runtime.nix) ];
    missing = [ "/nonexistent-personal-environment-runtime" ];
  };

  defaultRuntime = import ../lib/runtime.nix {
    inherit platform;
  };

  forcedRuntime = import ../lib/runtime.nix {
    inherit platform;

    policies.existing = "nix";
  };

  invalidRuntime = import ../lib/runtime.nix {
    inherit platform;

    policies.existing = "invalid";
  };

in
assert defaultRuntime.policy.existing "fallback" == null;
assert defaultRuntime.policy.missing "fallback" == "fallback";
assert forcedRuntime.policy.existing "fallback" == "fallback";
assert !(builtins.tryEval (invalidRuntime.policy.existing "fallback")).success;

true
