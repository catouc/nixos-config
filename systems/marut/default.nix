{ self, sources, config, lib, pkgs, ... }: {
  imports = [
    self.systemModules.home-manager
    self.systemModules.nix
    self.systemModules.ntp
    self.systemModules.security
    self.systemModules.terminal
    ../../packages/spliit/nixos-module.nix

    "${sources.home-manager}/nixos"
    ./hardware-configuration.nix
  ];

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;

  networking.hostName = "marut";
  networking.domain = "";
  networking.nftables.enable = true;
  networking.nftables.flushRuleset = true;
  networking.firewall = {
    enable = true;
    logRefusedConnections = false;
    allowedTCPPorts = [ 22 80 443 ];
  };

  nixpkgs.overlays = [
    (import ../../packages/spliit/overlay.nix)
  ];

  pb.home-manager = {
    enable = true;
    userModule = ../../home/marut.nix;
  };

  users.users = {
    pb = {
      isNormalUser = true;
      extraGroups = [ "wheel" "spliit" ];
      openssh.authorizedKeys.keys = [
        ''sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAILbWTzMhSpruetqZrxqKuGbZSdjPBtT+utpLScb4y3obAAAABHNzaDo=''
        ''sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIOlJaLeMqxg7P+2lBzSjEbSf6tthaHiHD8IrOlTkFaNQAAAABHNzaDo=''
        ''sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIFdgqbWWmRPcf08grx/ADvz/5nvrxu5yc0QBN1/DiEPRAAAABHNzaDo=''
      ];
    };

    mediawiki = {
      extraGroups = [
        "keys"
      ];
    };

    spliit = {
      isNormalUser = true;
      group = "spliit";
      linger = true;
    };
  };

  users.groups = {
    spliit = {};
  };

  services.fail2ban.enable = true;

  services.mediawiki = {
    enable = true;
    name = "Panapa";
    webserver = "nginx";
    # There is only a default if you configure something for the apache server. I don't care
    # for it so this is necessary to set manually.
    passwordSender = "root@localhost";
    passwordFile = "/run/keys/mediaWikiInitialPassword";
    nginx.hostName = "panapa.catouc.com";
    extraConfig = ''
      # Disable reading by anonymous users
      $wgGroupPermissions['*']['read'] = false;

      # Disable anonymous editing
      $wgGroupPermissions['*']['edit'] = false;

      # Prevent new user registrations except by sysops
      $wgGroupPermissions['*']['createaccount'] = false;
    '';

    extensions = {
      Cargo = pkgs.fetchzip {
        url = "https://github.com/wikimedia/mediawiki-extensions-Cargo/archive/refs/heads/REL1_45.zip";
        hash = "sha256-97r5AVkg/vZsgDmjHkKbOOLrlOQeN41Q6k+Oh4FONtU=";
      };

      "PageForms" = pkgs.fetchzip {
        url = "https://github.com/wikimedia/mediawiki-extensions-PageForms/archive/refs/heads/REL1_45.zip";
        hash = "sha256-krxcDCKVD1kRVxevJo7//HWIi1PH4Ovs4rO0chyCMXk=";
      };
    };
  };

  pb.spliit.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      PubkeyAuthOptions = "touch-required";
    };
  };

  services.silverbullet = {
    enable = true;
    listenPort = 3333;
  };

  services.nginx = {
    enable = true;
    recommendedProxySettings = false;
    recommendedTlsSettings = true;
    commonHttpConfig = ''
      http2 off;
    '';
    virtualHosts."panapa.catouc.com" = {
      forceSSL = true;
      enableACME = true;
      http2 = false;
    };

    virtualHosts."notes.catouc.com" = {
      forceSSL = true;
      enableACME = true;
      http2 = false;

      locations."/" = {
        proxyPass = "http://127.0.0.1:3333";
        recommendedProxySettings = true;
        extraConfig = "proxy_ssl_server_name on;";
      };
    };

    virtualHosts."splitwise.boeschen.me" = {
      forceSSL = true;
      enableACME = true;
      http2 = false;

      locations."/" = {
        proxyPass = "http://127.0.0.1:3000";
        extraConfig = "proxy_ssl_server_name on;";
      };
    };

    virtualHosts."monitoring.catouc.com" = {
      forceSSL = true;
      enableACME = true;
      http2 = false;

      locations."/" = {
        proxyPass = "http://127.0.0.1:8090";
        extraConfig = "proxy_ssl_server_name on;";
        proxyWebsockets = true;
      };
    };

    virtualHosts."pictures.catouc.com" = {
      forceSSL = true;
      enableACME = true;
      http2 = false;

      locations."/" = {
        proxyPass = "https://10.1.0.10";
        extraConfig = ''
          proxy_set_header Host photos.catouc.com;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Host $host;
          proxy_set_header X-Forwarded-Proto https;

          proxy_ssl_server_name on;
          proxy_ssl_name photos.catouc.com;
          proxy_ssl_verify off;
        '';
      };
    };

  };

  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };

  services.beszel.hub.enable = true;
  services.beszel.agent = {
    enable = true;
    environmentFile = /var/secrets/beszel;
  };

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_19;
    ensureDatabases = [ "spliit" ];
    ensureUsers = [
      {
        name = "spliit";
        ensureDBOwnership = true;
      }
    ];
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "acme@philipp.boeschen.me";
  };

  environment.systemPackages = with pkgs; [
    git
    htop
    vim
    tmux
  ];

  system.stateVersion = "23.05";
}
