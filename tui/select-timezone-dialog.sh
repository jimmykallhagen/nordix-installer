#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/../config"
OUTPUT_FILE="${CONFIG_DIR}/timezone.conf"
source "${SCRIPT_DIR}/../lib/timezone.conf"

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
    "Africa"
    "America"
    "Antarctica"
    "Arctic"
    "Asia"
    "Atlantic"
    "Australia"
    "Brazil"
    "Canada"
    "Chile"
    "Europe"
    "Indian"
    "Mexico"
    "Pacific"
)

while true; do
    dialog --clear \
        --backtitle "$BACKTITLE" \
        --title "Timezone" \
        --msgbox "Select the continent for the timezone the system should use." 5 65

    menu_args=()
    i=1
    for opt in "${OPTIONS[@]}"; do
        menu_args+=("$i" "$opt")
        ((i++))
    done

    choice_idx=$(dialog --clear \
         --backtitle "$BACKTITLE" \
         --title "Continent" \
         --no-cancel \
         --stdout --menu "Press Enter to choose" 22 40 14 "${menu_args[@]}")

    CHOICE="${OPTIONS[$((choice_idx-1))]}"

    if dialog --clear  \
        --backtitle "$BACKTITLE" \
        --title "Confirm Continent" \
        --yesno "Confirm continent: ${CHOICE}?" 5 35 2>&1 >/dev/tty; then

        unset region_arr 2>/dev/null
        declare -n region_arr="$CHOICE"

        while true; do
            menu_args=()
            i=1
            for opt in "${region_arr[@]}"; do
                menu_args+=("$i" "$opt")
                ((i++))
            done

            sel_idx=$(dialog --clear \
            --backtitle "$BACKTITLE" \
            --title "Timezone Region" \
            --stdout --menu "Press Enter to choose" 35 40 15 "${region_arr[@]}")
            ret=$?

            if [ $ret -ne 0 ]; then
                break
            fi

            SELECTED_TIMEZONE="${region_arr[$((sel_idx-1))]}"
            echo "TIMEZONE=\"${CHOICE}/${SELECTED_TIMEZONE}\"" > "${OUTPUT_FILE}"
            exit 0
        done
    fi
done
done
