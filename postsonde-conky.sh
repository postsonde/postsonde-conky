#!/usr/bin/env bash
# ==============================================================================
# RAW INTERFACE // postsonde
# Project:  postsonde-conky - All-in-One System Monitor & To-Do Widget
# Author:   postsonde.github.io
# License:  GNU GPLv3
# ==============================================================================

REPO_RAW_URL="https://raw.githubusercontent.com/postsonde/main/postsonde-conky.sh"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE:-$0}")" 2>/dev/null && pwd)"
[[ ! -d "$SCRIPT_DIR/lang" && -d "./lang" ]] && SCRIPT_DIR="$(pwd)"

CONKY_DIR="$HOME/.conky"
BIN_DIR="$CONKY_DIR/bin"
SETTINGS_FILE="$CONKY_DIR/settings.conf"
TODO_FILE="$HOME/Dokumente/.conkytodo.txt"

# Dracula Palette (24-bit TrueColor)
PURPLE='\033[38;2;189;147;249m'
PINK='\033[38;2;255;121;198m'
CYAN='\033[38;2;139;233;253m'
GREEN='\033[38;2;80;250;123m'
YELLOW='\033[38;2;241;250;140m'
RED='\033[38;2;255;85;85m'
COMMENT='\033[38;2;98;114;164m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${CYAN}[>]${NC} $1"; }
ok()    { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1" >&2; }

# ----------------------------------------------------------------------------
# 1. THEMES
# Format: "Display Name|BG|TEXT|COLOR1|COLOR2|COLOR3_WARN|COLOR5_ALT"
# ----------------------------------------------------------------------------
declare -A THEMES=(
    ["dracula"]="Dracula|282a36|f8f8f2|ff79c6|8be9fd|ff5555|bd93f9"
    ["nord"]="Nord|2e3440|eceff4|88c0d0|81a1c1|bf616a|b48ead"
    ["gruvbox"]="Gruvbox|282828|ebdbb2|fabd2f|8ec07c|fb4934|d3869b"
    ["catppuccin"]="Catppuccin Mocha|1e1e2e|cdd6f4|cba6f7|89dceb|f38ba8|f5c2e7"
    ["tokyonight"]="Tokyo Night|1a1b26|c0caf5|7aa2f7|7dcfff|f7768e|bb9af7"
    ["onedark"]="One Dark|282c34|abb2bf|61afef|56b6c2|e06c75|c678dd"
    ["monokai"]="Monokai Pro|2d2a2e|fcfcfa|ff6188|78dce8|fc9867|ab9df2"
    ["solarized"]="Solarized Dark|002b36|839496|268bd2|2aa198|dc322f|6c71c4"
    ["everforest"]="Everforest|2d353b|d3c6aa|a7c080|83c092|e67e80|d699b6"
    ["rosepine"]="Rosé Pine|191724|e0def4|ebbcba|9ccfd8|eb6f92|c4a7e7"
    ["kanagawa"]="Kanagawa|1f1f28|dcd7ba|7e9cd8|7fb4ca|e82424|957fb8"
    ["matrix"]="Matrix Green|0d0d0d|d0f0d0|00ff41|00cc33|ff3333|39ff14"
)
THEME_ORDER=(
    "dracula" "nord" "gruvbox" "catppuccin" "tokyonight" "onedark"
    "monokai" "solarized" "everforest" "rosepine" "kanagawa" "matrix"
)

show_banner() {
    local mode="${1:-SETUP}"
    local title="POSTSONDE-CONKY  ::  WIDGET MANAGER :: ${mode}"
    echo -e "${PURPLE}${BOLD}"
    printf "  ⚡ RAW INTERFACE // postsonde\n"
    printf "  ╭──────────────────────────────────────────────────────╮\n"
    printf "  │  %-52s│\n" "$title"
    printf "  ╰──────────────────────────────────────────────────────╯\n"
    echo -e "${NC}"
}

# ----------------------------------------------------------------------------
# 2. HELP (-h / --help)
# ----------------------------------------------------------------------------
show_help() {
    show_banner "HELP"
    echo -e "${PINK}${BOLD}USAGE:${NC} ${BOLD}./postsonde-conky.sh${NC} ${CYAN}[OPTION]${NC}"
    echo
    echo -e "${PINK}${BOLD}OPTIONS:${NC}"
    echo -e "  ${GREEN}(no option)${NC}         ${GREEN}Interactive setup & live management menu.${NC}"
    echo -e "  ${CYAN}-l, --lang <code>${NC}   ${CYAN}Set language (e.g. de, en, tr, fr, es).${NC}"
    echo -e "  ${CYAN}-t, --theme <name>${NC}  ${CYAN}Set color theme (dracula, nord, gruvbox, ...).${NC}"
    echo -e "  ${CYAN}-p, --ping <host>${NC}   ${CYAN}Set network ping target (default: google.com).${NC}"
    echo -e "  ${GREEN}    --auto${NC}          ${GREEN}Unattended install (System lang + Dracula).${NC}"
    echo -e "  ${YELLOW}-s, --status${NC}        ${YELLOW}Show running widgets, theme, lang & ping.${NC}"
    echo -e "  ${ORANGE}    --restart${NC}       ${ORANGE}Restart active Conky widgets.${NC}"
    echo -e "  ${RED}-u, --uninstall${NC}     ${RED}Remove postsonde-conky & autostart entries.${NC}"
    echo -e "  ${YELLOW}-h, --help${NC}          ${YELLOW}Show this help message and exit.${NC}"
    echo
    echo -e "${PINK}${BOLD}EXAMPLES:${NC}"
    echo -e "  ${GREEN}./postsonde-conky.sh${NC} ${COMMENT}# Interactive menu${NC}   ${CYAN}./postsonde-conky.sh -t nord -p 1.1.1.1${NC}"
    echo
}

# ----------------------------------------------------------------------------
# 3. STATUS (--status)
# ----------------------------------------------------------------------------
show_status() {
    show_banner "STATUS"
    echo -e "${PINK}${BOLD}  ╭─ CONKY WIDGET & SYSTEM STATUS ───────────────────────╮${NC}"

    if command -v conky >/dev/null 2>&1; then
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Conky Binary:${NC}   ${GREEN}${BOLD}● installed${NC}"
    else
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Conky Binary:${NC}   ${RED}${BOLD}✗ missing${NC}"
    fi

    if pgrep -x "conky" >/dev/null 2>&1; then
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Active Widgets:${NC} ${GREEN}${BOLD}● running${NC}"
    else
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Active Widgets:${NC} ${YELLOW}${BOLD}○ stopped${NC}"
    fi

    if [[ -f "$SETTINGS_FILE" ]]; then
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Theme:${NC}          ${PINK}${BOLD}${THEME_KEY:-dracula}${NC}"
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Language:${NC}       ${CYAN}${BOLD}${LANG_CODE:-en}${NC}"
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Ping Target:${NC}    ${YELLOW}${BOLD}${PING_TARGET:-google.com}${NC}"
    else
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}Configuration:${NC}  ${YELLOW}${BOLD}not configured yet${NC}"
    fi

    if [[ -f "$TODO_FILE" ]]; then
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}To-Do File:${NC}     ${GREEN}${BOLD}✓ present${NC} ${CYAN}(~/Dokumente/.conkytodo.txt)${NC}"
    else
        echo -e "  ${PINK}${BOLD}│${NC} ${BOLD}To-Do File:${NC}     ${YELLOW}not created yet${NC}"
    fi

    echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
    echo
}

# ----------------------------------------------------------------------------
# 4. UNINSTALL (--uninstall)
# ----------------------------------------------------------------------------
uninstall_conky() {
    show_banner "UNINSTALL"
    info "Stopping active Conky processes..."
    killall conky 2>/dev/null || true

    rm -rf "$CONKY_DIR"
    rm -f "$HOME/.local/bin/postsonde-conky"
    rm -f "$HOME/.local/share/applications/conkytodo.desktop"
    rm -f "$HOME/.config/autostart/conkytodo.desktop"
    rm -f "$HOME/.config/autostart/conky.desktop"

    kbuildsycoca5 --noincremental 2>/dev/null || kbuildsycoca6 --noincremental 2>/dev/null || true
    ok "Removed ~/.conky, desktop launchers & autostart entries."

    if [[ -f "$TODO_FILE" && -t 0 ]]; then
        read -rp "$(echo -e "${YELLOW}[?]${NC} Delete To-Do list (${TODO_FILE}) as well? ${COMMENT}[y/N]${NC}: ")" DEL_TODO
        case "${DEL_TODO,,}" in
            y|yes|j|ja)
                rm -f "$TODO_FILE"
                ok "To-Do list deleted."
                ;;
            *)
                info "Kept existing To-Do list."
                ;;
        esac
    fi

    echo
    echo -e "${GREEN}${BOLD}  ╭──────────────────────────────────────────────────────╮${NC}"
    echo -e "${GREEN}${BOLD}  │  ✓ UNINSTALL COMPLETE :: postsonde-conky removed     │${NC}"
    echo -e "${GREEN}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
    echo
    exit 0
}

# ----------------------------------------------------------------------------
# 5. LOAD LANGUAGE (Local -> GitHub -> Built-in DE/EN Fallback)
# ----------------------------------------------------------------------------
load_language() {
    local code="$1"
    mkdir -p "$CONKY_DIR/lang"

    if [[ "$code" == "de" ]]; then
        L_ASK_PING="Ping-Ziel eingeben (Enter = google.com, 0 = Abbruch)"
        L_START_INSTALL="Starte Einrichtung für Benutzer:"
        L_TODO_CREATED="Versteckte To-Do-Datei unter ~/Dokumente/.conkytodo.txt angelegt."
        L_TODO_EXISTS="Bestehende To-Do-Datei gefunden – bleibt unverändert."
        L_TODO_TITLE="MEINE AUFGABEN"
        L_TODO_1="Bluetooth-Verbindung testen"
        L_TODO_2="Akku-Warnfarbe ausprobieren"
        L_TODO_3="Kaffee genießen"
        L_TODO_COMMENT="Öffnet die versteckte Aufgabenliste"
        L_SEC_STATUS="STATUS & MESSUNG"
        L_BT_LABEL="Bluetooth Funk:"
        L_BT_ON="Aktiviert"
        L_BT_OFF="Ausgeschaltet"
        L_VOL_LABEL="Lautstärke:"
        L_PING_LABEL="Ping"
        L_NOTIF_LABEL="Meldungen:"
        L_UPD_LABEL="Updates:"
        L_UPD_PENDING="ausstehend"
        L_SEC_CPU="PROZESSOR (CPU)"
        L_CPU_LOAD="CPU Last:"
        L_CPU_CORES="Kerne:"
        L_TOP_CPU_L="Top-Prozesse (CPU 1-5):"
        L_TOP_CPU_R="Top-Prozesse (CPU 6-10):"
        L_SEC_RAM="ARBEITSSPEICHER (RAM)"
        L_CLIPBOARD="Zwischenablage:"
        L_TOP_RAM_L="Top-Prozesse (RAM 1-5):"
        L_TOP_RAM_R="Top-Prozesse (RAM 6-10):"
        L_SEC_MEDIA="MEDIEN & SPEICHER"
        L_MEDIA_MOUNTED="Medium:"
        L_MEDIA_UNMOUNTED="Eingesteckt:"
        L_USB_DEV_LABEL="USB:"
        L_SEC_POWER="STROMVERSORGUNG (AKKU)"
        L_BAT_LABEL="Akku"
        L_SEC_NET="NETZWERK & INFRASTRUKTUR"
        L_LOCAL_WIFI="Lokal (WiFi):"
        L_LOCAL_LAN="Lokal (Lan):"
        L_EXT_IP="Externe IP:"
        L_EXT_ERR="Fehler"
    else
        L_ASK_PING="Enter ping target (Enter = google.com, 0 = abort)"
        L_START_INSTALL="Starting setup for user:"
        L_TODO_CREATED="Hidden To-Do file created at ~/Dokumente/.conkytodo.txt."
        L_TODO_EXISTS="Existing To-Do file found – keeping existing file."
        L_TODO_TITLE="MY TASKS"
        L_TODO_1="Test Bluetooth connection"
        L_TODO_2="Try battery warning color"
        L_TODO_3="Enjoy a cup of coffee"
        L_TODO_COMMENT="Opens the hidden task list"
        L_SEC_STATUS="STATUS & METRICS"
        L_BT_LABEL="Bluetooth:"
        L_BT_ON="Enabled"
        L_BT_OFF="Disabled"
        L_VOL_LABEL="Volume:"
        L_PING_LABEL="Ping"
        L_NOTIF_LABEL="Notifications:"
        L_UPD_LABEL="Updates:"
        L_UPD_PENDING="pending"
        L_SEC_CPU="PROCESSOR (CPU)"
        L_CPU_LOAD="CPU Load:"
        L_CPU_CORES="Cores:"
        L_TOP_CPU_L="Top Processes (CPU 1-5):"
        L_TOP_CPU_R="Top Processes (CPU 6-10):"
        L_SEC_RAM="MEMORY (RAM)"
        L_CLIPBOARD="Clipboard:"
        L_TOP_RAM_L="Top Processes (RAM 1-5):"
        L_TOP_RAM_R="Top Processes (RAM 6-10):"
        L_SEC_MEDIA="MEDIA & STORAGE"
        L_MEDIA_MOUNTED="Media:"
        L_MEDIA_UNMOUNTED="Plugged in:"
        L_USB_DEV_LABEL="USB:"
        L_SEC_POWER="POWER SUPPLY (BATTERY)"
        L_BAT_LABEL="Battery"
        L_SEC_NET="NETWORK & INFRASTRUCTURE"
        L_LOCAL_WIFI="Local (WiFi):"
        L_LOCAL_LAN="Local (LAN):"
        L_EXT_IP="External IP:"
        L_EXT_ERR="Error"
    fi

    if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/lang/$code.sh" ]]; then
        cp -f "$SCRIPT_DIR/lang/$code.sh" "$CONKY_DIR/lang/$code.sh"
        source "$CONKY_DIR/lang/$code.sh"
    elif [[ -f "$CONKY_DIR/lang/$code.sh" ]]; then
        source "$CONKY_DIR/lang/$code.sh"
    else
        if curl -fsSL "$REPO_RAW_URL/lang/$code.sh" -o "$CONKY_DIR/lang/$code.sh" 2>/dev/null && [[ -s "$CONKY_DIR/lang/$code.sh" ]]; then
            source "$CONKY_DIR/lang/$code.sh"
        else
            rm -f "$CONKY_DIR/lang/$code.sh"
        fi
    fi

    L_USB_DEV_LABEL="${L_USB_DEV_LABEL:-USB:}"
}

# ----------------------------------------------------------------------------
# 6. INTERACTIVE TUI PROMPTS (0 = Abort, Enter = Default)
# ----------------------------------------------------------------------------
abort_setup() {
    echo
    warn "Aborted by user (0)."
    exit 0
}

ensure_conky_installed() {
    if ! command -v conky >/dev/null 2>&1; then
        warn "'conky' is not installed."
        if command -v nala >/dev/null 2>&1; then
            info "Installing conky via nala..."
            sudo nala update && sudo nala install -y conky-all
        elif command -v apt >/dev/null 2>&1; then
            info "Installing conky via apt..."
            sudo apt update && sudo apt install -y conky-all
        else
            error "Please install 'conky-all' manually and re-run."
            exit 1
        fi
    fi
}

prompt_language() {
    echo
    echo -e "${PINK}${BOLD}  ╭─ SELECT LANGUAGE ────────────────────────────────────╮${NC}"
    LANG_CODES=()
    local LANG_SEARCH_DIR="" d f c l_disp
    for d in "$SCRIPT_DIR/lang" "./lang" "$CONKY_DIR/lang"; do
        if [[ -d "$d" ]] && ls "$d"/*.sh >/dev/null 2>&1; then
            LANG_SEARCH_DIR="$d"
            break
        fi
    done

    if [[ -n "$LANG_SEARCH_DIR" ]]; then
        local idx=1
        for f in "$LANG_SEARCH_DIR"/*.sh; do
            c=$(basename "$f" .sh)
            LANG_CODES+=("$c")
            l_disp=$(awk -F'"' '/^L_LANG_NAME=/{print $2; exit}' "$f")
            printf "  ${PINK}│${NC}  ${CYAN}%2d)${NC} %-22s ${COMMENT}(%s)${NC}\n" "$idx" "${l_disp:-$c}" "$c"
            ((idx++))
        done
    else
        LANG_CODES=("de" "en" "tr" "fr" "es" "it" "ru" "zh" "ja")
        echo -e "  ${PINK}│${NC}  ${CYAN}1)${NC} Deutsch (de)    ${CYAN}4)${NC} Français (fr)   ${CYAN}7)${NC} Русский (ru)"
        echo -e "  ${PINK}│${NC}  ${CYAN}2)${NC} English (en)    ${CYAN}5)${NC} Español (es)    ${CYAN}8)${NC} 简体中文 (zh)"
        echo -e "  ${PINK}│${NC}  ${CYAN}3)${NC} Türkçe (tr)     ${CYAN}6)${NC} Italiano (it)   ${CYAN}9)${NC} 日本語 (ja)"
    fi
    echo -e "  ${PINK}│${NC}  ${COMMENT}Enter = Default (${LANG_CODE:-$SYS_LANG})  |  0 = Abort${NC}"
    echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"

    read -rp "$(echo -e "${CYAN}[?]${NC} Language [1-${#LANG_CODES[@]}]: ")" L_CHOICE
    [[ "$L_CHOICE" == "0" ]] && abort_setup
    if [[ "$L_CHOICE" =~ ^[0-9]+$ ]] && [[ "$L_CHOICE" -ge 1 && "$L_CHOICE" -le "${#LANG_CODES[@]}" ]]; then
        LANG_CODE="${LANG_CODES[$((L_CHOICE-1))]}"
    elif [[ -n "$L_CHOICE" ]]; then
        LANG_CODE="${L_CHOICE,,}"
    else
        LANG_CODE="${LANG_CODE:-$SYS_LANG}"
    fi
}

prompt_theme() {
    echo
    echo -e "${PINK}${BOLD}  ╭─ SELECT COLOR THEME ─────────────────────────────────╮${NC}"
    local total=${#THEME_ORDER[@]}
    local half=$(( (total + 1) / 2 ))
    local i=0
    while [[ $i -lt $half ]]; do
        local k1="${THEME_ORDER[$i]}"
        IFS='|' read -r n1 _ _ c1_hex _ <<< "${THEMES[$k1]}"
        local rgb1="\033[38;2;$((16#${c1_hex:0:2}));$((16#${c1_hex:2:2}));$((16#${c1_hex:4:2}))m"
        local left_str
        printf -v left_str "${rgb1}${BOLD}%2d) %-18s${NC}" "$((i+1))" "$n1"

        local right_str=""
        local j=$((i + half))
        if [[ $j -lt $total ]]; then
            local k2="${THEME_ORDER[$j]}"
            IFS='|' read -r n2 _ _ c2_hex _ <<< "${THEMES[$k2]}"
            local rgb2="\033[38;2;$((16#${c2_hex:0:2}));$((16#${c2_hex:2:2}));$((16#${c2_hex:4:2}))m"
            printf -v right_str "${rgb2}${BOLD}%2d) %-18s${NC}" "$((j+1))" "$n2"
        fi
        echo -e "  ${PINK}│${NC}  ${left_str}  ${right_str}"
        ((i++))
    done
    echo -e "  ${PINK}│${NC}  ${COMMENT}Enter = Default (${THEME_KEY:-dracula})  |  0 = Abort${NC}"
    echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"

    read -rp "$(echo -e "${CYAN}[?]${NC} Theme [1-${#THEME_ORDER[@]}]: ")" T_CHOICE
    [[ "$T_CHOICE" == "0" ]] && abort_setup
    if [[ "$T_CHOICE" =~ ^[0-9]+$ ]] && [[ "$T_CHOICE" -ge 1 && "$T_CHOICE" -le "${#THEME_ORDER[@]}" ]]; then
        THEME_KEY="${THEME_ORDER[$((T_CHOICE-1))]}"
    elif [[ -n "$T_CHOICE" && -n "${THEMES[${T_CHOICE,,}]:-}" ]]; then
        THEME_KEY="${T_CHOICE,,}"
    else
        THEME_KEY="${THEME_KEY:-dracula}"
    fi
}

prompt_ping() {
    echo
    read -rp "$(echo -e "${CYAN}[?]${NC} ${L_ASK_PING}: ")" P_INPUT
    [[ "$P_INPUT" == "0" ]] && abort_setup
    PING_TARGET="${P_INPUT:-${PING_TARGET:-google.com}}"
}
# ----------------------------------------------------------------------------
# 7. APPLY CONFIGURATION & GENERATE WIDGETS
# ----------------------------------------------------------------------------
apply_config() {
    ensure_conky_installed
    LANG_CODE="${LANG_CODE:-en}"
    THEME_KEY="${THEME_KEY:-dracula}"
    PING_TARGET="${PING_TARGET:-google.com}"

    if [[ -z "${THEMES[$THEME_KEY]:-}" ]]; then
        warn "Unknown theme '$THEME_KEY', falling back to 'dracula'."
        THEME_KEY="dracula"
    fi

    load_language "$LANG_CODE"
    IFS='|' read -r THEME_NAME T_BG T_TEXT T_C1 T_C2 T_C3 T_C5 <<< "${THEMES[$THEME_KEY]}"

    CURRENT_USER=$(whoami)
    info "$L_START_INSTALL ${BOLD}$CURRENT_USER${NC}"

    mkdir -p "$CONKY_DIR" "$BIN_DIR"
    mkdir -p "$HOME/.config/autostart"
    mkdir -p "$HOME/.local/share/applications"
    mkdir -p "$HOME/Dokumente"

    cat << EOF > "$SETTINGS_FILE"
LANG_CODE="$LANG_CODE"
THEME_KEY="$THEME_KEY"
PING_TARGET="$PING_TARGET"
EOF

    if [[ ! -f "$TODO_FILE" ]]; then
        cat << EOF > "$TODO_FILE"
[ ] $L_TODO_1

[ ] $L_TODO_2

[ ] $L_TODO_3
EOF
        ok "$L_TODO_CREATED"
    else
        info "$L_TODO_EXISTS"
    fi

    # 7a. Bluetooth status
    cat << EOF > "$BIN_DIR/bt.sh"
#!/bin/bash
if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    dev=\$(bluetoothctl devices Connected 2>/dev/null | head -n1 | cut -d' ' -f3-)
    if [ -z "\$dev" ]; then
        dev=\$(bluetoothctl info 2>/dev/null | awk -F': ' '/Name:/{print \$2; exit}')
    fi
    echo "\${dev:-$L_BT_ON}" | cut -c1-20
else
    echo "$L_BT_OFF"
fi
EOF

    # 7b. Volume
    cat << 'EOF' > "$BIN_DIR/vol.sh"
#!/bin/bash
v=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -oP '\d+%' | head -1)
if [ -z "$v" ]; then
    v=$(amixer get Master 2>/dev/null | grep -oP '\[\d+%\]' | tr -d '[]' | head -1)
fi
echo "${v:-0%}"
EOF

    # 7c. KDE Plasma Notifications
    cat << 'EOF' > "$BIN_DIR/notif.sh"
#!/bin/bash
c=$(qdbus6 org.kde.plasmashell /org/kde/osdService org.kde.plasmashell.activeNotifications 2>/dev/null || qdbus org.kde.plasmashell /org/kde/osdService org.kde.plasmashell.activeNotifications 2>/dev/null)
if [ -z "$c" ] || ! [[ "$c" =~ ^[0-9]+$ ]]; then
    c=$(python3 -c '
import sqlite3, os, glob
paths = glob.glob(os.path.expanduser("~/.local/share/plasmashell/notifications/*"))
total = 0
for p in paths:
    if os.path.isfile(p):
        try:
            con = sqlite3.connect(p)
            cur = con.execute("SELECT COUNT(*) FROM notifications WHERE read=0")
            row = cur.fetchone()
            if row:
                total += row[0]
        except Exception:
            pass
print(total)
' 2>/dev/null)
fi
echo "${c:-0}"
EOF

    # 7d. Updates
    cat << 'EOF' > "$BIN_DIR/updates.sh"
#!/bin/bash
if command -v nala >/dev/null 2>&1; then
    cnt=$(nala list --upgradable 2>/dev/null | grep -cE '^[a-zA-Z0-9]')
else
    cnt=$(apt-get -s upgrade 2>/dev/null | grep -c '^Inst ')
fi
echo "${cnt:-0}"
EOF

    # 7e. Media & USB devices
    cat << EOF > "$BIN_DIR/media.sh"
#!/bin/bash
lsusb 2>/dev/null | grep -viE "root hub|Linux Foundation|Integrated Camera|Bluetooth|Fingerprint|Card Reader|Smartcard" | while read -r line; do
    dev=\$(echo "\$line" | sed -E 's/^Bus [0-9]+ Device [0-9]+: ID [0-9a-f:]+ //; s/Corp\.|Inc\.|Semiconductor//g; s/  +/ /g' | cut -c1-26)
    [ -n "\$dev" ] && echo "\${color}$L_USB_DEV_LABEL \${alignr}\${color5}\$dev\${color}"
done

lsblk -rno NAME,TRAN,TYPE,MOUNTPOINT,LABEL 2>/dev/null | while read -r name tran type mp lbl; do
    if [ "\$tran" = "usb" ] && [ "\$type" = "part" ]; then
        if [ -n "\$mp" ]; then
            mp_clean=\$(printf '%b' "\$mp")
            echo "\${color}$L_MEDIA_MOUNTED \${color5}\$mp_clean"
            echo "\${color5}\${fs_bar 4 \$mp_clean}\${color}"
        else
            disp="\${lbl:-\$name}"
            echo "\${color}$L_MEDIA_UNMOUNTED \${color5}\$disp\${color}"
        fi
    fi
done
EOF

    # 7f. External batteries
    cat << 'EOF' > "$BIN_DIR/power.sh"
#!/bin/bash
upower -e 2>/dev/null | grep -vE "BAT0|BAT1|line_power|DisplayDevice" | while read -r dev; do
    info=$(upower -i "$dev" 2>/dev/null)
    batt=$(echo "$info" | awk -F': +' '/percentage:/{print $2; exit}')
    if [ -n "$batt" ]; then
        name=$(echo "$info" | awk -F': +' '/model:/{print $2; exit}')
        [ -z "$name" ] && name=$(basename "$dev")
        num=${batt%%%}
        num=${num%,*}
        num=${num%.*}
        col='${color2}'
        if [ -n "$num" ] && [ "$num" -lt 20 ] 2>/dev/null; then
            col='${color3}'
        fi
        short_name=$(echo "$name" | cut -c1-22)
        echo "\${color5}${short_name}: \${alignr}${col}${batt}\${color}"
    fi
done
EOF

    chmod +x "$BIN_DIR"/*.sh

    # Left Conky Config (To-Do)
    cat << EOF > "$CONKY_DIR/todo-left.conf"
conky.config = {
    alignment = 'top_left',
    gap_x = 25,
    gap_y = 50,
    minimum_width = 280,
    maximum_width = 280,
    background = true,
    own_window = true,
    own_window_type = 'normal',
    own_window_transparent = false,
    own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
    own_window_argb_visual = true,
    own_window_argb_value = 45,
    own_window_colour = '$T_BG',
    double_buffer = true,
    update_interval = 2.0,
    draw_shades = false,
    draw_outline = false,
    draw_borders = false,
    use_xft = true,
    font = 'DejaVu Sans:size=10',
    uppercase = false,
    default_color = '$T_TEXT',
    color1 = '$T_C1',
    color2 = '$T_C2',
};

conky.text = [[
\${color1}\${font DejaVu Sans:bold:size=12}$L_TODO_TITLE\${font}\${color}
\${color1}\${hr 1}\${color}
\${execp cat ~/Dokumente/.conkytodo.txt | sed 's/^/  /'}
]];
EOF
    # Right Conky Config (System Monitor)
    cat << EOF > "$CONKY_DIR/clean-all-in-one.conf"
conky.config = {
    alignment = 'top_right',
    gap_x = 25,
    gap_y = 50,
    minimum_width = 310,
    maximum_width = 310,
    minimum_height = 700,
    background = true,
    own_window = true,
    own_window_type = 'normal',
    own_window_hints = 'undecorated,below,sticky,skip_taskbar,skip_pager',
    own_window_argb_visual = true,
    own_window_argb_value = 45,
    own_window_colour = '$T_BG',
    double_buffer = true,
    update_interval = 1.0,
    top_name_width = 7,
    draw_shades = false,
    draw_outline = false,
    draw_borders = false,
    use_xft = true,
    font = 'DejaVu Sans:size=9',
    uppercase = false,
    default_color = '$T_TEXT',
    color1 = '$T_C1',
    color2 = '$T_C2',
    color3 = '$T_C3',
    color5 = '$T_C5',
};

conky.text = [[
\${color2}\${font DejaVu Sans:bold:size=18}\${time %H:%M:%S}\${font} \${color1}\${font DejaVu Sans:bold:size=10}\${time %d. %B %Y}\${font}
\${color}OS: \${color2}\$sysname \$machine \${alignr}\${color}Kernel: \${color2}\$kernel
\${color}Uptime: \${color2}\$uptime
\${color1}\${hr 1}\${color}

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_STATUS\${font}\${color}
\${color}$L_BT_LABEL \${alignr}\${color5}\${execi 5 ~/.conky/bin/bt.sh}\${color}
\${color}$L_VOL_LABEL \${alignr}\${color2}\${execi 1 ~/.conky/bin/vol.sh}
\${color}$L_PING_LABEL ($PING_TARGET): \${alignr}\${color2}\${execi 30 ping -c 1 -W 2 $PING_TARGET 2>/dev/null | grep -oP 'time=\K[\d.]+' | head -1} ms
\${color}$L_NOTIF_LABEL \${alignr}\${color2}\${execi 3 ~/.conky/bin/notif.sh}
\${color}$L_UPD_LABEL \${alignr}\${color2}\${execi 1800 ~/.conky/bin/updates.sh} $L_UPD_PENDING
\${color1}\${hr 1}\${color}

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_CPU\${font}\${color}
\${color2}\${execi 600 lscpu | grep -E 'Modellname|Model name' | cut -d':' -f2 | sed -e 's/^[ \t]*//' | cut -c1-32}\${color}
\${color}$L_CPU_LOAD\${color2} \${cpu cpu0}% \${alignr}\${color}Temp: \${if_match \${acpitemp} >= 65}\${color3}\${else}\${color2}\${endif}\${acpitemp}°C\${color}
\${color2}\${cpubar cpu0 4}\${color}

\${color}$L_CPU_CORES\${color2}
  C1: \${cpu cpu1}% \${alignr}\${cpubar cpu1 4,110}
  C2: \${cpu cpu2}% \${alignr}\${cpubar cpu2 4,110}
  C3: \${cpu cpu3}% \${alignr}\${cpubar cpu3 4,110}
  C4: \${cpu cpu4}% \${alignr}\${cpubar cpu4 4,110}

\${color}$L_TOP_CPU_L\${goto 168}$L_TOP_CPU_R\${color5}
  1. \${top name 1}\${goto 102}\${top cpu 1}%\${goto 168} 6. \${top name 6}\${goto 268}\${top cpu 6}%
  2. \${top name 2}\${goto 102}\${top cpu 2}%\${goto 168} 7. \${top name 7}\${goto 268}\${top cpu 7}%
  3. \${top name 3}\${goto 102}\${top cpu 3}%\${goto 168} 8. \${top name 8}\${goto 268}\${top cpu 8}%
  4. \${top name 4}\${goto 102}\${top cpu 4}%\${goto 168} 9. \${top name 9}\${goto 268}\${top cpu 9}%
  5. \${top name 5}\${goto 102}\${top cpu 5}%\${goto 168}10. \${top name 10}\${goto 268}\${top cpu 10}%

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_RAM\${font}\${color}
\${color}RAM:\${color2} \$mem / \$memmax \${alignr}\$memperc%
\${color2}\${membar 4}\${color}
\${color}Cache: \${color2}\${cached} \${alignr}\${color}Buffer: \${color2}\${buffers}
\${color}$L_CLIPBOARD \${alignr}\${color2}\${execi 2 xclip -selection clipboard -o 2>/dev/null | wc -c | awk '{print \$1" Bytes"}'}

\${color}$L_TOP_RAM_L\${goto 168}$L_TOP_RAM_R\${color5}
  1. \${top_mem name 1}\${goto 102}\${top_mem mem_res 1}\${goto 168} 6. \${top_mem name 6}\${goto 268}\${top_mem mem_res 6}
  2. \${top_mem name 2}\${goto 102}\${top_mem mem_res 2}\${goto 168} 7. \${top_mem name 7}\${goto 268}\${top_mem mem_res 7}
  3. \${top_mem name 3}\${goto 102}\${top_mem mem_res 3}\${goto 168} 8. \${top_mem name 8}\${goto 268}\${top_mem mem_res 8}
  4. \${top_mem name 4}\${goto 102}\${top_mem mem_res 4}\${goto 168} 9. \${top_mem name 9}\${goto 268}\${top_mem mem_res 9}
  5. \${top_mem name 5}\${goto 102}\${top_mem mem_res 5}\${goto 168}10. \${top_mem name 10}\${goto 268}\${top_mem mem_res 10}

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_MEDIA\${font}\${color}
\${color}System (/): \${color2}\${fs_used /} / \${fs_size /}
\${color2}\${fs_bar 4 /}\${color}
\${execpi 5 ~/.conky/bin/media.sh}

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_POWER\${font}\${color}
\${if_existing /sys/class/power_supply/BAT0}\${if_match \${battery_percent BAT0} < 20}\${color3}\${else}\${color2}\${endif}$L_BAT_LABEL 1: \${battery_percent BAT0}% \${alignr}\${battery_bar 4,100 BAT0}\${endif}\${color}
\${if_existing /sys/class/power_supply/BAT1}\${if_match \${battery_percent BAT1} < 20}\${color3}\${else}\${color2}\${endif}$L_BAT_LABEL 2: \${battery_percent BAT1}% \${alignr}\${battery_bar 4,100 BAT1}\${endif}\${color}
\${execpi 10 ~/.conky/bin/power.sh}

\${color1}\${font DejaVu Sans:bold:size=10}$L_SEC_NET\${font}\${color}
\${if_existing /proc/net/route wlan0}\${color}$L_LOCAL_WIFI \${alignr}\${color2}\${addr wlan0}\${endif}\${if_existing /proc/net/route wlp2s0}\${color}$L_LOCAL_WIFI \${alignr}\${color2}\${addr wlp2s0}\${endif}\${if_existing /proc/net/route eth0}\${color}$L_LOCAL_LAN \${alignr}\${color2}\${addr eth0}\${endif}\${if_existing /proc/net/route enp3s0}\${color}$L_LOCAL_LAN \${alignr}\${color2}\${addr enp3s0}\${endif}
\${color}$L_EXT_IP \${alignr}\${color2}\${execi 3600 curl -s -4 icanhazip.com || echo "$L_EXT_ERR"}
\${if_existing /proc/net/route wlan0}\${color}Download: \${alignr}\${color2}\${downspeed wlan0}
\${color}Upload: \${alignr}\${color2}\${upspeed wlan0}\${endif}\${if_existing /proc/net/route wlp2s0}\${color}Download: \${alignr}\${color2}\${downspeed wlp2s0}
\${color}Upload: \${alignr}\${color2}\${upspeed wlp2s0}\${endif}\${if_existing /proc/net/route eth0}\${color}Download: \${alignr}\${color2}\${downspeed eth0}
\${color}Upload: \${alignr}\${color2}\${upspeed eth0}\${endif}\${if_existing /proc/net/route enp3s0}\${color}Download: \${alignr}\${color2}\${downspeed enp3s0}
\${color}Upload: \${alignr}\${color2}\${upspeed enp3s0}\${endif}
]];
EOF

    # Autostart script
    cat << 'EOF' > ~/.conky/conky-startup.sh
#!/bin/bash
while ! pidof plasmashell >>/dev/null; do sleep 1; done
sleep 5
killall conky 2>/dev/null

conky -c ~/.conky/clean-all-in-one.conf &
conky -c ~/.conky/todo-left.conf &
exit 0
EOF
    chmod +x ~/.conky/conky-startup.sh

    # KDE Application Launcher
    cat << EOF > ~/.local/share/applications/conkytodo.desktop
[Desktop Entry]
Name=Conky ToDo Liste
Comment=$L_TODO_COMMENT
Exec=kate /home/$CURRENT_USER/Dokumente/.conkytodo.txt
Icon=korganizer
Terminal=false
Type=Application
Categories=Utility;
StartupNotify=true
EOF
    chmod +x ~/.local/share/applications/conkytodo.desktop

    rm -rf ~/.local/share/kate/
    rm -f ~/.config/katerc
    kbuildsycoca5 --noincremental 2>/dev/null || kbuildsycoca6 --noincremental 2>/dev/null || true

    cp ~/.local/share/applications/conkytodo.desktop ~/.config/autostart/ 2>/dev/null || true

    cat << EOF > ~/.config/autostart/conky.desktop
[Desktop Entry]
Type=Application
Exec=/home/$CURRENT_USER/.conky/conky-startup.sh
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
Name=Conky Widgets
EOF

    killall conky 2>/dev/null || true
    sleep 1
    nohup conky -c "$CONKY_DIR/clean-all-in-one.conf" >/dev/null 2>&1 &
    nohup conky -c "$CONKY_DIR/todo-left.conf" >/dev/null 2>&1 &
    mkdir -p "$HOME/.local/bin"
    [[ -f "${BASH_SOURCE[0]:-$0}" ]] && install -m 0755 "${BASH_SOURCE[0]:-$0}" "$HOME/.local/bin/postsonde-conky"
    ok "Conky widgets started (${BOLD}$THEME_NAME${NC} | ${CYAN}$LANG_CODE${NC} | ${GREEN}$PING_TARGET${NC})."
}

# ----------------------------------------------------------------------------
# 8. COMPLETION SUMMARY BOX
# ----------------------------------------------------------------------------
print_summary() {
    echo
    echo -e "${GREEN}${BOLD}  ╭─ ACTIVE CONFIGURATION ───────────────────────────────╮${NC}"
    echo -e "  ${GREEN}│${NC}  Status:   ${GREEN}${BOLD}Installed & Running${NC}"
    echo -e "  ${GREEN}│${NC}  Theme:    ${PURPLE}${BOLD}${THEME_NAME}${NC} ${COMMENT}(${THEME_KEY})${NC}"
    echo -e "  ${GREEN}│${NC}  Language: ${CYAN}${BOLD}${LANG_CODE}${NC}   ${GREEN}│${NC}   Ping: ${YELLOW}${BOLD}${PING_TARGET}${NC}"
    echo -e "${GREEN}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
    echo
}

# ----------------------------------------------------------------------------
# 9. ARGUMENT PARSING & INTERACTIVE LOOP MENU
# ----------------------------------------------------------------------------
[[ -f "$SETTINGS_FILE" ]] && source "$SETTINGS_FILE"

ARG_LANG=""
ARG_THEME=""
ARG_PING=""
AUTO_MODE=0

[[ ! -t 0 ]] && AUTO_MODE=1

while [[ $# -gt 0 ]]; do
    case "$1" in
        -l|--lang)
            ARG_LANG="${2,,}"
            shift 2
            ;;
        -t|--theme)
            ARG_THEME="${2,,}"
            shift 2
            ;;
        -p|--ping)
            ARG_PING="$2"
            shift 2
            ;;
        --auto)
            AUTO_MODE=1
            shift
            ;;
        -s|--status)
            show_status
            exit 0
            ;;
        --restart)
            killall conky 2>/dev/null || true
            sleep 1
            nohup conky -c "$CONKY_DIR/clean-all-in-one.conf" >/dev/null 2>&1 &
            nohup conky -c "$CONKY_DIR/todo-left.conf" >/dev/null 2>&1 &
            ok "postsonde-conky restarted."
            exit 0
            ;;
        -u|--uninstall)
            uninstall_conky
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            error "Unknown option: $1"
            echo "Run './postsonde-conky.sh --help' for usage."
            exit 1
            ;;
    esac
done

SYS_LANG="${LANG%%_*}"
SYS_LANG="${SYS_LANG%%.*}"
SYS_LANG="${SYS_LANG:-en}"

if [[ "$AUTO_MODE" -eq 1 ]]; then
    LANG_CODE="${ARG_LANG:-${LANG_CODE:-$SYS_LANG}}"
    THEME_KEY="${ARG_THEME:-${THEME_KEY:-dracula}}"
    PING_TARGET="${ARG_PING:-${PING_TARGET:-google.com}}"
    apply_config
    print_summary
elif [[ -n "$ARG_LANG" || -n "$ARG_THEME" || -n "$ARG_PING" ]]; then
    LANG_CODE="${ARG_LANG:-${LANG_CODE:-$SYS_LANG}}"
    THEME_KEY="${ARG_THEME:-${THEME_KEY:-dracula}}"
    PING_TARGET="${ARG_PING:-${PING_TARGET:-google.com}}"
    apply_config
    print_summary
else
    clear
    if [[ ! -f "$SETTINGS_FILE" ]]; then
        show_banner "SETUP"
        prompt_language
        load_language "$LANG_CODE"
        prompt_theme
        prompt_ping
        apply_config
        print_summary
    fi

    while true; do
        show_banner "MENU"
        echo -e "${PINK}${BOLD}  ╭─ CONKY CONTROL PANEL ────────────────────────────────╮${NC}"
        echo -e "  ${PINK}│${NC} Active: ${PURPLE}${BOLD}${THEME_KEY:-dracula}${NC} | ${CYAN}${BOLD}${LANG_CODE:-$SYS_LANG}${NC} | ${YELLOW}${BOLD}${PING_TARGET:-google.com}${NC}"
        echo -e "  ${PINK}├──────────────────────────────────────────────────────┤${NC}"
        echo -e "  ${PINK}│${NC}  ${GREEN}1)${NC} ${GREEN}Full setup / Komplette Einrichtung${NC}"
        echo -e "  ${PINK}│${NC}  ${CYAN}2)${NC} ${CYAN}Change theme / Theme wechseln${NC}"
        echo -e "  ${PINK}│${NC}  ${CYAN}3)${NC} ${CYAN}Change ping target / Ping-Ziel ändern${NC}"
        echo -e "  ${PINK}│${NC}  ${CYAN}4)${NC} ${CYAN}Change language / Sprache ändern${NC}"
        echo -e "  ${PINK}│${NC}  ${GREEN}5)${NC} ${GREEN}Status & info / Status anzeigen${NC}"
        echo -e "  ${PINK}│${NC}  ${RED}6)${NC} ${RED}Uninstall / Deinstallieren${NC}"
        echo -e "  ${PINK}│${NC}  ${ORANGE}0)${NC} ${ORANGE}Exit / Beenden${NC}"
        echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"

        read -rp "$(echo -e "${CYAN}[?]${NC} Choice [0-6]: ")" MENU_ACTION
        case "${MENU_ACTION,,}" in
            1)
                prompt_language
                load_language "$LANG_CODE"
                prompt_theme
                prompt_ping
                apply_config
                print_summary
                ;;
            2)
                prompt_theme
                apply_config
                print_summary
                ;;
            3)
                load_language "${LANG_CODE:-$SYS_LANG}"
                prompt_ping
                apply_config
                print_summary
                ;;
            4)
                prompt_language
                apply_config
                print_summary
                ;;
            5)
                show_status
                ;;
            6)
                uninstall_conky
                ;;
            0|q|exit)
                print_summary
                exit 0
                ;;
            *)
                warn "Invalid choice / Ungültige Auswahl."
                ;;
        esac
    done
fi
