{ platform }:

{
  preferNative = package: if platform.isDarwin then null else package;
}
