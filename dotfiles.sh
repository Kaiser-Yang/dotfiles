#!/bin/bash

REPO_ROOT=$(pwd)
DIRS=(
    # nvim related configurations
    ".config/nvim"

    # tmux related configurations
    ".tmux.conf"
    "tmux_title.sh"
    ".config/tmux"

    # zsh related configurations
    ".zshrc"
    ".config/zsh"
    ".p10k.zsh"

    # lazygit related configurations
    ".config/lazygit"

    # git configuration
    ".gitconfig"

    # karabiner configuration
    ".config/karabiner/karabiner.json"

    # input method related configurations
    ".local/share/fcitx5/rime"
    ".local/share/fcitx5/themes"
    ".config/fcitx5/conf/classicui.conf"

    # terminal
    ".config/wezterm"

    # xremap
    ".config/xremap"
    ".config/autostart/xremap.desktop"

    # font configuration
    ".config/fontconfig/fonts_arch.conf"
)
# The reason why we use both `REQUIRED_EXECUTABLES` and `INSTALLATION_COMMANDS`
# is to control the sequence of installation commands.
REQUIRED_EXECUTABLES=(
    "curl"
    "make"
    "unzip"
    "wget"
    "tar"
    "git"
    "lazygit"
    "nvim"
    "tmux"
    "zsh"
    "zoxide"
    "tree-sitter"
    "rg"
    "wn"
    "delta"
    "fzf"
    "go"
    "goimports"
    "tree-sitter"
    "gopls"
    "pyright"
    "thrift-ls"
    "vscode-json-language-server"
)
declare -A INSTALLATION_COMMANDS
INSTALLATION_COMMANDS+=(
    [goimports]="go install golang.org/x/tools/cmd/goimports@latest"
    [gopls]="go install golang.org/x/tools/gopls@latest"
    ["thrift-ls"]="go install github.com/joyme123/thrift-ls@latest"
)
COMMANDS_AFTER_INSTALLATION=()

SUDO=$(command -v sudo)
# Arch linux related configurations
if grep -qi '^ID=arch' /etc/os-release &>/dev/null; then
    if [ -n "$DISPLAY" ]; then
        REQUIRED_EXECUTABLES+=(
            "fcitx5-im"
            "fcitx5-rime"
            "wezterm"
            "adobe-source-han-sans-cn-fonts"
            "adobe-source-han-serif-cn-fonts"
            "noto-fonts-cjk"
            "wqy-microhei"
            "wqy-microhei-lite"
            "wqy-bitmapfont"
            "wqy-zenhei"
            "ttf-arphic-ukai"
            "ttf-arphic-uming"
            "ttf-jetbrains-mono-nerd"
        )
        if [[ "$XDG_CURRENT_DESKTOP" == 'KDE' ]]; then
            REQUIRED_EXECUTABLES+=("xremap")
        fi
        if [[ "$XDG_SESSION_TYPE" == "wayland" ]]; then
            REQUIRED_EXECUTABLES+=("wl-paste")
        elif [[ "$XDG_SESSION_TYPE" == "x11" ]]; then
            REQUIRED_EXECUTABLES+=("xclip")
        fi
    fi
    REQUIRED_EXECUTABLES+=("yay")
    INSTALLATION_COMMANDS+=(
        [curl]="$SUDO pacman -Sy --noconfirm curl"
        [make]="$SUDO pacman -Sy --noconfirm make"
        [unzip]="$SUDO pacman -Sy --noconfirm unzip"
        [wget]="$SUDO pacman -Sy --noconfirm wget"
        [tar]="$SUDO pacman -Sy --noconfirm tar"
        [git]="$SUDO pacman -Sy --noconfirm git"
        [lazygit]="$SUDO pacman -Sy --noconfirm lazygit"
        [nvim]="$SUDO pacman -Sy --noconfirm neovim"
        [tmux]="$SUDO pacman -Sy --noconfirm tmux"
        [zsh]="$SUDO pacman -Sy --noconfirm zsh"
        [zoxide]="$SUDO pacman -Sy --noconfirm zoxide"
        [rg]="$SUDO pacman -Sy --noconfirm ripgrep"
        [yay]="$SUDO pacman -Sy --noconfirm base-devel && install_yay"
        [wn]="yay -Sy --noconfirm wordnet-common"
        [rime_ls]="yay -Sy --noconfirm rime-ls"
        ["fcitx5-im"]="$SUDO pacman -Sy --noconfirm fcitx5-im"
        ["fcitx5-rime"]="$SUDO pacman -Sy --noconfirm fcitx5-rime"
        [wezterm]="$SUDO pacman -Sy --noconfirm wezterm"
        ["wl-paste"]="$SUDO pacman -Sy --noconfirm wl-clipboard"
        [xclip]="$SUDO pacman -Sy --noconfirm xclip"
        [delta]="$SUDO pacman -Sy --noconfirm git-delta"
        [fzf]="$SUDO pacman -Sy --noconfirm fzf"
        [fd]="$SUDO pacman -Sy --noconfirm fd"
        ["bash-language-server"]="$SUDO pacman -Sy --noconfirm bash-language-server"
        ["vscode-json-language-server"]="$SUDO pacman -Sy --noconfirm vscode-json-languageserver"
        [shfmt]="$SUDO pacman -Sy --noconfirm shfmt"
        [xremap]="yay -Sy --noconfirm xremap-kde-bin"
        [go]="$SUDO pacman -Sy --noconfirm go"
        ["adobe-source-han-sans-cn-fonts"]="$SUDO pacman -Sy --noconfirm adobe-source-han-sans-cn-fonts && refresh_fonts_cache"
        ["adobe-source-han-serif-cn-fonts"]="$SUDO pacman -Sy --noconfirm adobe-source-han-serif-cn-fonts && refresh_fonts_cache"
        ["noto-fonts-cjk"]="$SUDO pacman -Sy --noconfirm noto-fonts-cjk && refresh_fonts_cache"
        ["wqy-microhei"]="$SUDO pacman -Sy --noconfirm wqy-microhei && refresh_fonts_cache"
        ["wqy-microhei-lite"]="$SUDO pacman -Sy --noconfirm wqy-microhei-lite && refresh_fonts_cache"
        ["wqy-bitmapfont"]="$SUDO pacman -Sy --noconfirm wqy-bitmapfont && refresh_fonts_cache"
        ["wqy-zenhei"]="$SUDO pacman -Sy --noconfirm wqy-zenhei && refresh_fonts_cache"
        ["ttf-arphic-ukai"]="$SUDO pacman -Sy --noconfirm ttf-arphic-ukai && refresh_fonts_cache"
        ["ttf-arphic-uming"]="$SUDO pacman -Sy --noconfirm ttf-arphic-uming && refresh_fonts_cache"
        ["ttf-jetbrains-mono-nerd"]="$SUDO pacman -Sy --noconfirm ttf-jetbrains-mono-nerd && refresh_fonts_cache"
        ["tree-sitter"]="$SUDO pacman -Sy --noconfirm tree-sitter-cli"
        [pyright]="$SUDO pacman -Sy --noconfirm pyright"
    )
# macOS related configurations
elif [[ "$(uname)" == "Darwin" ]]; then
    COMMANDS_AFTER_INSTALLATION+=(
        "defaults write -g ApplePressAndHoldEnabled -bool false"
        "defaults write com.apple.dock autohide-delay 0"
        "defaults write com.apple.dock autohide -bool true"
    )
    REQUIRED_EXECUTABLES=(
        "brew"
        "_update_package_list"
        "${REQUIRED_EXECUTABLES[@]}"
        "wezterm"
        "squirrel"
        "font-jetbrains-mono-nerd-font"
    )
    INSTALLATION_COMMANDS+=(
        [brew]="install_brew"
        [_update_package_list]="brew update"
        [curl]="brew install curl"
        [unzip]="brew install unzip"
        [wget]="brew install wget"
        [tar]="brew install gnu-tar"
        [git]="brew install git"
        [lazygit]="brew install lazygit"
        [nvim]="brew install neovim"
        [tmux]="brew install tmux"
        [zsh]="brew install zsh"
        [zoxide]="brew install zoxide"
        [rg]="brew install ripgrep"
        [rime_ls]="brew install librime && install_rime_ls"
        [wn]="brew install wordnet"
        [wezterm]="brew install --cask wezterm"
        [squirrel]="brew install --cask squirrel"
        [pngpaste]="brew install pngpaste"
        [delta]="brew install git-delta"
        ["command-not-found-init"]="brew install command-not-found-init"
        [go]="brew install go"
        ["font-jetbrains-mono-nerd-font"]="brew install --cask font-jetbrains-mono-nerd-font"
        ["tree-sitter"]="brew install tree-sitter-cli"
        [pyright]="brew install pyright"
        ["vscode-json-language-server"]="brew install vscode-langservers-extracted"
    )
fi

install_yay() {
    git clone https://aur.archlinux.org/yay.git &&
        cd yay &&
        makepkg -si &&
        cd .. && rm -rf yay
}
# This will check if a command or package is installed.
# Usage: is_installed <expected_executable> <package_manager> <package_name>
# Returns:
#     0  if installed
#     1  if not installed
is_installed() {
    local expected_executable="$1"
    if command -v "$expected_executable" &>/dev/null; then
        log_verbose "Command '$expected_executable' is installed."
        return 0
    elif [[ -z "$2" || -z "$3" ]]; then
        log_verbose "Package manager or package name is not provided."
        log_verbose "Command '$expected_executable' is not installed"
        return 1
    fi
    local package_manager="$2"
    local package_name="$3"
    if [[ "$package_manager" == "pacman" || "$package_manager" == 'yay' ]]; then
        if "$package_manager" -Q "$package_name" &>/dev/null ||
            "$package_manager" -Qg "$package_name" &>/dev/null; then
            log_verbose "Command '$expected_executable' is installed."
            return 0
        else
            log_verbose "Package '$package_name' is not installed."
            return 1
        fi
    elif [[ "$package_manager" == "brew" ]]; then
        if { "$package_manager" list --formula 2>/dev/null | grep -Fxq -- "$package_name"; } ||
            { "$package_manager" list --cask 2>/dev/null | grep -Fxq -- "$package_name"; }; then
            log_verbose "Package '$package_name' is installed."
        else
            log_verbose "Package '$package_name' is not installed."
            return 1
        fi
    else
        log_verbose "Unsupported package manager: $package_manager"
        return 1
    fi
}

# Usage: check_and_install_package <expected_executable> <installation_command>
# Note: the last argument is the package name, and you can only install one package at a time.
check_and_install_package() {
    local expected_executable="$1"
    local installation_command="${*:2}"
    cmd_array=($installation_command)
    local package_manager="${cmd_array[0]}"
    [[ "$package_manager" == "$SUDO" ]] && package_manager="${cmd_array[1]}"
    local package_name="${cmd_array[-1]}"
    is_installed "$expected_executable" "$package_manager" "$package_name"
    local res=$?
    if [ "$res" -eq 1 ]; then
        log_verbose "Installing '$expected_executable' ..."
        log_verbose "Installation command: $installation_command"
        if ! eval "$installation_command"; then
            log_error "Failed to install '$expected_executable'. " \
                "Please check the installation command."
            return 1
        fi
        log_verbose "'$expected_executable' installed successfully."
        return 0
    fi
}

# Destination path for symbolic links
get_destination() {
    local file="$1"
    if [[ "$(uname)" == "Darwin" ]]; then
        if [[ "$file" == ".local/share/fcitx5/rime" ]]; then
            echo "$HOME/Library/Rime"
        elif [[ "$file" == ".config/lazygit" ]]; then
            echo "$HOME/Library/Application Support/lazygit"
        else
            echo "$HOME/$file"
        fi
    elif [[ "$file" == ".config/fontconfig"* ]]; then
        echo "$HOME/.config/fontconfig/fonts.conf"
    else
        echo "$HOME/$file"
    fi
}

log() {
    echo "INFO: $*" >&2
}

log_error() {
    echo "ERROR: $*" >&2
}

log_verbose() {
    if [ "$VERBOSE" = true ]; then
        echo "VERBOSE: $*" >&2
    fi
}

usage() {
    cat <<EOF
Usage: $0 [OPTION]
  -c, --create     Create symbolic links (backup originals)
  -i, --install    Install required packages
  -r, --restore    Restore original files from backup
  -s, --change     Change default shell to zsh
  -v, --verbose    Enable verbose output
  -h, --help       Show this help message
EOF
}

check_options() {
    if [[ "$RESTORE" == false && "$CREATE_LINKS" == false &&
        "$INSTALL_PACKAGES" == false && "$CHANGE_SHELL" == false ]]; then
        log_error "No valid option provided. Please use -c, -i, -s, or -r."
        usage
        return 1
    fi
    if [[ "$RESTORE" == true && "$CREATE_LINKS" == true ]]; then
        log_error "Cannot use both -c and -r options at the same time."
        usage
        return 1
    fi
}

init_options() {
    RESTORE=false
    VERBOSE=false
    INSTALL_PACKAGES=false
    CREATE_LINKS=false
    CHANGE_SHELL=false
    while [[ $# -gt 0 ]]; do
        case "$1" in
        --restore)
            RESTORE=true
            shift
            ;;
        --help)
            usage
            return 1
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --install)
            INSTALL_PACKAGES=true
            shift
            ;;
        --create)
            CREATE_LINKS=true
            shift
            ;;
        --change)
            CHANGE_SHELL=true
            shift
            ;;
        -*)
            short_opts="${1:1}"
            for ((i = 0; i < ${#short_opts}; i++)); do
                case "${short_opts:$i:1}" in
                r) RESTORE=true ;;
                h)
                    usage
                    return 1
                    ;;
                v) VERBOSE=true ;;
                i) INSTALL_PACKAGES=true ;;
                c) CREATE_LINKS=true ;;
                s) CHANGE_SHELL=true ;;
                *)
                    log_error "Unknown option: -${short_opts:$i:1}"
                    usage
                    return 1
                    ;;
                esac
            done
            shift
            ;;
        *)
            log_error "Unknown option: $1"
            usage
            return 1
            ;;
        esac
    done
    check_options
    return $?
}

install_brew() {
    if ! command -v brew &>/dev/null; then
        log_verbose "Installing Home brew..."
        if ! bash -c "$(curl -fsSL \
            https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; then
            local error_code=$?
            log_error "Failed to install Home brew. " \
                "Please check your internet connection or the installation script."
            return $error_code
        fi
        log_verbose "Home brew installed successfully."
    else
        log_verbose "Home brew is already installed."
    fi
}

install_rime_ls() {
    if command -v rime_ls &>/dev/null; then
        log_verbose "rime_ls is already installed."
        return 0
    fi
    log_verbose "Installing rime_ls..."
    if ! command -v wget &>/dev/null; then
        log_error "wget is not installed. Please install wget first."
        return 1
    fi
    if ! command -v tar &>/dev/null; then
        log_error "tar is not installed. Please install tar first."
        return 1
    fi
    local RIME_LS_RELEASE_URL="https://github.com/wlh320/rime-ls/releases"
    local RIME_LS_TAG="v0.4.3"
    local RIME_LS_PACKAGE_NAME=""
    local RIME_LS_TARGET=""
    if [[ "$(uname -s)" == "Linux" ]]; then
        if [[ "$(uname -m)" == "x86_64" ]]; then
            RIME_LS_PACKAGE_NAME=rime-ls-$RIME_LS_TAG-x86_64-unknown-linux-gnu.tar.gz
            RIME_LS_TARGET="rime-ls.tar.gz"
        else
            log_error "Unsupported architecture: $(uname -m). Only x86_64 is supported."
            return 1
        fi
    elif [[ "$(uname -s)" == "Darwin" ]]; then
        RIME_LS_PACKAGE_NAME=rime-ls-$RIME_LS_TAG-universal2-apple-darwin.tar.bz2
        RIME_LS_TARGET="rime-ls.tar.bz2"
    else
        log_error "Unsupported operating system: $(uname -s)."
        return 1
    fi
    local RIME_LS_TARGET_EXTENSION="${RIME_LS_TARGET##*.}"
    local RIME_LS_URL="$RIME_LS_RELEASE_URL/download/$RIME_LS_TAG/$RIME_LS_PACKAGE_NAME"
    log_verbose "Downloading rime_ls from $RIME_LS_URL..."
    wget -O $RIME_LS_PACKAGE_NAME $RIME_LS_URL || {
        log_error "Failed to download rime_ls from $RIME_LS_URL. " \
            "Please check your internet connection or the URL."
        return 1
    }
    log_verbose "Downloaded rime_ls package: $RIME_LS_PACKAGE_NAME"
    log_verbose "Extracting rime_ls package..."
    if [[ "$RIME_LS_TARGET_EXTENSION" == "gz" ]]; then
        tar -xzf $RIME_LS_PACKAGE_NAME || {
            log_error "Failed to extract rime_ls package. " \
                "Please check the package integrity or the extraction command."
            return 1
        }
    elif [[ "$RIME_LS_TARGET_EXTENSION" == "bz2" ]]; then
        tar -xjf $RIME_LS_PACKAGE_NAME || {
            log_error "Failed to extract rime_ls package. " \
                "Please check the package integrity or the extraction command."
            return 1
        }
    else
        log_error "Unknown package format: $RIME_LS_TARGET. " \
            "Please check the RIME_LS_PACKAGE_NAME variable."
        return 1
    fi
    log_verbose "Extracted rime_ls package successfully."
    if ! eval "$SUDO cp rime_ls /usr/local/bin/ && rm -rf $RIME_LS_TARGET rime_ls"; then
        log_error "Failed to install rime_ls. Please check the installation script."
        return 1
    fi
}

init_xremap() {
    $SUDO usermod -aG input "$USER"
    local uinput_rule='KERNEL=="uinput", GROUP="input", TAG+="uaccess", MODE:="0660", OPTIONS+="static_node=uinput"'
    local uinput_file="/etc/udev/rules.d/99-input.rules"
    if ! grep -Fxq "$uinput_rule" "$uinput_file" 2>/dev/null; then
        echo "$uinput_rule" | $SUDO tee -a "$uinput_file" >/dev/null
        log "Added uinput rule to $uinput_file"
    else
        log "uinput rule already exists in $uinput_file"
    fi

    if [ ! -e /dev/uinput ]; then
        local module_conf="/etc/modules-load.d/uinput.conf"
        if ! grep -Fxq "uinput" "$module_conf" 2>/dev/null; then
            echo "uinput" | $SUDO tee -a "$module_conf" >/dev/null
            log "uinput added to $module_conf, you may need to reboot your machine"
        else
            log "uinput already in $module_conf"
        fi
    else
        log "/dev/uinput already exists, skipping module config"
    fi

    local event_rule='KERNEL=="event*", NAME="input/%k", MODE="660", GROUP="input"'
    local event_file="/etc/udev/rules.d/input.rules"
    if ! grep -Fxq "$event_rule" "$event_file" 2>/dev/null; then
        echo "$event_rule" | $SUDO tee -a "$event_file" >/dev/null
        log "Added input event rule to $event_file"
    else
        log "input event rule already exists in $event_file"
    fi
}

install_packages() {
    log "Start to install required packages."
    for executable in "${REQUIRED_EXECUTABLES[@]}"; do
        local cmd=${INSTALLATION_COMMANDS[$executable]}
        if ! check_and_install_package "$executable" "$cmd"; then
            log_error "Failed to run cehck_and_install_package for $executable, with cmd:" \
                "$cmd" \
                "Please check the command and your system configuration."
            return 1
        fi
        if [[ "$executable" == "xremap" ]]; then
            COMMANDS_AFTER_INSTALLATION+=(init_xremap)
        fi
        log_verbose "Command executed successfully: $cmd"
    done
    for cmd in "${COMMANDS_AFTER_INSTALLATION[@]}"; do
        log_verbose "Executing command after installation: $cmd"
        if ! eval "$cmd"; then
            log_error "Failed to execute command after installation: $cmd" \
                "Please check the command and your system configuration."
            return 1
        fi
        log_verbose "Command executed successfully: $cmd"
    done
    log "Packages installed successfully."
}

back_up_and_link() {
    local src="$1"
    local dst="$2"
    local sudo_cmd
    local dst_dir
    dst_dir=$(dirname "$dst")
    if [[ "$dst" == "/etc"* || "$src" == "/etc"* ]]; then
        sudo_cmd="$SUDO"
    fi
    if [ ! -e "$src" ]; then
        log_error "Source file $src does not exist. Please check the file path."
        return 1
    fi
    if [ -e "$dst" ]; then
        if [ "$(readlink -f "$dst")" = "$(realpath "$src")" ]; then
            log_verbose "Skipping same file $src <--> $dst."
            return 0
        fi
        # Back up existing $dest to $dest.bak
        log_verbose "Backing up existing $dst to $dst.bak."
        if ! eval "$sudo_cmd mv $dst $dst.bak"; then
            log_error "Failed to back up $dst. Please check the file path."
            return 1
        fi
        log_verbose "Backup of $dst created as $dst.bak."
    elif [ ! -d "$dst_dir" ]; then
        # Create parent directories if they do not exist
        eval "$sudo_cmd mkdir -p $dst_dir" || {
            log_error "Failed to create parent directories for $dst. Please check the path."
            return 1
        }
        log_verbose "No existing file at $dst, no backup needed."
    fi
    # Create a symbolic link: $dst --> $src
    if ! eval "$sudo_cmd ln -s '$src' '$dst'"; then
        log_error "Failed to create symbolic link from $src to $dst. Please check the file path."
        return 1
    fi
    log "Linking: $dst -> $src"
}

restore_one_file() {
    local src="$1"
    local dst="$2"
    local sudo_cmd
    if [[ "$dst" == "/etc"* || "$src" == "/etc"* ]]; then
        sudo_cmd="$SUDO"
    fi
    if [ "$(readlink -f "$dst")" = "$(realpath "$src")" ]; then
        log_verbose "Removing existing $dst before restoring from backup."
        eval "$sudo_cmd rm -f $dst" || {
            log_error "Failed to remove existing $dst. Please check the file path."
            return 1
        }
        log_verbose "Removed existing $dst."
    elif [ -e "$dst" ]; then
        log_error "Cannot restore $dst because it is not a symbolic link to $src."
        return 1
    fi
    if [ ! -e "$dst.bak" ]; then
        log_verbose "No backup found for $dst, so skipping"
        return 0
    fi
    log_verbose "Restoring $dst from backup $dst.bak."
    eval "$sudo_cmd mv '$dst.bak' '$dst'" || {
        log_error "Failed to restore $dst from backup. Please check the file path."
        return 1
    }
    log_verbose "Restored $dst from backup successfully."
}

update_submodules() {
    if [ ! -f .gitmodules ]; then
        return 0
    fi

    local submodule_keys config_status=0
    submodule_keys=$(git config --file .gitmodules --name-only \
        --get-regexp '^submodule\..*\.path$') || config_status=$?
    if [ "$config_status" -eq 1 ]; then
        return 0
    elif [ "$config_status" -ne 0 ]; then
        log_error "Failed to read .gitmodules. Please check its configuration."
        return 1
    fi

    local submodule_key submodule_name submodule_path url
    while IFS= read -r submodule_key; do
        submodule_name="${submodule_key#submodule.}"
        submodule_name="${submodule_name%.path}"
        if ! submodule_path=$(git config --file .gitmodules --get "$submodule_key") ||
            ! url=$(git config --file .gitmodules --get "submodule.$submodule_name.url"); then
            log_error "Failed to read path or url for submodule $submodule_name."
            return 1
        fi
        if [[ "$url" =~ ^git@ || "$url" =~ ^ssh:// ]]; then
            log "Skipping submodule $submodule_name with ssh url: $url"
            continue
        fi
        if ! git submodule update --init -- "$submodule_path"; then
            log_error "Failed to update submodule $submodule_name at $submodule_path. Please check your git configuration."
            return 1
        fi
        if [ -f "$submodule_path/.gitmodules" ]; then
            if ! (cd -- "$submodule_path" && update_submodules); then
                log_error "Failed to update nested submodules in $submodule_path. Please check your git configuration."
                return 1
            fi
        fi
    done <<< "$submodule_keys"
}

find_files() {
    # check if the files array is already initialized
    if declare -p files &>/dev/null; then
        log_verbose "Files array is already initialized."
        return 0
    fi

    log_verbose "Start to update git submodules."
    update_submodules || exit $?
    log_verbose "Git submodules updated successfully."

    log_verbose "Start to find files in directories."
    files=()
    for dir_or_file in "${DIRS[@]}"; do
        if [[ -d "$dir_or_file" ]]; then
            files+=("$dir_or_file")
            log_verbose "Found the directory: $dir_or_file"
        elif [ -f "$dir_or_file" ]; then
            files+=("$dir_or_file")
            log_verbose "Found the file: $dir_or_file"
        else
            log_error "Directory or file $dir_or_file does not exist."
            return 1
        fi
    done
    log_verbose "Total ${#files[@]} files or directories found."
}

restore_or_create() {
    find_files || return $?
    if [ "$1" = "restore" ]; then
        log "Start to restore original files from backup."
    elif [ "$1" = "create" ]; then
        log "Start to creat symbolic links."
    else
        log_error "Invalid operation: $1. Use 'restore' or 'create'."
        return 1
    fi
    for file in "${files[@]}"; do
        if [ -e "$file" ]; then
            local dst
            dst=$(get_destination "$file")
            if [ "$1" = "restore" ]; then
                restore_one_file "$REPO_ROOT/$file" "$dst" || return $?
            elif [ "$1" = "create" ]; then
                back_up_and_link "$REPO_ROOT/$file" "$dst" || return $?
            fi
        else
            log_error "File $file does not exist."
            return 1
        fi
    done
    if [ "$1" = "restore" ]; then
        log "All original files restored successfully."
    elif [ "$1" = "create" ]; then
        log "All symbolic links created successfully."
    fi
}

change_shell_to_zsh() {
    log "Start to change default shell to zsh."
    if [[ -z "$SHELL" || "$(basename "$SHELL")" != "zsh" ]]; then
        log_verbose "Changing default shell to zsh."
        if ! command -v zsh &>/dev/null; then
            log_error "zsh is not installed. Please install zsh first."
            return 1
        fi
        if ! grep -q "$(command -v zsh)" /etc/shells; then
            log_verbose "Adding zsh to /etc/shells."
            eval "command -v zsh | $SUDO tee -a /etc/shells > /dev/null" || {
                log_error "Failed to add zsh to /etc/shells. Please check your permissions."
                return 1
            }
            log_verbose "zsh added to /etc/shells successfully."
        else
            log_verbose "zsh is already in /etc/shells."
        fi
        if ! chsh -s "$(command -v zsh)"; then
            log_error "Failed to change default shell to zsh. " \
                "Please check your system configuration."
            return 1
        fi
        log_verbose "Default shell changed to zsh successfully."
    else
        log_verbose "Default shell is already zsh."
    fi
    log "Default shell changed to zsh successfully."
}

create() {
    restore_or_create create || return $?
}

restore() {
    restore_or_create restore || return $?
}

refresh_fonts_cache() {
    if [[ "$(uname)" == "Linux" ]]; then
        fc-cache -f &>/dev/null || {
            log_error "Failed to update font cache. Please check your fonts installation."
            return 1
        }
    fi
}

main() {
    init_options "$@" || return $?
    if [ "$CREATE_LINKS" = true ]; then
        create || return $?
    else
        log_verbose "Skipping symbolic link creation."
    fi
    if [ "$RESTORE" = true ]; then
        restore || return $?
    else
        log_verbose "Skipping restoration of original files."
    fi
    if [ "$INSTALL_PACKAGES" = true ]; then
        install_packages || return $?
    else
        log_verbose "Skipping package installation."
    fi
    if [ "$CHANGE_SHELL" = true ]; then
        change_shell_to_zsh || return $?
    else
        log_verbose "Skipping changing default shell to zsh."
    fi
}

main "$@" || exit $?
