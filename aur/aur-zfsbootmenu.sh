#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#--------------------------------#
# Chech if our builder is allive
ret=""
id builder
ret="$?"

if [[ "$?" -ne 0  ]]; then
# Create the build user
useradd builder

# Make builder unstoppable
echo "builder ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers
fi
#--------------------------------#

# give zfsbootmenu dir to builder
chown builder:builder -R "${SCRIPT_DIR}/zfsbootmenu"

# cd into the already prepared build dir for zfsbootmenu and jsut in case it wont work, download the zfsbootmenu PKGBUILD
cd "$SCRIPT_DIR/zfsbootmenu" || mkdir -p "${SCRIPT_DIR}/builds"; chown builder:builder -R "${SCRIPT_DIR}/builds" cd "${SCRIPT_DIR}/builds"; git clone https://aur.archlinux.org/zfsbootmenu.git; chown builder:builder -R "${SCRIPT_DIR}/zfsbootmenu"; cd zfsbootmenu/ 

# Build the package as builder (builder is the best builder)
su builder -c "makepkg -s --noconfirm"

# Install the package
pacstrap -U /mnt *.zst