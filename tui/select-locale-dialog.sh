#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${SCRIPT_DIR}/../config"
OUTPUT_FILE="${CONFIG_DIR}/locale.conf"
source "${SCRIPT_DIR}/../lib/locale.conf"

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

dialog --clear \
--backtitle "$BACKTITLE" \
--title "Locale" \
--msgbox "Searching for the continents of the world..." 5 50

sleep 1

OPTIONS=(
    "Africa"
    "Asia"
    "Europe"
    "North America Including Central America and Caribbean"
    "South America"
    "Oceania"
    "Other International (Esperanto, Syriac, Toki Pona)"
)

while true; do
    dialog --clear \
    --backtitle "$BACKTITLE" \
    --title "Locale" \
    --msgbox "Select the region for the system language." 5 50

    menu_args=()
    i=1
    for opt in "${OPTIONS[@]}"; do
        menu_args+=("$i" "$opt")
        ((i++))
    done

    choice_idx=$(dialog --clear \
    --backtitle "$BACKTITLE" \
    --title "Continent" \
     --stdout  \
     --no-cancel \
     --menu "Select continent of your system language" 15 75 7 "${menu_args[@]}")

    CHOICE="${OPTIONS[$((choice_idx-1))]}"

    case "$CHOICE" in
        "Africa")                                                CONTINENT_NAME="AFRICA" ;;
        "Asia")                                                  CONTINENT_NAME="ASIA" ;;
        "Europe")                                                CONTINENT_NAME="EUROPE" ;;
        "North America Including Central America and Caribbean") CONTINENT_NAME="NORTH_AMERICA_INCL_CENTRAL_AMERICA_AND_CARIBBEAN" ;;
        "South America")                                         CONTINENT_NAME="SOUTH_AMERICA" ;;
        "Oceania")                                               CONTINENT_NAME="OCEANIA" ;;
        "Other International (Esperanto, Syriac, Toki Pona)")    CONTINENT_NAME="OTHER_INTERNATIONAL" ;;
    esac

    if dialog --clear \
        --backtitle "$BACKTITLE" \
        --title "Confirm Continent" \
        --yesno "Confirm continent: ${CHOICE}?" 5 75 2>&1 >/dev/tty; then

        # Rensa eventuell gammal nameref för att undviga bash-varningar
        unset continent_list 2>/dev/null
        # Skapa en dynamisk referens till arrayn som definierats i locale.conf
        declare -n continent_list="$CONTINENT_NAME"

        while true; do
            menu_args=()
            i=1
            for opt in "${continent_list[@]}"; do
                menu_args+=("$i" "$opt")
                ((i++))
            done

            sel_idx=$(dialog --clear \
            --backtitle "$BACKTITLE" \
            --colors --color-mode 2 \
            --title "Language" \
            --stdout \
            --menu "Press Enter to choose" 25 70 15 "${menu_args[@]}")
            ret=$?

            # Om användaren väljer Cancel/Esc (ret != 0) bryt ur den inre loopen
            # vilket automatiskt fortsätter den yttre loopen (kontinentval)
            if [ $ret -ne 0 ]; then
                break
            fi

            SELECTED_LOCALE="${continent_list[$((sel_idx-1))]}"
            case_locale
            echo "LOCALE=\"$_LOCALE\"" > "${OUTPUT_FILE}"
            exit 0
        done
    fi
done