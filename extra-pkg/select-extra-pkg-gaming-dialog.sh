#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_FILE="${SCRIPT_DIR}/../config/extra-pkg-gaming.conf"
BACKTITLE="Nordix Installer"
clear


# menu options
OPTIONS=(
    "Steam - Game launcher"
    "Gamescope Session - SteamOS gaming session ported from ChimeraOS (Gaming without desktop)"
    "Lutris - Cross-platform game launcher and manager"
    "Heroic - An Open source Launcher for Epic, Amazon and GOG Games"
    "umu-launcher - To run Proton with fixes outside of Steam"
    "Faugus launcher - A simple and lightweight app for running Windows games using UMU-Launcher"
    "Universe & Universe Desktop - Gathers your games from Steam, Epic, GOG and emulators in a console-like environment"
    "ProtonPlus - Install and manage custom Proton and wine versions for Steam, Lutris and Heroic"
    "Gamescope - SteamOS compositor"
    "Goverlay - Gaming overlay for Steam, Lutris, Heroic and more"
    "Vesktop - Customizable and privacy friendly Discord desktop app, built with Linux in mind"
)

handle_interrupt() {
    dialog --clear \
        --backtitle "$BACKTITLE" \
        --colors --color-mode 2 \
        --title "\Zb\Z1Cannot Exit" \
        --msgbox "You cant exit here" 5 25
    exec "${BASH_SOURCE[0]}" "$@"
}
trap handle_interrupt INT TERM QUIT HUP

while true; do
    dialog --clear \
        --backtitle "$BACKTITLE" \
        --colors --color-mode 2 \
        --title "\ZbExtra Packages" \
        --msgbox "Extra package selection: Gaming" 5 35

    menu_args=()
    i=1
    for opt in "${OPTIONS[@]}"; do
        [[ -z "$opt" ]] && continue
        menu_args+=("$i" "\Zb\Z1$opt" "OFF")
        ((i++))
    done

    selected_tags=$(dialog --clear \
        --backtitle "$BACKTITLE" \
        --title "\Zb\Z0Extra Packages" \
        --colors --color-mode 2 \
        --stdout --checklist "\Zb\Z4| Game launchers - Gaming sessions - Utilities - Discord - Proton" 19 110 9 "${menu_args[@]}")


    opt_list=()
    for o in "${OPTIONS[@]}"; do
        [[ -z "$o" ]] && continue
        opt_list+=("$o")
    done

    # Build option list without empties
    selected_opts=()
    exit_selected=false
    for tag in $selected_tags; do
        opt="${opt_list[$((tag-1))]}"
        selected_opts+=("$opt")
    done

    if $exit_selected || [ ${#selected_opts[@]} -eq 0 ]; then
        dialog --clear \
            --backtitle "$BACKTITLE" \
            --title "Info" \
            --msgbox "Maybe next time" 5 20
        break
    fi
    confirm_text=$(printf "# %s\n" "${selected_opts[@]}")

    if dialog --clear \
            --backtitle "$BACKTITLE" \
            --colors --color-mode 2 \
            --title "\ZbConfirm Packages" \
            --yes-label "I want PKG" \
            --yesno "$confirm_text" 16 110; then
        > "${OUTPUT_FILE}"
        for line in "${selected_opts[@]}"; do
            case "$line" in
                "Steam - Game launcher")                             echo "steam" >> "${OUTPUT_FILE}" ;;
                "Gamescope Session - SteamOS gaming"*)               echo "gamescope-session-steam-git" >> "${OUTPUT_FILE}" ;;
                "Lutris - Cross-platform game launcher and manager") echo "lutris-git" >> "${OUTPUT_FILE}" ;;
                "Heroic"*)                                           echo "heroic-games-launcher-git" >> "${OUTPUT_FILE}" ;;
                "umu-launcher"*)                                     echo "umu-launcher" >> "${OUTPUT_FILE}" ;;
                "Faugus launcher"*)                                  echo "faugus-launcher" >> "${OUTPUT_FILE}" ;;
                "Universe"*)                                         echo "universe universe-desktop" >> "${OUTPUT_FILE}" ;;
                "ProtonPlus"*)                                       echo "protonplus" >> "${OUTPUT_FILE}" ;;
                "Gamescope - SteamOS compositor")                    echo "gamescope" >> "${OUTPUT_FILE}" ;;
                "Goverlay"*)                                         echo "goverlay" >> "${OUTPUT_FILE}" ;;
                "Vesktop"*)                                          echo "vesktop" >> "${OUTPUT_FILE}" ;;
            esac
        done
        break
    fi
done
