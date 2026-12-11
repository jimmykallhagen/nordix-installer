#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#------------------------------------#
# Check if our builder is allive     #
# If not, create the user builder    #
#                                    #
# Source to create builder           #
source "$SCRIPT_DIR/make-builder.sh"
#------------------------------------#

# Create the build directory and give it to builder
mkdir -p "${SCRIPT_DIR}/builds" && chown builder:builder -R "${SCRIPT_DIR}/builds"

# Enter the build dir 
cd "${SCRIPT_DIR}/builds"

# Clone the annicy-cpp and give it to builder
git clone https://aur.archlinux.org/nordix-optimized-ananicy-cpp.git && chown builder:builder -R "${SCRIPT_DIR}/builds/nordix-optimized-ananicy-cpp"
ret=$?

#-------Fail check and a try to fix it if the git clone have failed
		if [[ "$ret" -ne 0 ]]; then
  		     ret=""
    		 git clone https://aur.archlinux.org/nordix-optimized-ananicy-cpp.git && chown builder:builder -R "${SCRIPT_DIR}/builds/nordix-optimized-ananicy-cpp"
		     ret=$?
		     sleep 2
		fi
		# One last check, and if that doesn’t work—take a chance.
		if [[ "$ret" -ne 0 ]]; then
			if [[ -d "${SCRIPT_DIR}/builds/nordix-optimized-ananicy-cpp" ]]; then
          		cd nordix-optimized-ananicy-cpp/
          		# Build the package as builder (builder is the best builder) 
                su builder -c "makepkg -s --noconfirm"
                # Install the package
                pacstrap -U /mnt *.zst
  		      else
        		# we have faild, the rest of the isntaller should go on without nordix-optimized-ananicy-cpp
              exit 0
    		fi
 		fi
#-------Fail check ends

cd nordix-optimized-ananicy-cpp/

# Build the package as builder (builder is the best builder)
su builder -c "makepkg -s --noconfirm"

# Install the package
pacstrap -U /mnt *.zst