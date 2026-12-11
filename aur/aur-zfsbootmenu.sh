#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#------------------------------------#
# Check if our builder is allive     #
# If not, create the user builder    #
#                                    #
# Source and create builder          #
source "$SCRIPT_DIR/make-builder.sh"
#------------------------------------#


#==================================================================================#
# For some reason it is not a guarantee that a PKGBUILD installs all dependencies,
# to be robust here we manually check all dependencies
# and install those missing before building zfsbootmenu
# yeah some packages is problaby allready installed,
# like bash and openssl, but that dosent hurt to have them here

# pkg list
zbm_pkg_list=()
zbm_pkg_list=(
 kexec-tools
 fzf
 bash
 mbuffer
 ncurses
 perl-sort-versions
 perl-boolean
 perl-yaml-pp
 openssl
)

# Loop over the packages and check if it is installed, if not install it
for zbm_pkg in "${zbm_pkg_list[@]}"; do
    # Check if the package is installed
    if ! arch-chroot /mnt pacman -Qq | grep -e "^${zbm_pkg}$"; then
        # If the package is missing, install it
        pacstrap /mnt "$zbm_pkg"
    fi
done
#==================================================================================#

#=================================================================#
# The installer comes shipped with the zfsbootmenu PKGBUILD
# This is becuse if the package for some reason disepear from AUR
# We still can use this PKGBUILD

# give zfsbootmenu dir to builder
chown builder:builder -R "${SCRIPT_DIR}/zfsbootmenu"

# cd into the already prepared build dir for zfsbootmenu and just in case it won't work, download the zfsbootmenu PKGBUILD
cd "$SCRIPT_DIR/zfsbootmenu"

# Build the package as builder (builder is the best builder)
su builder -c "makepkg -s --noconfirm"

# Install the package
pacstrap -U /mnt *.zst


