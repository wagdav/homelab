# Raspberry Pi 4
{ config, lib, pkgs, ... }:
let

  name = "rp4";

in
{
  nixpkgs.system = "aarch64-linux";

  services.journald.settings.Journal = {
    Storage = "volatile";
    RuntimeMaxFileSize = "10M";
  };

  fileSystems."/" =
    {
      device = "/dev/disk/by-label/NIXOS_SD";
      fsType = "ext4";
    };

  networking = {
    hostName = name;
  };

  networking.wireless = {
    enable = true;
    secretsFile = "/etc/secrets/wireless.env";
    networks."Eat-Knit-Code-Repeat".pskRaw = "ext:WIFI_KEY";
    interfaces = [ "wlan0" ];
  };

  hardware = {
    raspberry-pi."4".bluetooth.enable = true;
    enableAllFirmware = true;
  };

  # enableAllFirmware + bluetooth pull in unfree Broadcom firmware, and the
  # Raspberry Pi firmware/overlays installed below come from the unfree
  # raspberrypifw package.
  nixpkgs.config.allowUnfree = true;

  # The SD image's firmware partition. The firmware applies config.txt (from
  # nixos-hardware's defaults) to its device tree, and U-Boot keeps that tree
  # instead of loading the generation's.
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
    # only what a Pi 4 boots with.
    package = pkgs.runCommand "raspberrypi-firmware-pi4" { } ''
      src=${pkgs.raspberrypifw}/share/raspberrypi/boot
      dst=$out/share/raspberrypi/boot
      mkdir -p $dst
      cp $src/bootcode.bin $src/start4*.elf $src/fixup4*.dat $src/bcm2711-*.dtb $dst/
      cp -r $src/overlays $dst/
    '';
  };

  # Full ("real") KMS comes from `dtoverlay=vc4-kms-v3d` in config.txt (the
  # firmware substitutes vc4-kms-v3d-pi4 on a Pi 4). Its default 512 MiB CMA
  # must fit below 768 MiB, but U-Boot puts the initrd just under 512 MiB,
  # which leaves no contiguous 512 MiB block and the kernel falls back to
  # 5 MiB (X then fails to start). 256 MiB always fits above the initrd.
  hardware.raspberry-pi.configtxt.deviceTreeOverlays.all = [
    { vc4-kms-v3d.cma-256 = true; }
  ];

  # The vc4 kernel driver owns the HDMI
  # pipeline and exposes the standard CEC device /dev/cec0 (used by
  # modules/jellyfin-tv.nix); nixos-hardware's fkms-3d option would leave CEC
  # reachable only through /dev/vchiq, and fake KMS is deprecated.

  # Full KMS exposes a DRM device; use the modesetting driver for X.
  services.xserver.videoDrivers = lib.mkBefore [ "modesetting" "fbdev" ];

  boot.kernelParams = [ "snd_bcm2835.enable_hdmi=1" ];

  boot.kernelModules = [ "hidp" ];
}
