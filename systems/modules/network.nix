{ config, lib, pkgs, ... }:
with lib;
let
  cfg = config.pb.network;
in
{
  options.pb.network = {
    enable = mkEnableOption "Enable networking configuration";

    nameServers = mkOption {
      type = types.listOf types.str;
      default = [ "1.1.1.1" "9.9.9.9" ];
    };

    hostName = mkOption {
      type = types.str;
    };
  };

  config = mkIf cfg.enable {
    networking.hostName = cfg.hostName;
    networking.networkmanager.enable = true;
    networking.nameservers = cfg.nameServers;
    networking.nftables.enable = true;
    networking.nftables.flushRuleset = true;
  };
}
