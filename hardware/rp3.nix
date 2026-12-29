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

    # The SD image's firmware partition is only 30 MiB, and the full
    # raspberrypifw (GPU firmware and DTBs for every board, ~26 MB) doesn't
    # fit next to the temporary copies the install script makes. Install
    # only what a Pi 3 boots with.
    package = pkgs.runCommand "raspberrypi-firmware-pi3" { } ''
      src=${pkgs.raspberrypifw}/share/raspberrypi/boot
      dst=$out/share/raspberrypi/boot
      mkdir -p $dst
      cp $src/bootcode.bin $src/start.elf $src/start_*.elf $src/fixup.dat $src/fixup_*.dat $src/bcm2710-rpi-3-*.dtb $dst/
      cp -r $src/overlays $dst/
    '';
  };

  networking = {
    hostName = name;
  };
}
