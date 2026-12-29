# Raspberry Pi V1 camera module (OV5647)
{ config, pkgs, ... }:

let

  rpicam-apps_overlay = _final: prev: {
    rpicam-apps = prev.callPackage ./rpicam-apps.nix { };
  };

in

{
  nixpkgs.overlays = [
    rpicam-apps_overlay
  ];

  environment.systemPackages = with pkgs; [
    rpicam-apps
  ];

  systemd.services.rpicam = {
    description = "Raspberry Pi Camera Daemon";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    serviceConfig = {
      ExecStart = ''
        ${pkgs.natscli}/bin/nats reply rpicam \
        --server nats \
        --command="${pkgs.rpicam-apps}/bin/rpicam-still --verbose 0 --immediate --output -"
      '';
      User = "root";
    };
  };
}
