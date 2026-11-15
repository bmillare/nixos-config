# Installing einstar (Surface Go 3, 128 GB SSD)

The `einstar-installer` ISO boots the patched Surface kernel and contains this
repository plus the complete prebuilt einstar system. Build a fresh image: the
older dykestraw USB image does not contain the new host configuration.

## Build and write the USB image on crayfish

```console
nix build .#einstar-installer --out-link result-einstar-installer
ls -lh result-einstar-installer/iso/
```

Identify the USB stick with `lsblk -o NAME,PATH,SIZE,MODEL,TRAN,TYPE,MOUNTPOINTS`,
then write the ISO to the whole USB block device. This erases the stick:

```console
sudo dd if=result-einstar-installer/iso/*.iso of=/dev/sdX bs=4M status=progress conv=fsync
sync
```

Replace `/dev/sdX` with the device you just identified. Do not use a partition
such as `/dev/sdX1`, and do not assume the stick keeps the same device name.

## Boot and inspect

Boot the Go 3 from USB with Secure Boot disabled. A Surface can boot from USB by
holding Volume Down while pressing Power. At the live prompt:

```console
sudo -i
lsblk -o NAME,PATH,SIZE,MODEL,TRAN,TYPE,FSTYPE,MOUNTPOINTS
```

The 128 GB model is expected to have an NVMe SSD, but identify the internal
disk from this output before proceeding. The following example uses
`/dev/nvme0n1`. **All partitions and data on the selected disk will be erased.**
Back up anything needed first. The next commands must run in the same root
shell so `DISK` and `PART` remain set.

## Partition, encrypt, and format

```console
DISK=/dev/nvme0n1
test -b "$DISK" && test "$(lsblk -dn -o TYPE "$DISK")" = disk
case "$DISK" in /dev/nvme*|/dev/mmcblk*) PART=p ;; *) PART= ;; esac
lsblk -o NAME,PATH,SIZE,MODEL,TRAN,TYPE,FSTYPE,MOUNTPOINTS "$DISK"

sgdisk --zap-all "$DISK"
sgdisk --new=1:1MiB:+1GiB --typecode=1:ef00 --change-name=1:einstar-efi "$DISK"
sgdisk --new=2:0:0 --typecode=2:8309 --change-name=2:einstar-luks "$DISK"
partprobe "$DISK"
udevadm settle

mkfs.fat -F 32 -n einstar-efi "${DISK}${PART}1"
cryptsetup luksFormat "${DISK}${PART}2"
cryptsetup open "${DISK}${PART}2" cryptroot

pvcreate /dev/mapper/cryptroot
vgcreate einstar /dev/mapper/cryptroot
lvcreate --size 16GiB --name swap einstar
lvcreate --extents 100%FREE --name root einstar
mkswap --label einstar-swap /dev/einstar/swap
mkfs.ext4 -L einstar-root /dev/einstar/root
```

If the internal disk is different, set `DISK` to its actual path before running
the destructive commands. The `PART` suffix handles both NVMe and eMMC names.

## Install

```console
mount /dev/disk/by-label/einstar-root /mnt
mkdir -p /mnt/boot
mount /dev/disk/by-label/einstar-efi /mnt/boot
swapon /dev/disk/by-label/einstar-swap

# If Wi-Fi was configured through nmtui, preserve that connection.
mkdir -p /mnt/etc/NetworkManager/system-connections
cp -a /etc/NetworkManager/system-connections/. \
  /mnt/etc/NetworkManager/system-connections/
chmod 600 /mnt/etc/NetworkManager/system-connections/*

nixos-install --flake /etc/nixos-config#einstar --no-root-password
nixos-enter --root /mnt -c 'passwd bmillare'
poweroff
```

After poweroff, remove the USB stick and power the Surface on. First boot asks
for the LUKS passphrase. A physical Type Cover or USB keyboard is needed for
the boot prompt and console login; the
on-screen keyboard starts inside the graphical session.

## After first boot

Check touch, Type Cover, Wi-Fi, audio, suspend/resume, and screen brightness.
From crayfish, connect with `ssh bmillare@einstar.local` (or use the IP shown by
`ip address` if local discovery is unavailable). Set up Tailscale separately
with `sudo tailscale up` if desired.
The `markov` Wi-Fi connection was created through NetworkManager on einstar;
its key stays in the machine's local connection profile rather than this repo.
It autoconnects without the Ethernet hub.

For later deployments from crayfish:

```console
nixos-rebuild switch --flake .#einstar \
  --target-host bmillare@einstar.local \
  --sudo --ask-sudo-password
```

Syncthing is enabled. Einstar's current device ID is declared in
`modules/home/personal-project-sync.nix` with the Mac and dykestraw peers.
If reinstalling without preserving Syncthing's local keys, the new installation
will generate a different ID; update the shared module and rebuild the peers.
The rest of the dykestraw home setup, including Niri, Waybar, and the manual
on-screen keyboard, is shared. The display uses its preferred mode at 1.5x
scale instead of dykestraw's fixed Surface Pro resolution and 2x scale.
