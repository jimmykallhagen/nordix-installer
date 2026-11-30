# Nordix installer


## First impressions
An installer is the first impression you get of a system, but its appearance has nothing to do with whether a system is modern or not, whether a system is technically good or bad, but it is a first impression and using ready made installers like Calamares gives a professional impression.

---

## Why not Calamarer?

Calamares is great for handling standard installations, perfect for giving the user smooth system setup with location, language, keyboard, partitioning, formatting your drive and configure a bootloader.
But when a system like Nordix deviates from this standard with zfs and its various vdev layouts it becomes problematic, not using a traditional bootloader but instead using Zfsbootmenu with EFI stub means that you have to put more work into "hacking" Calameres than it takes to write your own installer.
I have had different ideas for how this setup should look, an installer written with python GUI or similar has been one of my thoughts at first, but then I think that for a first release I should not bother too much with it. A graphical installer can also introduce compatibility issues with diverse hardware, using Bash and Gum ensures it runs on any console without extra drivers.
and running KMS is hardcore mode, even if it a installer, so it fits with "Nordix follow the law of performance".

---

## ZFS datset for /tmp is not included and here is some reasons wy and the teroi and messurement behind why i consider zfs /tmp in the first place

**Messurements and Benchmarks** _Dont take it for grantet it may vary and the number isn't the important part, it is "why" that is the key_
 - I measure and benchmark on a tmpfs then I measure and benchmark "hot" data on zfs dataset the performance of ARC (zfs adaptive replacement cache)
 - The messurement on ARC I can get up to 90-95gb/s wich is around the max a ddr5 6000mhz dual chennel ram can reach, (this is benchamarking, not speed you can suspect reach all the time).
 - The messurement on ARC tendsa to start way lower but varies alot like from bad times as low as 20-25GB/s but most from like 25-35GB/s
 - Messurement on tmpfs shows about 25-35GB/s

**In the beggining my goal was to create the fastest operating system in the world** 
 - I often use compile the Linuxs kernel as test, to max out the load on the CPU
 - Disclaimer: My goal ins't the same with Nordix anymore, highperformance yes but not to make record, the extreme part of that is problably not a selling point.

**Anyway**
 - My work on my ZFS tuning, where I tried to get the default zfs server like behaivor to be more suitable for desktop (Drop cache and caching now)
 - I tune ARC so that it will release cache as fast as possible (Lowest value or near lowest value), like it would in many eyes be broken for server systems.
 - I set a higher ARC min to force ZFS to want caching new data
 - This is because we want to be able to get a flow of new data to the ZFS ARC cache

**I think I have succeeded well with this**
 - it works great on desktop systems and tests with this tuning show that you have a higher default speed almost so that there is no hot and cold data anymore (It is still pree caching data)
 - What I have achieved is that I have got a very high "cold" data speed much higher than the default.
 - But because I also set it to release cache more effectively so we don't have the high speed hot data anymore, like flattening it out
 - So you don't see much difference anymore between repeated messurmeant anymore
 - In this system in general you get about 50-60/gbs the first run and no more gain if you repeat it (this is agian something that varies, some times higher like in /usr)

**The speed of ZFS ARC is higly workload based, dont take this numbers like "it is what you get all the time", it is only for finding the out how to desig the system**
  - There is no way you can get a valid mesuremenat from standard benchmark on ZFS, only real workload based test is valid and then also only local to your maschine
  - Testes like this is only guidelines for your own tuning of your system and not something you should think of performance you have
  - Messure performance on your workload, not on ZFS to get your real perforamce, but it will be good =)

 - In root which is read often and have some faster ZFS options like copies=2 and so on, I still get very high speed
 - This it is not something you should expect in your daily use except the basic system like extract or compress or other heavy write workloads
 
**Bottom line**
 - So what I see that I have done is that I make ARC want to fill up by forcing a higher zfs_arc_min, and at the same time set to release cache quickly.
 
**ARC vs tmpfs**
Here is where I think you find the enthusiast behind zfs if you like performance,
I have many tests to sum this up and my conclusion is that tmpfs is not bad it is predictable and ARC is not

Tmpfs has OS overhead and it has highe file overhead, it must go through the kernel it must go through the system
it is not something that is like native on ram because here we are handling files and the kernel needs to virtualise the "drive" that is on the RAM disk (Tmpfs)
which comes with  overhead it is extremely much more overhead in its nature than ZFS ARC

**What ZFS do different then other filesyste**
 -  ZFS is the king of the virtual world
 -  ZFS virtulize below the kernel, it is the key

 > You can tink of ZFS like a system of it's own, a system that handle files and not a pure filesystem, that is working not in fornt of the kernel but rather parallel with it

So what happens with ZFS ARC cache is that it is ZFS that moves blocks not files the entire nature of zfs is a virtual device
This means that the kernel and everything in the system reads the files exactly as if they were on the disk and nothing extra, no extra processing of tmpfs on a virtual device on RAM.

**The magic lies in the block handling in itself**
 - Instead of working with files, this is extremely much faster

Even if you just have one drive in your zpool it is a virtual device and below anything else, ZFS is on the lowest part you can get in a device.
 - Every zpool is a virtual device presented as a real device for the rest of the system

**ZFS dont get the overhead of a virtual device?**
 - Not in the common sence, ZFS handle it at blcok level
 - The virtal zpool device becomes a "real" device in that perspective how it works

**The mechanism behind ZFS ARC**
 - The entire zpool is a virtual diveice with propertys of both a real device and a virtual device
 - This is so cool - (Only your imagination is the limit to what you can use ZFS for)
 - The zpool is showing up like a real device for the system but is is only like a "placeholder"
 - No read or writes happens on the zpool - it is not like a Virtio device
 - Think of the zpool like a place where the kernel understands it, zfs works on the deivice

```
                                     System RAM
                                         *
                        ========================================
                        | [FREE RAM] | [Page cache] | [kernel] |
                        ========================================
                                                          |
                                 Filesystem               |
                                     *                     \
   ____[Zpool]____         _____[ZFS Dataset]               \
__|_____      ____|_____  /          |                       |
|Block |      | (Vdev)  |/     100102001000 (baz)   -->   -->|
|Device|      | Virtual |        10102010 (foo)     <--   <--|:::Kernel reads and writes
|SSD:1 |      | device  |        0001 010 (bar)     <--   -->|
-------|      |________ |                                    *
|SSD:2 |                                                   (I/O)
|______|
Read/Writes goes to the block device in this case two SSD, "NOT stored on the Vdev (zpool)
``

**What happes when the I/O get bottlenecked?**
 - As you clearly can see below the file Bar is a pain in the butt for the system

```
                                       System RAM
                                           *
                          ========================================
                          |  [Free RAM]  [Page cache] | [kernel] |
                          ========================================
  Bandwith is throttled                                    |
    *                           Filesystem                 |
    *   [Zpool]                      *                      \
  |==❯==❯=BAR=❯==❯=|       ____[ZFS Dataset]                 |
__|_____      _____|____  /          |                       |
|Block |      | (Vdev)  |/    100102001000 (baz) .  .. .     |
|Device|      | Virtual |       10102010 (foo)    . . . .    |:::Kernel reads and writes
|SSD:1 |      | device  |        001 10 (bar)    ❯  ❯  ❯  ❯  |
-------|      |________ |                                    *
|SSD:2 |                                                   (I/O)
|______|

The file bar is heavily used and throttle the system. The bandwith suffer the file bar bottleneck the whole system
Bar is now owning the systems bandwith and the performacne is doomed to be low

``

**NOT WITH ZFS!!!**
```bash
echo -e "ZFS raise a eyebrow and sees the free RAM and then help the system\n Never agian shlould bar bother the system like this"
```


**So whats happens when ZFS use ARC?**
- The kernel reads/writes to the file bar alot
- ZFS will se that the block device(disk device) bar is written to is constantly requested and heavily used
- ZFS See the free space on systems RAM
- ZFS Creates a copy of the block that is on the disk (not the file) and place it on systems RAM
- ZFS remember this and ARC pree caching bar on RAM right after boot up
- For the rest of the system inclusive the kernel there is no changes in system
- A traditional filesystem cant handle or see blocks even less manage them in place of files

```Bash
Workload moved to RAM and Writes back the data to the device smoothly and neatly (Flushes)
           *
           *                 ARC           System RAM
           *                  *                *
           *            ========================================
  .....<...<....<....___(    bar     ) [Page cache] | [kernel] |
  :            _____/   ========================================
  :           /                                           |
  :          /                   Filesystem               |
  :         /                        *                     \
  :____[Zpool]_____        ____[ZFS Dataset]                \
__|_____      ____|_____  /          |                       |
|Block |      | (Vdev)  |/     100102001000 (baz)   -->   -->|
|Device|      | Virtual |        10102010 (foo)     <--   <--|:::Kernel reads and writes
|SSD:1 |      | device  |        0001 010 (bar)     <--   -->|
-------|      |________ |                                    *
|SSD:2 |                                                   (I/O)
|______|

 The workload of bar is happening on RAM now, ARC writes back in small paces, the system is not throttled
 Only ZFS has true acces to the blocks
 The changes is behind the systems reach and no overhead is created, true ram speed is unlocked
```

---
This is so if the files large like on a virtual maschine (the file dont fits in ram)
ZFS still can caching parts of it like it is several files, do to it's block handling futures

This is ZFS super power-block handling, this is not limited to ARC,
the secrect of real snapshoting lies here to, but that is a story for another time
---


The os never see any differnet no extra process to handle the files that is reaidng from ram
-


zfs creates copies of the blocks that are hot not files that are hot, it does not see the files at this stage only blocks, so it copies the files to ram it creates block copies, and since zfs is also a tfilesystem it can be likened to zfs temporarily changing its own metadata just for these blocks, it changes where the file's blocks should be read from, this is what you have to do if you want to be able to maximize your ram bandwidth in file reading, it is so fast that it is incredible, so what happens in my test with linux cofile as the first compile so no cheating loading of warming up zfs arc cache was that I had as a sport to get my distro Nordix to be as fast as possible I used compile to maximize and measure I ran with simple linux default config a config that is not like a normal kernel compile but less, much less, so on tmpf /tmp 47.8sec, then on zfs datset optimized for speed for /tmp = 47.6sec

this is a race so short til means that when the compile starts there is a rush to cache the job, after 47 sec it is done and I don't think I have cached the entire project but my conclusion was that this is what I have strived to achieve zfs arc cache which is waiting to be cached as it has cache to fill. this is not that the entire linux compile is cached but that zfs "he" with soap that it could have time to cache soaped a lot that it matched tmpfs,.

here was my thought then that you should have tmp on zfs dataset you see according to my test that it does not have much difference what is what tmpfs vs arc in speed on tmp for its workload you can think of happening on tmp, however this is on systems with a lot of ram would not work on low ram systems, but my distro project is to build an optimally minimal distro not for weak computers but for high end and mid range consumer gradee pc for enthusiasts who like computers and technology.

my point here is that since some files are written to /tmp without actually being used, zfs is the given choice, since we cache what is in progress if necessary, we save space for the files that should not be cached, but then I matured a lot when I saw a report about adm 0 and windows, I like windows but in any case this was a warning or information pm that amds gpu driver could eat up your lifespan on your nvme by constantly writing data, now it occurred to me why in unix or posix systems you have a tmpfs


## Support all languages?
At first i was thinking of making the istallere to just handle the most common languages (easy for me).

Later i was thinking...

A system that assumes a "standard" and obscures alternatives risks excluding people who are already facing hardship and it is not up to me to decide the language for the users. 

So 327 languages it is:
- Africa: 63
- Asia: 104
- Europe: 104
- North America (incl. Central America and Caribbean): 28
- South America: 14
- Oceania: 11
- Other International: 3

It took some time to make the list of languages and mapp them to correct UTF-8 codes.

I hope it is correct!! 

---

## Nordix installer
The philosophy behind the Nordix installer is that it should be modular and easy to understand so it will be easier to contribute to the Nordix installer if you would like to do so.

---

# Contribute

i gonna expand this area, but evryithing i can get help with is more than welcome

---
## Some info

---
**The installer supports:**
 - Single drive
 - Stripe (Raid0)
 - Mirror (2 Drives)
 - Stripe + Mirror
 - RAIDZ (RAID5)
 - RAIDZ2
 - RAIDZ2
 - RAIDZ3

**Extra vdevs like:**
 - L2ARC
 - Special
 - Slog

---

## The structure for now (I will update it with order and functionality soon)
**(The list isn't complete yet) the old scripts with gum shell scripts is for now still in the installer**

```bash
 tree
.
├── LICENSE
├── README.md
├── choose-scripts
│   ├── old-gum-scripts
│   │   ├── select-boot-drive.sh
│   │   ├── select-extra-vdev.sh
│   │   ├── select-gpu.sh
│   │   ├── select-hostname.sh
│   │   ├── select-l2arc.sh
│   │   ├── select-locale.sh
│   │   ├── select-ram-size.sh
│   │   ├── select-slog.sh
│   │   ├── select-special.sh
│   │   ├── select-timezone.sh
│   │   ├── select-user.sh
│   │   └── select-zpool-type.sh
│   ├── select-boot-drive-dialog.sh
│   ├── select-extra-vdev-dialog.sh
│   ├── select-gpu-dialog.sh
│   ├── select-gpu.dialog.sh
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
│   ├── device_list_special.conf
│   ├── drives.conf
│   ├── selected-special-drives.conf
│   ├── selected-zpool-layout.conf
│   ├── selected_boot_drive.conf
│   ├── selected_drives.conf
│   └── special-layout.conf
├── extra-pkg
│   ├── select-extra-pkg-creative-dialog.sh
│   ├── select-extra-pkg-creative.sh
│   ├── select-extra-pkg-dev-dialog.sh
│   ├── select-extra-pkg-dev.sh
│   ├── select-extra-pkg-gaming-dialog.sh
│   ├── select-extra-pkg-gaming.sh
│   ├── select-extra-pkg-homelab-dialog.sh
│   ├── select-extra-pkg-homelab.sh
│   ├── select-extra-pkg-office-utils-dialog.sh
│   └── select-extra-pkg-office-utils.sh
├── gum-lib
│   └── gum.conf
├── info
│   ├── nordix-welcome
│   ├── zfs
│   ├── zfs-info
│   ├── zfs-info-advanced
│   └── zfs-info-vdev
├── install-scripts
│   ├── chrootyou.sh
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
    ├── special-vdev.sh
    └── zpool.sh

21 directories, 100 files
```
---

# 1.
### ``It starts with select-boot-drive.sh``.
Gum shell scripts will give the options to the user to choose a separate device for boot to be able to give whole disk to zfs for best performance
 1. choose if you want to have boot (zfsbootmenu) on a separate device.
 2. if yes - choose boot drive.

# 2.
### ``select zpool layout and devices for the zpool - help is written so you can get a guidance directly here``
 1. select zpool layout
 2. select devices for the zpool.

# 3.
### ``This part is 3 but they is the same for every extra vdev: One for Special vdev, one for SLOG, one for l2arc``
 1. select singl, stripe or mirror
 2. select devices

choose exit if you dont want additional vdevs.

# 4 
### ``Formatting``
 1.erase the devices
 2. look if seperate boot is selected, if yes - no partition of zpool devices, if no partition will be created on zpool devices
 3. format fat32
 3. create the zpool 

# 5.
### ``Add SLOG, Special, L2ARC``

---
## Nordix ZPOOL setup:

```fish 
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

```fish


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

# Create tmp dataset
zfs create -o mountpoint=/tmp \
-o canmount=on \
-o recordsize=64k \
-o setuid=off \
-o devices=off \
-o logbias=throughput \
-o primarycache=all \
 nordix/tmp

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
-o devices=off \1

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
