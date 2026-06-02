#!/usr/bin/env bash

# Set colors for output
MAGENTA="$(tput setaf 5)"
ORANGE="$(tput setaf 214)"
RED="$(tput setaf 1)"
YELLOW="$(tput setaf 3)"
GREEN="$(tput setaf 2)"
BLUE="$(tput setaf 4)"
SKY_BLUE="$(tput setaf 6)"
RESET="$(tput sgr0)"

app="sddm"
srcDir="themes"
destDir="/usr/share/sddm/themes"
lockscreenDir="$HOME/.config/quickshell/modules/SessionLock"

# Ensure source and destination exist
mkdir -p "$srcDir"
# Note: destDir usually requires sudo, so we don't mkdir -p here without sudo check later

compareVersions() { # over engineered version comparison function :)
    # 1. Clean inputs: Strip 'v'/'V', all whitespace, tabs, and trailing newlines
    local ver1=$(echo "$1" | tr -d 'vV[:space:]')
    local ver2=$(echo "$2" | tr -d 'vV[:space:]')

    # If either version string ends up completely empty, return unknown
    if [[ -z "$ver1" || -z "$ver2" ]]; then
        echo "unknown"
        return
    fi

    # 2. Parse into arrays using '.' as the delimiter
    IFS='.' read -r -a v1_parts <<< "$ver1"
    IFS='.' read -r -a v2_parts <<< "$ver2"

    # 3. HEAVY-DUTY PADDING: Force both arrays to have exactly 4 elements (0 to 3)
    for i in {0..3}; do
        if [[ -z "${v1_parts[i]}" ]]; then
            v1_parts[i]=0
        fi
        if [[ -z "${v2_parts[i]}" ]]; then
            v2_parts[i]=0
        fi
    done

    # 4. Strict Directional Left-to-Right Traversal
    for i in {0..3}; do
        if (( v1_parts[i] < v2_parts[i] )); then
            # The destination version (v2) is larger -> An update is available!
            case $i in
                0) echo "major update"; return ;;
                1) echo "minor update"; return ;;
                2) echo "patch update"; return ;;
                3) echo "hotfix update"; return ;;
            esac
        elif (( v1_parts[i] > v2_parts[i] )); then
            # The current version (v1) is larger -> Higher version already here!
            echo "downgrade"
            return
        fi
    done

    # If the loop finishes without returning, all parts matched perfectly
    echo "equal"
} # R.I.P my ADHD brain, this function is way too much for a simple version comparison, 
  # but i'll need it for my hyprland dotfile proj :)
  # better to have this func ahead of time and use it for all my dotfile installers than to rewrite it later when i need it again,

analyze() { # over engineered function to analyze version :)
    version=$(cat ".version" 2>/dev/null || echo "")
    versionDest=$(cat "$destDir/.version" 2>/dev/null || echo "")

    local installStatus=$(compareVersions "$versionDest" "$version")

    if [[ -z "$version" ]]; then
        installMsg=" ${RED}[ Untracked local dots ]${RESET}"
    elif [[ -z "$versionDest" ]]; then
        installMsg=" ${YELLOW}[ Untracked live config ]${RESET}"
    else
        case "$installStatus" in
            "major update")  installMsg=" ${RED}[ MAJOR UPDATE AVAILABLE: v$versionDest -> v$version ]${RESET}" ;;
            "minor update")  installMsg=" ${ORANGE}[ Minor update available: v$versionDest -> v$version ]${RESET}" ;;
            "patch update")  installMsg=" ${SKY_BLUE}[ Patch update available: v$versionDest -> v$version ]${RESET}" ;;
            "hotfix update") installMsg=" ${BLUE}[ Hotfix update available: v$versionDest -> v$version ]${RESET}" ;;
            "downgrade")     installMsg=" ${YELLOW}[ Local version (v$version) is older than live (v$versionDest) ]${RESET}" ;;
            "equal")         installMsg=" ${GREEN}[ Version tags are identical ]${RESET}" ;;
            *)               installMsg=" ${MAGENTA}[ Unknown version status ]${RESET}" ;;
        esac
    fi
}

command_exists(){
    command -v "$1" >/dev/null 2>&1
    return $?
}
package_manager(){
    if command_exists apt;then
        echo "apt"
    elif command_exists pacman;then
        echo "pacman"
    elif command_exists dnf;then
        echo "dnf"
    else
        echo "none"
    fi
}
check_sudo(){
    if sudo -n true 2>/dev/null; then
        has_sudo=1
    else
        has_sudo=0
    fi
}
install_pkg_dynamic(){
    check_sudo
    echo -e "\n$BLUE[Package] : $GREEN$1$RESET\n"
    if [[ $has_sudo -eq 0 ]]; then
        echo -e "You do NOT have sudo privileges. So, you are prompted for sudo password.\n$NOTE You'll not be asked for other packages if you use password correctly now"
    fi

    if [[ $2 == default || -z $2 ]];then
        if [[ $(package_manager) == "apt" ]];then
            sudo apt install "$1"
        elif [[ $(package_manager) == "pacman" ]];then
            sudo pacman -S "$1" --needed
        elif [[ $(package_manager) == "dnf" ]];then
            sudo dnf install "$1"
        fi
    elif [[ $2 == install-force ]];then
        if [[ $(package_manager) == "apt" ]];then
            sudo apt install "$1" -y
        elif [[ $(package_manager) == "pacman" ]];then
            sudo pacman -S "$1" --needed --noconfirm
        elif [[ $(package_manager) == "dnf" ]];then
            sudo dnf install "$1" -y
        fi
    else
        echo "invalid option for installation, ..."
        return 1;
    fi
    return 0;
}

# --- Theme Specific Functions ---

# copy_path: Robustly copies a directory or file using tar to preserve links and attributes
copy_path() {
    local src="$1"
    local dst="$2"
    local dir=$(dirname "$dst")

    local excludes=( \
        "installer_TsddmP_dots.sh" \
        ".git" \
        ".gitignore" \
        "GEMINI.md" \
        "nohup.out" \
        "LICENSE" \
        "README.md" \
        ".version" \
    )

    local tar_excludes=()
    for e in "${excludes[@]}"; do
        tar_excludes+=( --exclude="$e" )
    done
    
    if [ ! -w "$dir" ]; then
        sudo -n true 2>/dev/null || echo -e "${YELLOW}[Notice] : Permission denied for $dir. Using sudo...${RESET}"
        sudo mkdir -p "$dst"
        if [ -d "$src" ] || [ -L "$src" ]; then
            (cd "$src" && tar cf - "${tar_excludes[@]}" .) | (cd "$dst" && sudo tar xpf -)
        else
            sudo cp -af "$src" "$dst"
        fi
    else
        mkdir -p "$dst"
        if [ -d "$src" ] || [ -L "$src" ]; then
            (cd "$src" && tar cf - "${tar_excludes[@]}" .) | (cd "$dst" && tar xpf -)
        else
            cp -af "$src" "$dst"
        fi
    fi
}

# list_themes: Displays available themes in srcDir and their installation status
list_themes() {
    local themes=("$srcDir"/*)
    if [ ! -d "$srcDir" ] || [ -z "$(ls -A "$srcDir")" ]; then
        echo -e "${RED}No themes found in $srcDir/${RESET}"
        return 1
    fi
    
    local i=1
    for theme in "${themes[@]}"; do
        [[ ! -d "$theme" && ! -L "$theme" ]] && continue
        local themeName=$(basename "$theme")
        local status=""
        [[ -d "$destDir/$themeName" || -L "$destDir/$themeName" ]] && status="${GREEN}[Installed]${RESET}"
        echo -e "$i. $themeName $status"
        ((i++))
    done
}

# install_themes: Installs selected themes from srcDir to destDir
install_themes() {
    local choice="$1"
    local themes=("$srcDir"/*)
    local selected=()
    local filtered_themes=()

    for t in "${themes[@]}"; do
        [[ -d "$t" || -L "$t" ]] && filtered_themes+=("$t")
    done
    
    if [[ "$choice" == "all" ]]; then
        selected=("${filtered_themes[@]}")
    else
        local indices=$(echo "$choice" | tr ',' ' ')
        for idx in $indices; do
            if [[ "$idx" =~ ^[0-9]+$ ]] && [ "$idx" -le "${#filtered_themes[@]}" ] && [ "$idx" -gt 0 ]; then
                selected+=("${filtered_themes[$((idx-1))]}")
            fi
        done
    fi

    [[ ${#selected[@]} -eq 0 ]] && { echo -e "${RED}No valid themes selected.${RESET}"; return 1; }

    for path in "${selected[@]}"; do
        local themeName=$(basename "$path")
        local target="$destDir/$themeName"
        
        if [ -e "$target" ] || [ -L "$target" ]; then
            echo -e "${YELLOW}[Skipping] : ${ORANGE}$themeName (Already exists)${RESET}"
            continue
        fi
        
        echo -e "${BLUE}[Installing] : ${GREEN}$themeName${RESET}"
        copy_path "$path" "$target"
    done
    
    if [[ -f ".version" ]]; then
        if [ -w "$destDir" ]; then cp ".version" "$destDir/"; else sudo -n true 2>/dev/null || echo -e "${YELLOW}[Notice] : Permission denied for $destDir. Using sudo...${RESET}"; sudo cp ".version" "$destDir/"; fi
    fi
    echo -e "\n${GREEN}Operation completed.${RESET}"
}

# uninstall_matching: Removes themes from destDir that are present in srcDir
uninstall_matching() {
    local themes=("$srcDir"/*)
    local found=0
    echo -e "${YELLOW}Searching for matching themes to uninstall from $destDir...${RESET}"
    for theme in "${themes[@]}"; do
        [[ ! -d "$theme" && ! -L "$theme" ]] && continue
        local themeName=$(basename "$theme")
        local target="$destDir/$themeName"
        if [ -e "$target" ] || [ -L "$target" ]; then
            echo -e "${RED}[Uninstalling] : ${ORANGE}$themeName${RESET}"
            if [ -w "$destDir" ]; then rm -rf "$target"; else sudo -n true 2>/dev/null || echo -e "${YELLOW}[Notice] : Permission denied for $destDir. Using sudo...${RESET}"; sudo rm -rf "$target"; fi
            found=1
        fi
    done
    if [[ -f "$destDir/.version" ]]; then
        echo -e "${RED}[Removing] : .version file from $destDir${RESET}"
        if [ -w "$destDir" ]; then rm -f "$destDir/.version"; else sudo -n true 2>/dev/null || echo -e "${YELLOW}[Notice] : Permission denied for $destDir. Using sudo...${RESET}"; sudo rm -f "$destDir/.version"; fi
    fi
    [[ $found -eq 0 ]] && echo -e "${YELLOW}No matching themes found.${RESET}" || echo -e "\n${GREEN}Uninstallation completed.${RESET}"
}

sddm_switcher() {
    echo -e "${BLUE}Select Active SDDM Theme...${RESET}"
    local themes=("$destDir"/*)
    local names=()
    local i=1
    for t in "${themes[@]}"; do
        [[ -d "$t" && ! -L "$t" ]] || continue
        local name=$(basename "$t")
        [[ "$name" == "current-sddm-theme" ]] && continue
        echo "$i. $name"
        names+=("$name")
        ((i++))
    done

    if [ ${#names[@]} -eq 0 ]; then
        echo -e "${RED}No themes found in $destDir.${RESET}"
        return 1
    fi

    read -p "Choose theme index: " choice
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -le "${#names[@]}" ] && [ "$choice" -gt 0 ]; then
        local selected="${names[$((choice-1))]}"
        echo -e "${GREEN}Setting active SDDM theme to: $selected${RESET}"
        if [ -w "$destDir" ]; then
            ln -sfn "$selected" "$destDir/current-sddm-theme"
        else
            sudo ln -sfn "$selected" "$destDir/current-sddm-theme"
        fi
    else
        echo -e "${RED}Invalid selection.${RESET}"
    fi
}

lockscreen_switcher() {
    echo -e "${BLUE}Select Active Lockscreen Theme...${RESET}"
    # Include current-sddm-theme as an option
    local themes=("$destDir"/*)
    local names=()
    local i=1
    
    # Check if SDDM symlink exists
    if [ -L "$destDir/current-sddm-theme" ]; then
        echo "$i. current-sddm-theme (Active SDDM Theme)"
        names+=("current-sddm-theme")
        ((i++))
    fi

    for t in "${themes[@]}"; do
        [[ -d "$t" && ! -L "$t" ]] || continue
        local name=$(basename "$t")
        [[ "$name" == "current-sddm-theme" ]] && continue
        echo "$i. $name"
        names+=("$name")
        ((i++))
    done

    if [ ${#names[@]} -eq 0 ]; then
        echo -e "${RED}No themes found in $destDir.${RESET}"
        return 1
    fi

    read -p "Choose theme index: " choice
    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -le "${#names[@]}" ] && [ "$choice" -gt 0 ]; then
        local selected="${names[$((choice-1))]}"
        echo -e "${GREEN}Setting active lockscreen theme to: $selected${RESET}"
        mkdir -p "$lockscreenDir"
        ln -sfn "$destDir/$selected" "$lockscreenDir/current-lockscreen-theme"
    else
        echo -e "${RED}Invalid selection.${RESET}"
    fi
}

# --- Hub Integration & Discovery ---

list_raw() {
    local themes=("$srcDir"/*)
    local names=()
    for theme in "${themes[@]}"; do
        [[ ! -d "$theme" && ! -L "$theme" ]] && continue
        names+=("$(basename "$theme")")
    done
    (IFS=','; echo "${names[*]}")
}

list_info() {
    analyze > /dev/null 2>&1
    echo "###########################################################"
    echo "## COMPONENT: Themes | VERSION: ${version:-v?.?.?.?} "
    echo "## -------------------------------------------------------"
    list_themes
    echo "## -------------------------------------------------------"
    echo "## Status: Ready for Deployment"
    echo "###########################################################"
}

# menu: Interactive CLI menu
menu(){
    while true; do
        analyze
        clear
        echo "###################################"
        echo "##         ${BLUE}corechunk${RESET}/sddm-themes-plus"
        echo "##         version: $version"
        echo "##         Theme Pack Installer (v3)"
        echo "###################################"
        echo "1. Install ALL themes (Rookie)${installMsg}"
        echo "2. Selective install (Surgical)"
        echo "3. Select SDDM Theme (Pointer)"
        echo "4. Select Lockscreen Theme (Pointer)"
        echo "5. Uninstall matching themes (Cleanup)"
        echo "i. System Info / Discovery"
        echo "x. Exit"
        echo ""
        read -p "Choose option: " input
        case "$input" in
            "1") install_themes "all" ;;
            "2")
                echo -e "\nAvailable themes:"
                list_themes || { read -p "Press enter to continue..."; continue; }
                echo ""
                read -p "Enter numbers (e.g. 1 2 4) or 'all': " choices
                install_themes "$choices"
            ;;
            "3") sddm_switcher ;;
            "4") lockscreen_switcher ;;
            "5") uninstall_matching ;;
            "i"|"I") list_info ;;
            "x"|"X") break ;;
            *) echo -e "${RED}Invalid option: $input${RESET}"; sleep 1 ;;
        esac
        read -p "Press enter to continue..."
    done
}

# --- Main Execution ---

if [[ -z $1 ]]; then
    menu
    exit 0
fi

case "$1" in
    "list") list_info ;;
    "list-raw") list_raw ;;
    "rookie"|"install-all")
        echo -e "${BLUE}[Rookie Mode]${RESET} : Full silent installation..."
        install_themes "all"
    ;;
    "force")
        shift
        echo -e "${BLUE}[Force Mode]${RESET} : Silent deployment..."
        install_themes "${@:-all}"
    ;;
    "uninstall") uninstall_matching ;;
    "switcher-sddm") sddm_switcher ;;
    "switcher-lock") lockscreen_switcher ;;
    *)
        echo "Usage: $0 [rookie|install-all|force [themes...]|uninstall|list|list-raw|switcher-sddm|switcher-lock]"
        exit 1
    ;;
esac
