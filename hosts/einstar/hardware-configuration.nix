{ config, lib, modulesPath, ... }:

{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  # Include both possible Go 3 storage drivers until the actual SSD is
  # inspected on the live system. The 128 GB model is normally NVMe.
  boot.initrd.availableKernelModules = [
    "nvme"
    "sdhci_pci"
    "mmc_block"
    "usb_storage"
    "usbhid"
    "xhci_pci"
  ];
  boot.kernelModules = [ "kvm-intel" ];

  boot.initrd.luks.devices.cryptroot.device =
    "/dev/disk/by-partlabel/einstar-luks";
  # systemd's initrd can use the LUKS2 TPM enrollment while retaining the
  # existing passphrase as a fallback if the TPM cannot unseal the key.
  boot.initrd.systemd.enable = true;
  boot.initrd.luks.devices.cryptroot.crypttabExtraOpts = [ "tpm2-device=auto" ];

  fileSystems."/" = {
    device = "/dev/disk/by-label/einstar-root";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/einstar-efi";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  swapDevices = [
    {
      device = "/dev/disk/by-label/einstar-swap";
      priority = 10;
    }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode =
    lib.mkDefault config.hardware.enableRedistributableFirmware;
}
