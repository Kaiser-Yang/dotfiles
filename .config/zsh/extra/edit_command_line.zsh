autoload -Uz edit-command-line
zle -N edit-command-line
zstyle ':zle:edit-command-line-nvim' editor nvim

edit_command_line_nvim() {
    zle edit-command-line
    if (( $+functions[zsh_disable_input_method] )); then
        zsh_disable_input_method
    fi
}
zle -N edit-command-line-nvim edit_command_line_nvim
