{ lib, modulesPath, pkgs, self, ... }:

{
  imports = [ (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix") ];

  networking = {
    hostName = "einstar-installer";
    networkmanager.enable = true;
  };

  users.users.nixos.openssh.authorizedKeys.keyFiles = [
    ../../modules/ssh-keys/personal-authorized-keys
  ];
  services.openssh.enable = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  boot.supportedFilesystems = lib.mkForce [ "ext4" "vfat" ];

  environment.systemPackages = with pkgs; [
    cryptsetup
    git
    gptfdisk
    lvm2
    networkmanager
    ripgrep
    tmux
    vim
  ];

  environment.etc."nixos-config".source = self;
  isoImage.storeContents = [
    self.nixosConfigurations.einstar.config.system.build.toplevel
  ];
}
