{
  config,
  inputs,
  pkgs,
  lib,
  modulesPath,
  stateVersion,
  user,
  ...
}:
let
  typecoverResume = pkgs.writeShellScript "surface-typecover-resume" ''
    ${pkgs.coreutils}/bin/sleep 1
    for intf in /sys/bus/usb/drivers/usbhid/*:1.3; do
      [ -e "$intf" ] || continue
      dev=$(${pkgs.coreutils}/bin/dirname "$(${pkgs.coreutils}/bin/readlink -f "$intf")")
      [ "$(cat "$dev/idVendor" 2>/dev/null)" = "045e" ] || continue
      [ "$(cat "$dev/idProduct" 2>/dev/null)" = "09b5" ] || continue
      name=$(${pkgs.coreutils}/bin/basename "$intf")
      echo "$name" > /sys/bus/usb/drivers/usbhid/unbind
      ${pkgs.coreutils}/bin/sleep 0.5
      echo "$name" > /sys/bus/usb/drivers/usbhid/bind
      ${pkgs.util-linux}/bin/logger -t surface-typecover-resume "rebound $name after resume"
    done
  '';
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "nvme"
    "usb_storage"
    "usbhid"
    "sd_mod"
    "rtsx_pci_sdmmc"
    "uas"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];
  boot.extraModulePackages = [ ];
  boot.blacklistedKernelModules = [ "ipu3_imgu" ]; # block camera because it breaks wireplumber and sound

  services = {
    thermald = {
      enable = true;
      configFile = ./thermal-conf.xml;
    };
  };

  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver # LIBVA_DRIVER_NAME=iHD
      intel-vaapi-driver # LIBVA_DRIVER_NAME=i965 (older but works better for Firefox/Chromium)
      libvdpau-va-gl
    ];
  };
  hardware.firmware = [
    pkgs.ivsc-firmware
  ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/047c901f-696a-444e-ae42-59f9ba7d42a2";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/D7A0-0D40";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 10 * 1024; # 10GB
    }
  ];

  console = {
    keyMap = "us";
  };
  i18n.defaultLocale = "en_US.UTF-8";
  time.timeZone = "Europe/Berlin";
  networking = {
    hostName = "sgo2";
    useDHCP = lib.mkDefault true;
    firewall.enable = true;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users = {
      "${user}" = import ./home.nix;
    };
    extraSpecialArgs = {
      inherit
        inputs
        user
        stateVersion
        ;
    };
  };
  powerManagement.resumeCommands = "${typecoverResume}";

  nix.settings.trusted-users = [
    "root"
    "${user}"
    "@wheel"
  ];

  services.journald.settings.Journal = {
    SystemMaxUse = "500M";
    SystemMaxFileSize = "50M";
    MaxRetentionSec = "30d";
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  system.stateVersion = stateVersion;
}
