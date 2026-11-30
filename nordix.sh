#!/bin/env bash
# Orcestrator for Nordix Installer
# this is why i have started to study RUST, bash is hard on this type of projects!!!

########################## Souces #########################################
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WELCOME="${SCRIPT_DIR}/info/nordix-welcome"
CONFIRM_ZFS="${SCRIPT_DIR}/info/user-confirm-zfs.sh"
IMPORT_ZFS_MODULE="${SCRIPT_DIR}/import-zfs-module.sh"

# Get the zfs kernel module
source "${SCRIPT_DIR}/install/zfs-module"

# Import the systems devices and respective /dev/disk/by-id for each device
IMPORT_DEVICES="${SCRIPT_DIR}/scripts/import-devices.sh"
# Hnadling device formatting
ERASE_DEVICES="${SCRIPT_DIR}/scripts/erase-drive.sh"
FORMATTING="${SCRIPT_DIR}/scripts/formatting.sh"
# Handling zpool createtion
CREATE_ZPOOL="${SCRIPT_DIR}/scripts/zpool.sh"
ADD_PERFORMANCE_VDEVS="${SCRIPT_DIR}scripts/special-vdev.sh"
###########################################################################

########################## ZFS-Setup Sources ##############################
# ZFS setup - in correct order
BOOT_DEVICE="${SCRIPT_DIR}/choose-scripts/select-boot-drive-dialog.sh"
ZPOOL_LAYOUT="${SCRIPT_DIR}/choose-scripts/select-zpool-type-dialog.sh"
source "${SCRIPT_DIR}/choose-scripts/select-extra-vdev-dialog.sh"
SPECIAL_VDEV="${SCRIPT_DIR}/choose-scripts/select-special-dialog.sh"
L2ARC_VDEV="${SCRIPT_DIR}/choose-scripts/select-l2arc-dialog.sh"
SLOG_VDEV="${SCRIPT_DIR}/choose-scripts/select-slog-dialog.sh"

# the order listen in the files is:
# select-boot-drive-dialog.sh
# select-zpool-type-dialog.sh
# select-special-dialog.sh
# select-l2arc-dialog.sh
# select-slog-dialog.sh
#
# The select-extra-vdev-dialog.s is not listed in the file order
# just becus it doesent handle any devices
# The order is just for passing the device list correctly
# It would praoblably be easier to configure a json setup för devices, but for now
# a list file is created for each step and there for the order is needed
#
###########################################################################

############################# Varibles ####################################
# Set backtitel for the isntller
BACKTITLE="Nordix Installer"

############## Preparations before the installer starts ###################
# True Solaris fonts
# fix for making it more readable
#
setfont -d --font-height=18 sun12x22

clear
handle_interrupt() {
dialog --clear \
--colors --color-mode 2 \
    --backtitle "$BACKTITLE" \
    --title "Cannot Exit" \
    --msgbox "You cant exit here" 5 25
    exec "${BASH_SOURCE[0]}" "$@"
}

trap handle_interrupt INT TERM QUIT HUP
###########################################################################

##======================================================##
#-----------------------------#
#      ZFS Introduction       #
#-----------------------------#
# Show intro and give the user the choice of
# installing ZFS or not
# source info/nordix-welcome
while true; do

    "${WELCOME}"
    "${CONFIRM_ZFS}"

#________________________________________________________#
#-----------------------------#
#     Install ZFS modules     #
#-----------------------------#
# Install ZFS modules
#
"${IMPORT_ZFS_MODULE}"

done
##======================================================##

######################################
# Here starts the isntaller program #
######################################

######################- PART1 -###########################
# Zpool creation loop

#________________________________________________________#
#----------------------------#
#      Import Devices        #
#----------------------------#
# Import devices, get humanreadable and /dev/disk/by-id
# source scripts/import-devices.sh
while true; do


"${IMPORT_DEVICES}"
#________________________________________________________#

#________________________________________________________#
#----------------------------#
#     Select Boot Drive      #
#----------------------------#
# Select the boot drive
# source scripts/select-boot-drive.sh

"${BOOT_DEVICE}"

#________________________________________________________#
#----------------------------#
#         ZPOOL setup        #
#----------------------------#

# Info to the HDD users
# for inform the user of the unique HHD propertys ZFS comes with

diagonal --clear \
--colors --color-mode 2 \
--backtitle "$BACKTITLE" \
--title "ZFS Unique Propertys" \
--msgbox "Nordix have the ZFS option copies=2 on root
- Almost dubble the read performance on HDD's
- Boost read performance on NVMe/SSD to - But not that much
- High protection against data corruption" 8 70

#________________________________________________________#
#----------------------------------#
# Select zpool layout and devices  #
#----------------------------------#
# source scripts/select-zpool-layout.sh

"${ZPOOL_LAYOUT}"
done
##======================================================##

##======================================================##
#----------------------------#
#  Advanced vdev selection   #
#----------------------------#
# Ask the user if they want to select extra vdevs
# for Slog, Special, L2ARC
# source choose-scripts/select-extra-vdev.sh
# source choose-scripts/select-slog.sh
# source choose-scripts/select-special.sh
# source choose-scripts/select-l2arc.sh
clear


# ask the user if they want to use Slog, Special, L2ARC
extra_vdevs

if [[ "${EXTRA_VDEVS}" == "yes" ]]; then
    while true; do
        # source scripts/special-vdev.sh
        "${SPECIAL_VDEV}"
        # source scripts/l2arc-vdev.sh
        "${L2ARC_VDEV}"
        # source scripts/slog-vdev.sh
        "${SLOG_VDEV}"
        if dialog --clear \
            --backtitle "$BACKTITLE" \
            --colors --color mode2
            --title "Confirm Drives" \
            --yesno "Do you want to run the extra vdev selection again?" 5 55; then
            break
        fi
    done
fi
##======================================================##

##======================================================##
#---------------------------------#
# Erase format and Zpool creation #
#---------------------------------#

#_______________________________________________________#
#----------------#
# Final warning! #
#----------------#

dialog --clear \
    --backtitle "$BACKTITLE" \
    --title "\Z1\ZbCreate Zpool Yes/no" \
    --colors --color-mode 2 \
    --no-label "Reboot" \
    --yes-label "Z-Formatting" \
    --yesno "Do you want to creatte the Zpool?
    All data on the selected devices will be erased" 6 55 2>&1 >/dev/tty

# Reboot if the user dont want formatting
  if [[ $? == 1 ]]; then
     reboot
  fi
#______________________________________________________#
#------------------------------------------------------#
# Erase and formatting devices #
#------------------------------#
# Handling zpool createtion

{
    # Erase disks, foramtting and zpool creation
    # Send som hints to the user that the process
    # is well enginered, to give a more premium feeling
      echo "Preparing storage devices..."
      sleep 1
      echo "Purging legacy ZFS labels..."
      sleep 2
      echo "Removing filesystem signatures..."
      sleep 2
      echo "Sanitizing disk headers..."
      # Erasing devices...
      # Source "${SCRIPT_DIR}/scripts/erase-drive.sh"
      "${ERASE_DEVICES}"
      echo "Storage sanitized successfully."
      echo "---"
      sleep 1
      echo "Initializing new filesystem..."
      # Formatting devices
      # Source "${SCRIPT_DIR}/scripts/formatting.sh"

      "${FORMATTING}"
      sleep 1
      echo "Creating ZFS pool..."
      # create zpool
      # Source "${SCRIPT_DIR}/scripts/zpool.sh"
      "${CREATE_ZPOOL}"
      sleep 1
      echo "---"
      echo "Checking for extra performance vdevs..."
      sleep 2
      if [[ "$EXTRA_VDEV" == "yes" ]]; then
          echo "Configuring SLOG, L2ARC, and Special VDEVs..."
          echo "---"
     # Run the extra vdev script
     # Source "${SCRIPT_DIR}scripts/special-vdev.sh"
     "${ADD_PERFORMANCE_VDEVS}"
          sleep 2
     echo "Performance vdevs initialized successfully!"
      else
          echo "Skipping extra performance vdevs."
          echo "---"
          sleep 1
      fi
      echo "ZFS pool initialized successfully!"
      sleep 2
    } | dialog --clear --colors --color-mode 2\
    --progressbox --backtitle "Nordix Deep-Clean Formatting" \
    "\Zb\Z44Nordix Deep-Clean Formatting" 19 70
#______________________________________________________#

# break the loop
   break
fi
##======================================================##
#----------------------#
# Check Zpool creation #
#----------------------#

# -- Check if the zpool have been created
    if zpool  list -H -o name | grep nordix; then
        continue
        else
        # Export and inport zpool nordix
        zpool export nordix
        sleep 1
        zpool import -f nordix
        sleep 1
    fi

# -- Controll check 2
    if zpool  list -H -o name | grep nordix; then
       continue
    else
        dialog --clear \
               --colors --color-mode 2 \
               --backtitle "ERROR" \
               --title "\ZB\Z1ZPOOL ERROR" \
               --msgbox "Cant find any Zpool, trying to import the zpool again..." 5 45
        # Export and inport zpool nordix
        zpool export nordix
        sleep 4   # --- give it some time
        zpool import -f nordix
        sleep 4   # --- give it some time

# -- Controll check 3
    if zpool  list -H -o name | grep nordix; then
            continue
        else
            # tell the user the sad news that we have faild to create the zpool
            dialog --clear \
                   --colors --color-mode 2 \
                   --backtitle "${BACKTITLE}" \
                   --title "\Zb\Z5Phew close call!" \
                   --msgbox "Something went wrong with the zpool creation
                   Please try to diagnose your drives and report the issue to Nordix" 6 45


            if dialog --clear \
                --backtitle "$BACKTITLE" \
                --title "\Z1\ZbCreate Zpool Yes/no" \
                --colors --color-mode 2 \
                --yes-label "Reboot" \
                --no-label "Poweroff" \
                --yesno "Do you want to reboot and try again? if not, the PC will power off" 5 55 2>&1 >/dev/tty ; then
                reboot
            else
                poweroff
            fi
        f
}

##======================================================##
#                       Done!                            #
##======================================================##

######################- PART2 -###########################
# GPU - RAM - SIZE - DESKTOP INFO #

##======================================================##
#-----------------#
# Select RAM size #
#-----------------#
    
    f# source the ram script
    SELECT_RAM_SIZE="${SCRIPT_DIR}/choose-scripts/select-ram-size.sh"
    # Slecet RAM size for correct ZFS config
    "${SELECT_RAM_SIZE}"
    # Source the selected RAM varible 
    source "${SCRIPT_DIR}/config/ram-size.conf"

##======================================================##
#------------#
# Select GPU #
#------------#

    # Source the gpu script
    SELECT_GPU="${SCRIPT_DIR}/choose-scripts/select-gpu.sh"
    # Run the script
    "${SELECT_GPU}"
    # Source the GPU varible
   source "${SCRIPT_DIR}/config/gpu.conf"

##======================================================##
#---------------------#
# Desktop environment #
#---------------------#

            dialog --clear \
                    --colors --color-mode 2 \
                    --backtitle "${BACKTITLE}" \
                    --title "\ZbDestop Environment" \
                    --msgbox "
\Zb\Z4Nordix desktop environments
\Zb\Z4Umbreil with Noctalia shell
 " 10 38

            # short info on umbriel
            dialog --clear \
                    --colors --color-mode 2 \
                    --backtitle "${BACKTITLE}" \
                    --title "\ZbDestop Environment" \
                    --msgbox "
\Zb\Z4Umbreil:
\Zb\Z3Gives you a smooth, modern, solid tiling window manager experience
\Zb\Z3With beautifully blurr, animations, themes and more.

\Zb\Z4Layouts:
\Zb\Z3- Scrolling
\Zb\Z3- Master
\Zb\Z3- Dwindle

\Zb\Z3For those who like a more original desktop environment
\Zb\Z3with traditional floating windows (Stacking windows).
\Zb\Z3Nordix has developed a small script tied to a keybind
\Zb\Z3to seamlessly switch to a floating window environment.
" 19 70

             # short info about noctalia shell
            dialog --clear \
                    --colors --color-mode 2 \
                    --backtitle "${BACKTITLE}" \
                    --title "\ZbDestop Environment" \
                    --msgbox "
\Zb\Z4Noctalia shell:
\Zb\Z3Gives you a modern desktop experience
\Zb\Z3- Cover all your daily needs
\Zb\Z3- Set dynamtic themes on your desktop
\Zb\Z3- Built in plugginsystem with more than 300 pluggins
\Zb\Z3- Gives you a modern look and fell
\Zb\Z3- High premium feeling " 15 65



            dialog --clear \
                    --colors --color-mode 2 \
                    --backtitle "${BACKTITLE}" \
                    --title "\ZbDestop Environment" \
                    --msgbox "\Zb\Z1 Preconfigured by Nordix" 5 35

##======================================================##
#                       Done!                            #
##======================================================##

######################- PART4 -###########################
#
#
# Locale - timezone


##======================================================##
#--------#
# locale #
#--------#

# Source the locale script
SET_LOCALE="${SCRIPT_DIR}/choose-scripts/select-locale.sh"

# Give the user the option to select a locale
"${SET_LOCALE}"

##======================================================##
#----------#
# timezone #
#----------#

# Source the timezone script
SET_TIMEZONE="${SCRIPT_DIR}/choose-scripts/select-timezone.sh"
# Give the user the option to select a timezone
    "${SET_TIMEZONE}"

 ##======================================================##
 #                       Done!                            #
 ##======================================================##

##########################################################
######################- PART5 -###########################
#
#
# Set Hostname - Create username - Create password

SET_HOSTNAME="${SCRIPT_DIR}/choose-scripts/select-hostname.sh"
SET_USERNAME="${SCRIPT_DIR}/choose-scripts/select-user.sh"

# set hostname
"${SET_HOSTNAME}"
# set username
"${SET_USERNAME}"

# Source the user config
source "${SCRIPT_DIR}/config/user.conf"
##======================================================##
# Done!
##======================================================##

######################- PART6 -###########################
#
#
clear
gum_box "INSTALLATION PART1"

gum_box_timer "Prepare ZFS dataset"
gum_box_timer "
Your home will have English named directories
To change this you need to change mountpoint on the home dataset
"

## This isnt in the create-datset.sh file becuse we prepare the zpool without mount able dataset
## So when we temporary mount the nordix/ROOT/default on /mnt, it is in order to just create the rest of the datset
## we want this just becuse so we dont mount any other dataset before these ones

source "${SCRIPT_DIR}/scripts/create-dataset.sh"
# Prepare the zpool before the main dataset script
# Create the parent ROOT dataset
zfs create -o mountpoint=none \
-o canmount=off \
nordix/ROOT

sleep 5

# Create system root dataset
zfs create -o mountpoint=/ \
-o canmount=noauto \
-o recordsize=64k \
-o copies=2 \
nordix/ROOT/default

sleep 5

# Create parent dataset "var"
zfs create -o mountpoint=none \
-o canmount=off \
nordix/var

sleep 0.5

# Export the zpool and import it into /mnt
zpool export nordix

# mount the zpool on /mnt (-R) with no mount options (-N),
# mount the dataset is something we need to do manually for controll
zpool import -R /mnt -N nordix
sleep 0.5
zfs mount nordix/ROOT/default

# Give it some time! - perhaps not needed but it is better to be safe then sorry here we dont want something be mountet before root
sleep 1

# Check if the root dataset is mounted
if zfs get mounted nordix/ROOT/default | grep yes; then
    continue
else
  # Try to fix the mount issue
    gum_spin_timer "Hmm, some trubble mounting root dataset, trying to fix it..."
    zpool export nordix
    sleep 2
    zpool import -R /mnt -N -f nordix
    sleep 2
    zfs mount nordix/ROOT/default
   sleep 4

    if zfs get mounted nordix/ROOT/default; then
        gum_box "Phew close call, root is mounted!"
        continue
    else
        clear
        gum_box "Failed to mount root dataset..."
        gum_box "Please contact Nordix and report the issue"

        if gum_confirm "Do you want to reboot and try again? if not, the PC will power off"; then
            reboot
        else
            poweroff
            exit 1
        fi
    fi
fi


# create zfs dataset
# from $SCRIPT_DIR/scripts/create-dataset.sh
create_dataset

# check if all dataset have successfully been created, rerun create_dataset if not
check_dataset_creation

# Mount the dataset on the temporary mount point /mnt
mount_datasets

clear
gum_box_timer "ZFS is prepared and mounted on /mnt"

######################- PART7 -###########################
#
# Install the base system

# Source the base package list
source "${SCRIPT_DIR}/lib/base-package-list.conf"

clear
gum_box "INSTALLATION PART2"
gum_spin "Installing base system..." pacstrap -K -N /mnt
gum_spin "Installing linux-firmware..." pacstrap /mnt linux-firmware
gum_spin "Installing base-devel..." pacstrap /mnt base-devel
clear
gum_box_sleep "Base system installed, initializing user before continuing..."

######################- PART8 -###########################
#
# creating user and configure the home directory

# Source the user install/setup script
source "${SCRIPT_DIR}/install-scripts/user-config.sh"

clear
gum_box "Configuring user before continuing the installation"

# Run the user install/setup script
install_user

######################- PART9 -###########################
#
# Continue with the installation
