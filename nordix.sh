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
BOOT_DEVICE="${SCRIPT_DIR}/tui/select-boot-drive-dialog.sh"
ZPOOL_LAYOUT="${SCRIPT_DIR}/tui/select-zpool-type-dialog.sh"
source "${SCRIPT_DIR}/tui/select-extra-vdev-dialog.sh"
SPECIAL_VDEV="${SCRIPT_DIR}/tui/select-special-dialog.sh"
L2ARC_VDEV="${SCRIPT_DIR}/tui/select-l2arc-dialog.sh"
SLOG_VDEV="${SCRIPT_DIR}/tui/select-slog-dialog.sh"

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
# True Sun/Solaris fonts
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

##########################################################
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
# source tui/select-extra-vdev.sh
# source tui/select-slog.sh
# source tui/select-special.sh
# source tui/select-l2arc.sh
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
    --yes-label "Z-Formatting" \
    --yesno "Do you want to creatte the Zpool?\nAll data on the selected devices will be erased" 6 55 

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
      echo "# Preparing storage devices..."
      sleep 1
      echo "# Purging legacy ZFS labels..."
      sleep 2
      echo "# Removing filesystem signatures..."
      sleep 2
      echo "# Sanitizing disk headers..."
      # Erasing devices...
      # Source "${SCRIPT_DIR}/scripts/erase-drive.sh"
      "${ERASE_DEVICES}"
      echo "# Storage sanitized successfully."
      echo "---"
      sleep 1
      echo "# Initializing new filesystem..."
      # Formatting devices
      # Source "${SCRIPT_DIR}/scripts/formatting.sh"

      "${FORMATTING}"
      sleep 1
      echo "# Creating ZFS pool..."
      # create zpool
      # Source "${SCRIPT_DIR}/scripts/zpool.sh"
      "${CREATE_ZPOOL}"
      sleep 1
      echo "---"
      echo "# Checking for extra performance vdevs..."
      sleep 2
      if [[ "$EXTRA_VDEV" == "yes" ]]; then
          echo "# Configuring SLOG, L2ARC, and Special VDEVs..."
          echo "---"
     # Run the extra vdev script
     # Source "${SCRIPT_DIR}scripts/special-vdev.sh"
     "${ADD_PERFORMANCE_VDEVS}"
          sleep 2
     echo "# Performance vdevs initialized successfully!"
      else
          echo "# Skipping extra performance vdevs."
          echo "---"
          sleep 1
      fi
      echo "# ZFS pool initialized successfully!"
      sleep 2

# Show this in a progressbox
} | dialog --clear --colors --color-mode 2\
   --backtitle "$BACKTITLE" \
   --progressbox "\Zb\Z44Nordix Deep-Clean Formatting" 19 70
#______________________________________________________#

# break the loop
   break
fi

#______________________________________________________#
#----------------------#
# Check Zpool creation #
#----------------------#

# -- Check if the zpool have been created
if zpool  list -H -o name | grep nordix; then
   # Do nothing, just flow through
   :
else
                #-------------------------------------------------------------------------------------#
                # ERROR handling
                # Export and inport zpool nordix
                zpool export nordix
                sleep 1
                zpool import -f nordix
                sleep 1
                fi

                # -- Controll check 2
                if zpool  list -H -o name | grep nordix; then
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
                fi

                # -- Controll check 3
                if zpool  list -H -o name | grep nordix; then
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
                 fi
                #-------------------------------------------------------------------------------------#

}


##########################################################
######################- PART2 -###########################
# Create zfs datset
#
clear

#______________________________________________________#
#---------------#
# prepare zpool #
#---------------#

## This isnt in the create-datset.sh yet, becuse we prepare the zpool without mount-able dataset
## So when we temporary mount the nordix/ROOT/default on /mnt, it is in order to just create the rest of the datset
## we want this just becuse so we dont mount any other dataset before these ones

dialog --clear \
--colors --color-mode 2 \
    --backtitle "$BACKTITLE" \
    --title "Nordix ZFS" \
    --msgbox "Prepare zpool nordix" 5 25

# Some progress info when dataset is created
# Prepare the zpool before the main dataset script
# Create the parent ROOT dataset

{
# Create the ROOT parent dataset
echo "# Create the nordix/ROOT parent dataset"
zfs create -o mountpoint=none \
-o canmount=off \
nordix/ROOT

sleep 1

# Create system root dataset
echo "# Create the nordix/ROOT/default boot environment dataset"
zfs create -o mountpoint=/ \
-o canmount=noauto \
-o recordsize=64k \
-o copies=2 \
nordix/ROOT/default

sleep 1

# Create parent dataset "var"
echo "# Create the nordix/var parent dataset"
zfs create -o mountpoint=none \
-o canmount=off \
nordix/var

sleep 1

# Export the zpool and import it into /mnt
echo "# Export the zpool nordix"
zpool export nordix
sleep 1

echo "Done!"
sleep 2

# Show this in a progressbox
} | dialog --clear --colors --color-mode 2\
    --backtitle "$BACKTITLE" \
    --progressbox "\Zb\Z4Create parent ZFS dataset" 19 70

#______________________________________________________#
#------------------------------#
# mount and create zfs dataset #
#------------------------------#

# mount the zpool on /mnt (-R), 
# perhaps not needed but it is better to be safe then sorry here we dont want something be mountet before root
# mount the dataset is something we need to do manually for controll

{
      # Import zpool with a temporary mount point at /mnt
      echo "# Import zpool with a temporary mount point at /mnt"
      zpool import -R /mnt nordix
      sleep 1
      
      # Mount the root dataset: nordix/ROOT/default
      echo "# Mount the root dataset: nordix/ROOT/default"
      zfs mount nordix/ROOT/default
      sleep 1

      # Check if the root dataset is mounted
      echo "# Check if the root dataset is mounted"
      sleep 1 
      if zfs get mounted nordix/ROOT/default | grep yes; then

          # If nordix/ROOT/default is mounted, continue
          echo "# nordix/ROOT/default is mounted"
      else

               #-------------------------------------------------------------------------------------#
               #  EROOR handling
               # If the dataset nordix/ROOT/default isn't mounted:
               # Try to fix the mount issue
               echo "Error: Some trubble mounting root dataset, trying to fix it..."
               zpool export nordix
               sleep 2
               zpool import -R /mnt -f nordix
               sleep 2
               zfs mount nordix/ROOT/default
               sleep 2
      
               # Check again
               if zfs get mounted nordix/ROOT/default; then
        
               # Tell that whe have fixed it
               echo "# Phew close call, root is mounted!"
               sleep 1
               else
        
               # Tell that we have failed 
               echo "Error: Failed to mount root dataset..."
               sleep 0.5
               echo "Please contact Nordix and report the issue"
               sleep 2
               # Set a varible so we can know if the installer should go on or not
               FAILED_IMPORT="yes"
               fi
               #-------------------------------------------------------------------------------------#
fi

echo "Done!"
sleep 2

# Show this in a progressbox
} | dialog --clear --colors --color-mode 2\
    --backtitle "$BACKTITLE" \
    --progressbox "\Zb\Z4Create and mounting nordix/ROOT/default on /mnt " 19 70

                    #-------------------------------------------------------------------------------------#
                    # ERROR handling
                    # If we failed to mount nordix/ROOT/defalt: reboot or poweroff
                    if [[ "$FAILED_IMPORT" == "yes" ]]; then 
                       if dialog --clear \
                          --backtitle "$BACKTITLE" \
                          --title "\Z1\ZbERROR" \
                          --colors --color-mode 2 \
                          --yes-label "Reboot" \
                          --no-label "Poweroff" \
                          --yesno "Mounting zpool failed.\nDo you want to reboot and try again? if not, the PC will power off" 7 55; then
                          reboot
                    else
                          poweroff
                         fi
                    fi
                    #-------------------------------------------------------------------------------------#

#______________________________________________________#
#------------------------#
# create all zfs dataset #
#------------------------#
# now the root dataset nordix/ROOT/default is temporary mounted on /mnt
# the rest of the dataset will be created now
# the funktions is sourced from "SCRIPT_DIR}/scripts/create-dataset.sh"

# Source to the main creation of the nordix zfs setup
source "${SCRIPT_DIR}/scripts/create-dataset.sh"


{
   # lets show the user all the dataset we are creating
    for dataset in "${DATASET_ARRAY[@]}"; do
        echo "$dataset"
        sleep 1
    done

    # run the create dataset function
    create_dataset
    
    # Validate 
    echo "---"
    echo "# Validate creation of the ZFS dataset"
    validate_zfs_datasets
    sleep 1

        # Check if validate_zfs_datasets succeeded
        if [[ "$DATASET_CREATION_FAILED" != "yes" ]]; then
           echo "# The valuation was successful"
           echo "---"
        else
           # Tell the user that some dataset is missing
           echo "ERROR: validation failed, some dataset is missing"
           echo "---"
        fi

    # mount the dataset
    for mount_dataset in "${DATASET_ARRAY[@]}"; do
        zfs mount "$mount_dataset"
    done


} | dialog --clear --colors --color-mode 2\
    --progressbox --backtitle "$BACKTITLE" \
    "\Zb\Z4PCreating all ZFS dataset..." 20 70

            #-------------------------------------------------------------------------------------#
            # ERROR handling
            # show the ZFS dataset that faild to be created, give the user the options to continue
            # anyway or reboot and try again
            MISSING_DATASETS=()

             # compare the array list of dataset to the created dataset and store the non created
             for dataset in "${DATASET_ARRAY[@]}"; do
                 zfs list -H -o name "$dataset" &>/dev/null || MISSING_DATASETS+=("$dataset")
             done

             # make the list with true new line so that dialog --yesno would be able to read it
             MISSING_LIST=$(printf "%s\n" "${MISSING_DATASETS[@]}")

             # Now tell the user which dataset that are missing and give the options to continue or reboot

             if dialog --clear \
                          --backtitle "$BACKTITLE" \
                          --title "\Z1\ZbERROR" \
                          --colors --color-mode 2 \
                          --yes-label "Continue" \
                          --no-label "Reboot" \
                          --yesno "\ZbThese ZFS datasets are missing, do you want to continue anyway?\n${MISSING_LIST}" 25 60; then
            # Do nothing, just flow through
            :
            else
              reboot
            fi
            #-------------------------------------------------------------------------------------#



#______________________________________________________#
##======================================================##
#                       Done!                            #
##======================================================##

##########################################################
######################- PART3 -###########################
# GPU - RAM - SIZE #

#______________________________________________________#
#-----------------#
# Select RAM size #
#-----------------#
    
    f# source the ram script
    SELECT_RAM_SIZE="${SCRIPT_DIR}/tui/select-ram-size.sh"
    # Slecet RAM size for correct ZFS config
    "${SELECT_RAM_SIZE}"
    # Source the selected RAM varible 
    source "${SCRIPT_DIR}/config/ram-size.conf"

#______________________________________________________#
#------------#
# Select GPU #
#------------#

    # Source the gpu script
    SELECT_GPU="${SCRIPT_DIR}/tui/select-gpu.sh"
    # Run the script
    "${SELECT_GPU}"
    # Source the GPU varible
   source "${SCRIPT_DIR}/config/gpu.conf"
#______________________________________________________#
##======================================================##
#                       Done!                            #
##======================================================##

##########################################################
######################- PART4 -###########################
#
#
# Locale - timezone

#______________________________________________________#
#--------#
# locale #
#--------#

# Source the locale script
SET_LOCALE="${SCRIPT_DIR}/tui/select-locale.sh"

# Give the user the option to select a locale
"${SET_LOCALE}"

#______________________________________________________#
#----------#
# timezone #
#----------#

# Source the timezone script
SET_TIMEZONE="${SCRIPT_DIR}/tui/select-timezone.sh"

# Give the user the option to select a timezone
"${SET_TIMEZONE}"
#______________________________________________________#
##======================================================##
#                       Done!                            #
##======================================================##

######################- PART5 -###########################
#
#
# Set Hostname - Create username - Create password

# Source hostanme tui
SET_HOSTNAME="${SCRIPT_DIR}/tui/select-hostname.sh"
# Source user-make tui
SET_USERNAME="${SCRIPT_DIR}/tui/select-user.sh"

# set hostname
"${SET_HOSTNAME}"
# set username
"${SET_USERNAME}"

# Source the created config
source "${SCRIPT_DIR}/config/hostname.conf"
source "${SCRIPT_DIR}/config/user.conf"

##======================================================##
#                       Done!                            #
##======================================================##

######################- PART6 -###########################
#
# Install the base system
# Source the base package list
source "${SCRIPT_DIR}/lib/base-package-list.conf"

# Show the installetion steps for the user
{
    echo "# Installing system base-package..."
    pacstrap -K -N /mnt
    echo "Done!"

    echo "# Installing linux-firmware..."
    pacstrap /mnt linux-firmware
    echo "Done!"

    echo "#Installing base-devel..."
    pacstrap /mnt base-devel
    echo "Done!"
    sleep 1
    echo "Base system installed, initializing user before continuing..."
    sleep 2 
} | dialog --clear --colors --color-mode 2\
    --backtitle "$BACKTITLE" \
    --progressbox "\Zb\Z4Installing the base system" 19 70

##======================================================##
#                       Done!                            #
##======================================================##

######################- PART7 -###########################
#
# creating user and configure the home directory
# Source the user install/setup script
source "${SCRIPT_DIR}/config/user.conf"
source "${SCRIPT_DIR}/install-scripts/install-user.sh"


# Show the user some steps and info
{
echo "# initializing the home directory"
sleep 1
echo "# creating user"
sleep 1
echo "# creating user password"
sleep 1
echo "# creating root password"
sleep 1
echo "# add user to the groups\nwheel,audio,video,storage,render,optical,input,games"
sleep 1
install_user
echo "Done!"
sleep 2
} | dialog --clear --colors --color-mode 2\
    --backtitle "$BACKTITLE" \
    --progressbox "\Zb\Z4Creating user, password and the home directory" 15 90



######################- PART8 -###########################
#
# Continue with the installation
#

# Source the package list
 ${SCRIPT_DIR}/lib/package-list.conf                        

# Source selected GPU
 ${SCRIPT_DIR}/config/gpu.conf

    # Show the installetion steps for the user
{
    echo "# Installing Arch Linux LTS kernel"
    pacstrap /mnt "${KERNEL_PKG[@]}"
    
    echo "# Installing base package"
    pacstrap /mnt "${base_arch_packages[@]}"
       
    echo "# Installing desktop environment"
    pacstrap /mnt "${desktop_env[@]}"
 
    echo "# Installing complement pkg"
    pacstrap /mnt "${complemet_pkg[@]}"

#-------------------------------GPU-------------------------------#             
            # check if the user have choosen amd or intel gpu
            if [[ "$GPU" == "AMD-INTEL" ]]; then
               echo "# Installing AMD/Intel driver: mesa-tkg-git (Frogging-Family)"
               pacstrap /mnt "${amd_intel_pkg[@]}"
            fi
       
# A hint that the installer may take some time here
echo "__________________________________________________________________________________\nThis part of the installetion including DKMS and compile, it can take some minutes"

            # check if the user have choosen amd or intel gpu
            if [[ "$GPU" == "AMD-INTEL" ]]; then
               echo "# Installing AMD/Intel driver: mesa-tkg-git (Frogging-Family)"
               pacstrap /mnt "${amd_intel_pkg[@]}"
            fi
 
            # check if the user have choosen Nvidia
            if [[ "$GPU" == "NVIDIA" ]]; then
               echo "# Installing Nvidia driver"
               pacstrap /mnt "${nvidia_pkg[@]}"
            fi

            # check if the user have choosen legacy nvidia
            if [[ "$GPU" == "LEGACY-NVIDIA" ]]; then
               echo "# Installing Nvidia driver"
               pacstrap /mnt "${legacy_nvidia_pkg[@]}"
            fi

            # check if the user have choosen Nvidia
            if [[ "$GPU" == "LAPTOP-NVIDIA" ]]; then
               echo "# Installing Nvidia driver with Nvidia Prime"
               pacstrap /mnt "${laptop_nvidia_pkg[@]}"
            fi

            # check if the user have choosen legacy nvidia
            if [[ "$GPU" == "LAPTOP-LEGACY-NVIDIA" ]]; then
               echo "# Installing Nvidia driver with Nvidia Prime"
               pacstrap /mnt "${legacy_nvidia_pkg[@]}"
            fi
#-----------------------------------------------------------------#             

    echo "# Installing ZFS kernel modul(DKMS)"
    pacstrap /mnt "${zfs_pkg[@]}"
    
    echo "# Compiling nordix-optimized-ananicy-cpp"    
    "${SCRIPT_DIR}/install-scripts/aur-install.sh"
    echo "Done!"
    sleep 2
    }




/etc/environment.d/
WLR_DRM_DEVICES=/dev/dri/card1   


















