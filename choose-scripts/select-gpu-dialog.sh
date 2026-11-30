#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../gum-lib/gum.conf"
OUTPUT_FILE="${SCRIPT_DIR}/../config/gpu.conf"
unset DRIVER CHOICE

# Title of the installer
BACKTITLE="Nordix Installer"

handle_interrupt() {
    dialog --clear \
        --backtitle "$BACKTITLE" \
        --colors --color-mode 2 \
        --title "Cannot Exit" \
        --msgbox "\Z1You cant exit here" 5 25
    exec "${BASH_SOURCE[0]}" "$@"
}
trap handle_interrupt INT TERM QUIT HUP

OPTIONS=(
    '\Zb\Z1AMD - amdgpu'
    '\Zb\Z4Intel - i915'
    '\Z2NVIDIA - nvidia-open (Turing/Ampere/Ada/Blackwell: 16xx,20xx,30xx,40xx,50xx)'
    '\Z2Legacy NVIDIA - nvidia-580xx (Maxwell/Pascal/Volta: GTX900,10xx,Titan)'
    '\Z2Laptop: NVIDIA - nvidia-open (Turing/Ampere/Ada/Blackwell: 16xx,20xx,30xx,40xx,50xx)'
    '\Z2Laptop: Legacy NVIDIA - nvidia-580xx (Maxwell/Pascal/Volta: GTX900,10xx,Titan)'
)

while true; do

        menu_args=()
        i=1
        for opt in "${OPTIONS[@]}"; do
            menu_args+=("$i" "$opt")
            ((i++))
        done

        choice_idx=$(dialog --clear \
            --backtitle "$BACKTITLE" \
            --colors --color-mode 2 \
            --no-cancel \
            --title "GPU" \
            --stdout --menu "\ZbSelect GPU Drivers" 0 95 7 "${menu_args[@]}")

    CHOICE="${OPTIONS[$((choice_idx-1))]}"

    # convert the selected options to the varible the package installer later will use
    case "$CHOICE" in
        *"AMD - amdgpu")                                                                          GPU="AMD" ;;
        *"Intel - i915")                                                                          GPU="INTEL" ;;
        *"Legacy NVIDIA - nvidia-580xx (Maxwell/Pascal/Volta: GTX900,10xx,Titan)")                GPU="LEGACY-NVIDIA" ;;
        *"NVIDIA - nvidia-open (Turing/Ampere/Ada/Blackwell: 16xx,20xx,30xx,40xx,50xx)")          GPU="NVIDIA" ;;
        *"Laptop: Legacy NVIDIA - nvidia-580xx (Maxwell/Pascal/Volta: GTX900,10xx,Titan)")        GPU="LAPTOP-LEGACY-NVIDIA" ;;
        *"Laptop: NVIDIA - nvidia-open (Turing/Ampere/Ada/Blackwell: 16xx,20xx,30xx,40xx,50xx)")  GPU="LAPTOP-NVIDIA" ;;
    esac

    if dialog --clear \
        --backtitle "$BACKTITLE" \
        --colors --color-mode 2 \
        --title "Confirm GPU" \
        --yesno "Confirm GPU: ${CHOICE}?" 5 90 2>&1 >/dev/tty; then
        
        # Write the selected gpu varable to the file
        echo "GPU=\"$GPU\"" > "${OUTPUT_FILE}"
        break
    fi
done
