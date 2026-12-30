{
  self ? (import ./. { }),
  sources ? (import ./.tack),
  nixpkgs ? sources.nixpkgs,
  ...
}:
let
  lib = nixpkgs.lib;
  nixos =
    nixpkgs: config:
    import "${nixpkgs}/nixos/lib/eval-config.nix" {
      modules = [ config ];
      specialArgs = {
        inherit nixpkgs self sources;
      };
    };

  modules = moduleDir: builtins.listToAttrs (map (path: {
    name = lib.removeSuffix ".nix" (baseNameOf path);
    value = import path;
  }) (builtins.filter
    (path: lib.hasSuffix ".nix" (toString path) && baseNameOf path != "default.nix")
    (lib.filesystem.listFilesRecursive moduleDir)
  ));

  systemModules = modules ./systems/modules;
  homeModules = modules ./home/modules;
in
{
  inherit self sources homeModules systemModules;

  outPath = ./.;

  nixosConfigurations.changeling = nixos nixpkgs ./systems/changeling;
  nixosConfigurations.gargoyle = nixos nixpkgs ./systems/gargoyle;
  nixosConfigurations.marut = nixos nixpkgs ./systems/marut;
}
