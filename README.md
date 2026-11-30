# Nordix installer

The Nordix installer is written in pure Bash with dialog tui, follows a modular structure to make it easier to debug and replace features.
Nordix greatly respects the old message we inherited from the Unix beginnings "Do one thing and do it well".

This will function on both server/headless install and regular desktop install, grafichal installer will not be in the first Nordix version
- later on i think i write a installer i RUST and egui

---

## Some info

---

**The installer supports:**
 - Single drive
 - Stripe (Raid0)
 - Mirror (2 Drives)
 - Stripe + Mirror (2 x 2) 
 - RAIDZ (RAID5)
 - RAIDZ2
 - RAIDZ2
 - RAIDZ3

**Performance vdevs**
 - L2ARC
 - Special
 - Slog

---

**ZFSBootMenu**
- Nordix comes with auto snapshots
- ZFSBootMenu is ready to rollback, out of the box

---

## The structure for now (I will update it with order and functionality soon)
**(The list isn't complete yet) the old scripts with gum shell scripts is for now still in the installer**

```bash
tree nordix-installer

├── LICENSE
├── README.md
├── choose-scripts
│   ├── select-boot-drive-dialog.sh
│   ├── select-extra-vdev-dialog.sh
│   ├── select-gpu-dialog.sh
│   ├── select-hostname-dialog.sh
│   ├── select-l2arc-dialog.sh
│   ├── select-locale-dialog.sh
│   ├── select-ram-size-dialog.sh
│   ├── select-slog-dialog.sh
│   ├── select-special-dialog.sh
│   ├── select-timezone-dialog.sh
│   ├── select-user.dialog.sh
│   └── select-zpool-type-dialog.sh
├── config
│   ├── additional_drives_special.conf
│   ├── device-list-vdev.conf
│   ├── device_list_l2arc.conf
│   ├── device_list_special.conf
│   ├── device_list_tank.conf
│   ├── drives.conf
│   ├── extra-pkg-creative.conf
│   ├── extra-pkg-dev.conf
│   ├── extra-pkg-gaming.conf
│   ├── extra-pkg-homelab.conf
│   ├── gpu.conf
│   ├── l2arc-layout.conf
│   ├── locale.conf
│   ├── ram-size.conf
│   ├── selected-l2arc-drives.conf
│   ├── selected-special-drives.conf
│   ├── selected-zpool-layout.conf
│   ├── selected_boot_drive.conf
│   ├── selected_drives.conf
│   ├── special-layout.conf
│   ├── timezone.conf
│   └── user.conf
├── extra-pkg
│   ├── old-gum-scripts
│   │   ├── select-extra-pkg-creative.sh
│   │   ├── select-extra-pkg-dev.sh
│   │   ├── select-extra-pkg-gaming.sh
│   │   ├── select-extra-pkg-homelab.sh
│   │   └── select-extra-pkg-office-utils.sh
│   ├── select-extra-pkg-creative-dialog.sh
│   ├── select-extra-pkg-dev-dialog.sh
│   ├── select-extra-pkg-gaming-dialog.sh
│   ├── select-extra-pkg-homelab-dialog.sh
│   └── select-extra-pkg-office-utils-dialog.sh
├── info
│   ├── nordix-packages-help
│   ├── nordix-welcome
│   ├── user-confirm-zfs.sh
│   ├── zfs-info-advanced
│   └── zfs-info-vdev
├── install-scripts
│   ├── chrootyou.sh
│   ├── greeter-setup.sh
│   └── install-user.sh
├── lib
│   ├── locale.conf
│   ├── package-list.conf
│   └── timezone.conf
├── nordix.sh
├── preemade-configs
│   ├── amd
│   │   ├── environment
│   │   ├── mkinitcpio.conf
│   │   ├── modprobe.d
│   │   │   ├── amdgpu.conf
│   │   │   └── zfs.conf
│   │   ├── pam.d
│   │   │   ├── greetd
│   │   │   └── login
│   │   ├── profile.d
│   │   │   ├── nordix-game-amd.sh
│   │   │   └── nordix-game.sh
│   │   └── vconsole.conf
│   ├── dxvk.conf
│   ├── intel
│   │   ├── environment
│   │   ├── mkinitcpio.conf
│   │   ├── modprobe.d
│   │   │   ├── i915.conf
│   │   │   └── zfs.conf
│   │   ├── pam.d
│   │   │   ├── greetd
│   │   │   └── login
│   │   ├── profile.d
│   │   │   ├── nordix-game-intel.sh
│   │   │   └── nordix-game.sh
│   │   └── vconsole.conf
│   ├── nvidia
│   │   ├── environment
│   │   ├── mkinitcpio.conf
│   │   ├── modprobe.d
│   │   │   ├── nvidia.conf
│   │   │   └── zfs.conf
│   │   ├── pam.d
│   │   │   ├── greetd
│   │   │   └── login
│   │   ├── profile.d
│   │   │   ├── nordix-game-nvidia.sh
│   │   │   └── nordix-game.sh
│   │   └── vconsole.conf
│   └── umbriel
│       ├── animation.toml
│       ├── appearnce.toml
│       ├── config.old
│       ├── config.toml
│       ├── effects.toml
│       ├── environment.toml
│       ├── input.toml
│       ├── keybind.toml
│       ├── layerrules.toml
│       ├── layout.toml
│       ├── monitor.toml
│       ├── noctalia.toml
│       ├── overview.toml
│       └── windowrule.toml
└── scripts
    ├── create-dataset.sh
    ├── erase-drive.sh
    ├── formatting.sh
    ├── import-devices.sh
    ├── import-zfs-module.sh
    ├── special-vdev.sh
    └── zpool.sh.
```

## Nordix ZFS zpool/dataset setup

```bash 
ZPOOL_OPTIONS="\
-o feature@large_dnode=enabled \
-o feature@large_blocks=enabled \
-o feature@extensible_dataset=enabled \
-o feature@large_microzap=enabled \
-o feature@spacemap_v2=enabled \
-o feature@device_removal=enabled \
-o feature@obsolete_counts=enabled \
-o feature@physical_rewrite=enabled \
-o feature@raidz_expansion=enabled \
-o feature@spacemap_histogram=enabled \
-o feature@log_spacemap=enabled \
-o feature@zilsaxattr=enabled \
-o feature@zpool_checkpoint=enabled \
-o feature@zstd_compress=enabled \
-o feature@livelist=enabled \
-o feature@empty_bpobj=enabled \
-o feature@embedded_data=enabled \
-o feature@dynamic_gang_header=enabled \
-o feature@bookmarks=enabled \
-o feature@bookmark_v2=enabled \
-o feature@bookmark_written=enabled \
-o feature@block_cloning=enabled \
-o feature@block_cloning_endian=enabled \
-o feature@async_destroy=enabled \
\
-o ashift=12 \
-o autotrim=on \
-O redundant_metadata=most \
-O dnodesize=auto \
-O mountpoint=none \
-O compression=lz4 \
-O atime=off \
-O xattr=sa \
-O sync=standard \
-O checksum=fletcher4 \
-O acltype=off \
-O logbias=latency \
-O primarycache=all \
-O secondarycache=none \
-o autoexpand=on \
-O canmount=off"
```
---

## Nordix ZFS Dataset setup:

```bash

# Create the parent ROOT dataset
zfs create -o mountpoint=none \
-o canmount=off \
nordix/ROOT

# Create system root dataset
zfs create -o mountpoint=/ \
-o canmount=noauto \
-o recordsize=64k \
-o copies=2 \
nordix/ROOT/default

# Create parent dataset "var"
zfs create -o mountpoint=none \
-o canmount=off \
nordix/var

# Create varcache dataset
zfs create -o mountpoint=/var/cache \
-o canmount=on \
-o recordsize=32k \
-o primarycache=metadata \
-o compression=zstd-3 \
-o exec=off \
-o setuid=off \
-o devices=off \
nordix/var/cache

# Create varlog dataset
zfs create -o mountpoint=/var/log \
-o canmount=on \
-o compression=zstd-4 \
-o recordsize=16k \
-o primarycache=metadata \
-o exec=off \
-o setuid=off \
-o devices=off \
nordix/var/log

# Create var/tmp dataset
zfs create -o mountpoint=/var/tmp \
-o canmount=on \
-o recordsize=64k \
-o xattr=sa \
-o setuid=off \
-o devices=off \
nordix/var/tmp

# Create opt dataset
zfs create -o mountpoint=/opt \
-o canmount=noauto \
-o compression=zstd-3 \
-o recordsize=128K \
-o primarycache=all \
-o devices=off \
-o setuid=off \
nordix/opt

# Create Home dataset
zfs create -o mountpoint=/home \
-o canmount=on \
-o logbias=throughput \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o acltype=posixacl \
nordix/home

# Create Home cache dataset
zfs create -o mountpoint=$_USR/.cache \
-o canmount=on \
-o compression=zstd-4 \
-o recordsize=16k \
-o logbias=latency \
-o primarycache=all \
-o setuid=off \
-o devices=off \
nordix/home/cache

# Create Games dataset
zfs create -o mountpoint=$_USR/Games \
-o canmount=on \
-o recordsize=1M \
-o logbias=throughput \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/games

# Create Wine-prefix dataset
zfs create -o mountpoint=$_USR/Wine-prefix \
-o canmount=on \
-o compression=zstd-3 \
-o recordsize=32K \
-o logbias=latency \
-o primarycache=all \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/wine-prefix

# Create Documents dataset
zfs create -o mountpoint=$_USR/Documents \
-o canmount=on \
-o compression=zstd-4 \
-o recordsize=16K \
-o logbias=latency \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/documents

# Create Config dataset
zfs create -o mountpoint=$_USR/.config \
-o canmount=on \
-o compression=zstd-4 \
-o recordsize=16K \
-o copies=2 \
-o primarycache=metadata \
-o setuid=off \
-o exec=off \
-o devices=off \
nordix/home/config

# Create Documents dataset
zfs create -o mountpoint=$_USR/Pictures \
-o canmount=on \
-o recordsize=1M \
-o logbias=throughput \
-o primarycache=metadata \
-o exec=off \
-o setuid=off \
-o devices=off \
nordix/home/pictures

# Create Config Videos
zfs create -o mountpoint=$_USR/Videos \
-o canmount=on \
-o recordsize=4M \
-o logbias=throughput \
-o primarycache=metadata \
-o exec=off \
-o setuid=off \
-o devices=off \
nordix/home/videos

# Create Music dataset
zfs create -o mountpoint=$_USR/Music \
-o canmount=on \
-o recordsize=2M \
-o logbias=throughput \
-o primarycache=metadata \
-o exec=off \
-o setuid=off \
-o devices=off \
nordix/home/music

# Create Download dataset
zfs create -o mountpoint=$_USR/Download \
-o canmount=on \
-o recordsize=128k \
-o logbias=throughput \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
nordix/home/downloads

# Create Projects dataset
zfs create -o mountpoint=/home/$_USER_NAME/Projects \
-o canmount=on \
-o recordsize=64k \
-o logbias=throughput \
-o primarycache=all \
-o setuid=off \
-o devices=off \
nordix/home/projects

# Create local dataset
zfs create -o mountpoint=$_USR/.local \
-o canmount=on \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
nordix/home/local

# Create Lutris dataset
zfs create -o mountpoint=$_USR/.local/share/lutris \
-o canmount=on \
-o recordsize=32k \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/local/lutris

# Create Steam dataset
zfs create -o mountpoint=$_USR/.local/share/Steam \
-o canmount=on \
-o compression=zstd-3 \
-o recordsize=1M \
-o logbias=throughput \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/local/steam

# Create Steam game dataset
zfs create -o mountpoint=$_USR/.local/share/Steam/steamapps/common \
-o canmount=on \
-o recordsize=1M \
-o logbias=throughput \
-o primarycache=metadata \
-o setuid=off \
-o devices=off \
-o casesensitivity=insensitive \
nordix/home/local/steam/games

# Create Steam compatibilitytools dataset
zfs create -o mountpoint=$_USR/.local/share/Steam/compatibilitytools.d \
-o canmount=on \
-o compression=zstd-3 \
-o recordsize=32K \
-o logbias=latency \
-o primarycache=all \
-o setuid=off \
-o devices=off \
nordix/home/local/steam/proton

# Create Steam shadercache dataset
zfs create -o mountpoint=$_USR/.local/share/Steam/steamapps/shadercache \
-o canmount=on \
-o compression=lz4 \
-o recordsize=16K \
-o logbias=throughput \
-o primarycache=all \
-o setuid=off \
-o devices=off \
nordix/home/local/steam/shadercache
```
