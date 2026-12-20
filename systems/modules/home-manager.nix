{ self, sources, config, lib, pkgs, ... }:
with lib;
let
  cfg = config.pb.home-manager;
in
{
  options.pb.home-manager = {
    enable = mkEnableOption "Enable the default home-manager parts for all systems";

    userModule = mkOption {
      type = types.path;
    };

    defaultImports = mkOption {
      type = types.listOf types.deferredModule;
      default = [
        self.homeModules.base_packages
        self.homeModules.common
        self.homeModules.shell
        self.homeModules.terminal
        self.homeModules.editor
      ];
    }; 
  };

  config = mkIf cfg.enable {
    home-manager.useGlobalPkgs = true;
    home-manager.useUserPackages = true;
    home-manager.extraSpecialArgs = { inherit self sources; };
    home-manager.users.pb = {
      imports = [
        cfg.userModule
      ] ++ cfg.defaultImports;
    };
  };
}
