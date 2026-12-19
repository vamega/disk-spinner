{
  lib,
  rustPlatform,
}:
rustPlatform.buildRustPackage {
  pname = "disk-spinner";
  version = (builtins.fromTOML (builtins.readFile ./Cargo.toml)).package.version;
  src = let
    fs = lib.fileset;
  in
    fs.toSource {
      root = ./.;
      fileset = fs.unions [
        ./Cargo.toml
        ./Cargo.lock
        ./src
      ];
    };

  doCheck = false; # The sandbox blocks io_uring, which makes testing this program impossible.
  cargoLock = {
    lockFile = ./Cargo.lock;
    outputHashes = {
      "shishua-0.2.0" = "sha256-jP8+tWuXxISk4MFco8a0HWTQz6dC9UvVnufqR15EIYw=";
    };
  };
  meta.mainProgram = "disk-spinner";
}
