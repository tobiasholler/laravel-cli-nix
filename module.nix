{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.laravel;
in
{
  options.programs.laravel = {
    enable = lib.mkEnableOption "the Laravel CLI";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./package.nix { };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { }";
      description = "The Laravel CLI package to install.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
  };
}
