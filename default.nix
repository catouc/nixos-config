{
  self ? (import ./. { }),
  sources ? (import ./.tack),
  nixpkgs ? sources.nixpkgs,
  ...
}:
let
  nixos =
    nixpkgs: config:
    import "${nixpkgs}/nixos/lib/eval-config.nix" {
      modules = [ config ];
      specialArgs = {
        inherit nixpkgs self sources;
      };
    };
in
{
  inherit self sources;

  outPath = ./.;

  system.changeling = nixos nixpkgs ./systems/changeling;
}
