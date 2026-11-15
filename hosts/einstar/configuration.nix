{ ... }:

{
  imports = [
    ../dykestraw/common.nix
    ./hardware-configuration.nix
  ];

  system.stateVersion = "26.05";
  networking.hostName = "einstar";
  services.fstrim.enable = true;

}
