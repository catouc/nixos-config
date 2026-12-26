{ self, sources, config, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    self.systemModules.boot
    self.systemModules.fonts
    self.systemModules.home-manager
    self.systemModules.locale
    self.systemModules.network
    self.systemModules.nix
    self.systemModules.ntp
    self.systemModules.security
    self.systemModules.sound
    self.systemModules.user
    self.systemModules.windowmanager
    "${sources.home-manager}/nixos"
  ];

  pb.home-manager = {
    enable = true;
    userModule = ../../home/changeling.nix;
  };

  pb.network = {
    enable = true;
    hostName = "changeling";
  };

  pb.locale.enable = true;
  pb.fonts.enable = true;

  # Conflicts with ssh.startAgent somehow
  # TODO: Investigate if I can just turn off all of gnome?
  services.gnome.gcr-ssh-agent.enable = false;
  programs.ssh.startAgent = true;
  pb.windowmanager.enable = true;

  programs.tack.enable = true;

  hardware.bluetooth.enable = true;

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  powerManagement.powertop.enable = true;
  services.tlp.enable = true;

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

