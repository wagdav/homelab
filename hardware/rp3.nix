# Raspberry Pi 3
{ config, lib, pkgs, ... }:
let

  name = "rp3";

in
{
  nix.settings.max-jobs = lib.mkDefault 4;
  nixpkgs.system = "aarch64-linux";

  networking.wireless = {
    enable = true;
    secretsFile = "/etc/secrets/wireless.env";
    networks."Eat-Knit-Code-Repeat".pskRaw = "ext:WIFI_KEY";
    interfaces = [ "wlan0" ];
  };

  hardware.enableRedistributableFirmware = true;

  services.journald.settings.Journal = {
    Storage = "volatile";
    RuntimeMaxFileSize = "10M";
  };

  fileSystems."/" =
    {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
    };

  # The firmware partition of the SD image. The firmware reads config.txt and
  # applies its dtoverlays (e.g. camera_auto_detect for the camera module) to
  # its own device tree; U-Boot then keeps that tree instead of loading the
  # generation's, so the overlays take effect.
  fileSystems."/boot/firmware" = {
    device = "/dev/disk/by-label/FIRMWARE";
    fsType = "vfat";
    options = [ "nofail" ];
  };

  hardware.raspberry-pi.firmware = {
    enable = true;
    uboot.enable = true;
  };

  networking = {
    hostName = name;
  };
}
