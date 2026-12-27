# laravel-cli-nix

The [Laravel CLI](https://github.com/laravel/cli) for NixOS, built from source. It creates and runs
Laravel applications in Rust, PHP and Go.

## Try it

```bash
nix run github:tobiasholler/laravel-cli-nix -- --version
```

## Install without flakes

In `configuration.nix`:

```nix
{ config, pkgs, ... }:
let
  laravel-cli = builtins.fetchTarball {
    url = "https://github.com/tobiasholler/laravel-cli-nix/archive/COMMIT_HASH.tar.gz";
    sha256 = "...";
  };
in
{
  imports = [
    ./hardware-configuration.nix
    "${laravel-cli}/module.nix"
  ];

  programs.laravel.enable = true;
}
```

Get the `sha256` with:

```bash
nix-prefetch-url --unpack https://github.com/tobiasholler/laravel-cli-nix/archive/COMMIT_HASH.tar.gz
```

## Install with flakes

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    laravel-cli = {
      url = "github:tobiasholler/laravel-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, laravel-cli, ... }: {
    nixosConfigurations.YOUR_HOSTNAME = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        laravel-cli.nixosModules.default
        { programs.laravel.enable = true; }
      ];
    };
  };
}
```

## Language toolchains

Only the CLI is installed. Provide the tools for your language per project, for example for Rust:

```bash
nix-shell -p cargo rustc gcc nodejs git
laravel new example-app --rust
```

Without them, the CLI may offer to install Rust or Go itself. Decline that on NixOS.

## Good to know

- The CLI's self-update is removed. Update through Nix instead.
- `pkgs.laravel` in nixpkgs is the older PHP installer. It also provides a `laravel` command, so
  install only one of them.
- Rust 1.99 or later is needed to build the package, which NixOS 26.11 has.

## Updating the package

1. Set the new `version` in `package.nix`.
2. Set `hash` and `cargoHash` to `lib.fakeHash`.
3. Run `nix build`. It fails and prints the correct `hash`. Fill it in, then repeat for `cargoHash`.
