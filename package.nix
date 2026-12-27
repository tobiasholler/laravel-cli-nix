{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  curl,
  gnutar,
  gzip,
  go,
  php,
  writableTmpDirAsHomeHook,
  writeShellScriptBin,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "laravel-cli";
  version = "0.5.5";

  src = fetchFromGitHub {
    owner = "laravel";
    repo = "cli";
    tag = "v${finalAttrs.version}";
    hash = "sha256-EX0BiIX2yM0LOc9sHgXsOw/QMuurlfRBUx8yMLqS+54=";
  };

  cargoHash = "sha256-JJrNqKTx7oZnA8b4Qmb8YDRa+3nZ2Tiu5oyKOGVPXSY=";

  # `laravel new` offers to update itself by running the upstream installer, which would put a
  # second, unmanaged copy in ~/.laravel/bin. Updates come through Nix instead.
  postPatch = ''
    substituteInPlace src/new/mod.rs \
      --replace-fail "update::check(interactive)?;" ""
  '';

  nativeBuildInputs = [ makeWrapper ];

  # The tests serve fake GitHub releases on localhost and run small Rust, Go and PHP applications.
  # None of these end up in the installed package.
  nativeCheckInputs = [
    curl
    go
    php
    writableTmpDirAsHomeHook
    # The CLI only checks that npm exists before the tests reach what they cover.
    (writeShellScriptBin "npm" "exit 0")
  ];

  # Some tests expect plain text, but Nix builds run in a pseudo-terminal, which turns colors on.
  preCheck = ''
    export NO_COLOR=1
  '';

  # Only what the CLI itself always needs. Language toolchains come from the user's environment,
  # so that each project can choose its own versions.
  postInstall = ''
    wrapProgram $out/bin/laravel \
      --suffix PATH : ${
        lib.makeBinPath [
          curl
          gnutar
          gzip
        ]
      }
  '';

  meta = {
    description = "Create Laravel applications and run their commands";
    homepage = "https://github.com/laravel/cli";
    changelog = "https://github.com/laravel/cli-releases/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "laravel";
    platforms = lib.platforms.linux;
  };
})
