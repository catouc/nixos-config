{ self, sources, config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ../modules/boot.nix
    ../modules/nix.nix
    ../modules/locale.nix
    ../modules/mullvad.nix
    ../modules/ntp.nix
    ../modules/security.nix
    ../modules/sound.nix
    ../modules/user.nix
    ../modules/windowmanager.nix
    ../modules/redshift.nix
    "${sources.home-manager}/nixos"

    (import ../modules/fonts.nix { pkgs = pkgs; })
    (import ../modules/network.nix {
      networkManagerEnabled = true;
      hostName = "changeling";
    })
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.extraSpecialArgs = { inherit self sources; };
  home-manager.users.pb = {
    imports = [
      ../../home/modules/base_packages.nix
      ../../home/modules/common.nix
      ../../home/modules/shell.nix
      ../../home/modules/terminal.nix
      ../../home/modules/editor.nix

      ../../home/changeling.nix
    ];

  };


  networking.nftables.enable = true;
  networking.nftables.flushRuleset = true;
  networking.nameservers = [ "1.1.1.1" "4.4.4.4" ];

  pb.locale.enable = true;

  pb.mullvad = {
    enable = true;
    portBypasses = [ 22 ];
    localHostBypasses = [
      {
        ipv4="192.168.178.0/24";
        ports=[ 22 443 ];
      }
    ];
  };

  # Conflicts with ssh.startAgent somehow
  # TODO: Investigate if I can just turn off all of gnome?
  services.gnome.gcr-ssh-agent.enable = false;
  programs.ssh.startAgent = true;
  pb.windowmanager.enable = true;

  programs.steam.enable = true;
  programs.steam.gamescopeSession.enable = true;
  programs.gamemode.enable = true;
  programs.tack.enable = true;

  hardware.bluetooth.enable = true;

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  services.tiddlywiki.enable = true;

  powerManagement.powertop.enable = true;
  services.tlp.enable = true;

  virtualisation.docker.enable = true;

  services.fwupd.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  system.stateVersion = "22.05";
}

