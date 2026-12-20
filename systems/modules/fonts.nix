{ config, lib, pkgs, ... }:
with lib;
let
  cfg = config.pb.fonts;
in
{
  options.pb.fonts = {
    enable = mkEnableOption "Enable fonts for the system";
  };

  config = mkIf cfg.enable {
    # Font config, nerdfonts can be big so maybe an
    # override would be useful for mobile systems
    # My main font configured for everything is
    # "DroidSansM Nerd Font Mono"
    fonts = {
      fontDir.enable = true;
      fontconfig.enable = true;
      enableDefaultPackages = true;
      packages = [
        pkgs.nerd-fonts.droid-sans-mono
      ];
    };
  };
}
