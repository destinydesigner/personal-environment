{
  platform,
  policies ? { },
}:

let
  resolve =
    name: nativePaths: package:
    let
      policy = policies.${name} or "auto";
      nativeExists = builtins.any builtins.pathExists nativePaths;
    in
    if policy == "nix" then
      package
    else if policy == "auto" then
      if nativeExists then null else package
    else
      throw "Invalid runtime policy for ${name}: ${policy}";
in
{
  policy = builtins.mapAttrs resolve platform.nativePaths;
}
