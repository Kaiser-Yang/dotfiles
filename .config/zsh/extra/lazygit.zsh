lazygit_widget() {
    if ! command -v lazygit &>/dev/null; then
        zle -M 'lazygit is not installed or not in PATH'
        return 1
    fi

    local config_files="$LG_CONFIG_FILE"
    if [[ -z "$config_files" ]]; then
        local config_dir
        config_dir=$(command lazygit --print-config-dir) || return
        [[ -f "$config_dir/config.yml" ]] && config_files="$config_dir/config.yml"
    fi
    local toggle_config="${ZSH_CUSTOM:-$HOME/.config/zsh}/lazygit.yml"
    config_files="${config_files:+$config_files,}$toggle_config"

    zle -I
    command lazygit --use-config-file "$config_files" </dev/tty >/dev/tty 2>&1
    zle reset-prompt
}
zle -N lazygit-widget lazygit_widget
