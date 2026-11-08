autoload -Uz edit-command-line
zle -N edit-command-line
zstyle ':zle:edit-command-line-nvim' editor nvim

edit_command_line_nvim() {
    zle edit-command-line
}
zle -N edit-command-line-nvim edit_command_line_nvim
