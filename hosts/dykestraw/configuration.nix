{ ... }:

{
  imports = [
    ./common.nix
    ./hardware-configuration.nix
  ];

  system.stateVersion = "26.05";
  networking.hostName = "dykestraw";
  users.users.bmillare.extraGroups = [ "surface-control" ];
}
