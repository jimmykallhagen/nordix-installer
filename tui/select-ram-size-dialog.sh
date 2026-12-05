#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
unset RAM_SIZE CHOICE

MEM_KB=$(grep MemTotal /proc/meminfo | awk '{print $2}')
MEM_GB=$(( (MEM_KB + 1024 * 1024 / 2) / (1024 * 1024) ))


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
"RAM Size - 8GB"
"RAM Size - 16GB"
"RAM Size - 32GB"
"RAM Size - 64GB"
"RAM Size - 128GB"
)

while true; do

    menu_args=()
    i=1
    for opt in "${OPTIONS[@]}"; do
        menu_args+=("$i" "\Zb\Z1$opt")
        ((i++))
    done

    choice_idx=$(dialog --clear \
    --backtitle "$BACKTITLE" \
    --colors --color-mode 2 \
    --no-cancel \
    --title "ZFS Configuration" \
    --stdout --menu "Select Your RAM Size \nNordix detecded \Zb\Z1${MEM_GB}\ZnGB of System RAM" 13 40 7 "${menu_args[@]}")

    CHOICE="${OPTIONS[$((choice_idx-1))]}"

    case "$CHOICE" in
        "RAM Size - 8GB")   RAM_SIZE="8GB" ;;
        "RAM Size - 16GB")  RAM_SIZE="16GB" ;;
        "RAM Size - 32GB")  RAM_SIZE="32GB" ;;
        "RAM Size - 64GB")  RAM_SIZE="64GB" ;;
        "RAM Size - 128GB") RAM_SIZE="128GB" ;;
    esac

    if dialog --clear \
        --backtitle "$BACKTITLE" \
        --colors --color-mode 2 \
        --title "Confirm RAM" \
        --yesno "\ZbConfirm RAM Size: \Z1${CHOICE}\Zn\Zb?" 5 50 2>&1 >/dev/tty; then

        echo "_RAM=\"$RAM_SIZE\"" > "$SCRIPT_DIR/../config/ram-size.conf"
        break
    fi
done
