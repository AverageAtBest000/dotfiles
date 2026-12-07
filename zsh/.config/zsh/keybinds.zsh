# Editor-style keybinds for zsh (emacs mode base). Sequences match kitty.

# Words stop at / . - _ = etc., so Ctrl+Backspace on a path removes one segment.
WORDCHARS='*?[]~&;!#$%^(){}<>'

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search edit-command-line
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

# Delete words
bindkey '^H'      backward-kill-word        # Ctrl+Backspace
bindkey '^[^?'    backward-kill-word        # Alt+Backspace
bindkey '^[[3;5~' kill-word                 # Ctrl+Delete
bindkey '^[[3;3~' kill-word                 # Alt+Delete
bindkey '^[[3~'   delete-char               # Delete

# Move by word
bindkey '^[[1;5D' backward-word             # Ctrl+Left
bindkey '^[[1;5C' forward-word              # Ctrl+Right
bindkey '^[[1;3D' backward-word             # Alt+Left
bindkey '^[[1;3C' forward-word              # Alt+Right

# Line start/end
bindkey '^[[H'  beginning-of-line           # Home
bindkey '^[[F'  end-of-line                 # End
bindkey '^[[1~' beginning-of-line
bindkey '^[[4~' end-of-line

# History: Up/Down search for commands starting with what's already typed
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Misc
bindkey '^[[Z'  reverse-menu-complete       # Shift+Tab: previous completion
bindkey '^Z'    undo                        # Ctrl+Z: undo last edit
bindkey '^X^E'  edit-command-line           # Ctrl+X Ctrl+E: edit command in $EDITOR
bindkey '^U'    backward-kill-line          # Ctrl+U: delete to start of line
bindkey ' '     magic-space                 # expand !! etc. on space
