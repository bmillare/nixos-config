{ ... }:

{
  imports = [
    ../dykestraw/common.nix
    ./hardware-configuration.nix
  ];

  system.stateVersion = "26.05";
  networking.hostName = "einstar";
  hardware.bluetooth.enable = true;
  services.fstrim.enable = true;

}
