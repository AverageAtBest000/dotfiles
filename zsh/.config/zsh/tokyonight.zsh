# Tokyo Night (night) for the shell — matches nvim's tokyonight-night.

# fzf (from tokyonight.nvim extras; bg left transparent like nvim)
export FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS \
  --highlight-line --info=inline-right --ansi --layout=reverse --border=none \
  --color=bg+:#283457,bg:-1,gutter:-1,border:#27a1b9,fg:#c0caf5 \
  --color=header:#ff9e64,hl:#2ac3de,hl+:#2ac3de,info:#545c7e \
  --color=marker:#ff007c,pointer:#ff007c,spinner:#ff007c,prompt:#2ac3de \
  --color=query:#c0caf5:regular,scrollbar:#27a1b9,separator:#ff9e64"

# zsh-autosuggestions: tokyonight comment color
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#565f89'

# zsh-syntax-highlighting
typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[default]='fg=#c0caf5'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f7768e'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#bb9af7'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#7aa2f7'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#7aa2f7,underline'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=#7aa2f7'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#7dcfff'
ZSH_HIGHLIGHT_STYLES[function]='fg=#7aa2f7'
ZSH_HIGHLIGHT_STYLES[command]='fg=#7aa2f7'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#bb9af7,italic'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#89ddff'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=#7aa2f7'
ZSH_HIGHLIGHT_STYLES[path]='fg=#c0caf5,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=#c0caf5,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#e0af68'
ZSH_HIGHLIGHT_STYLES[history-expansion]='fg=#bb9af7'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#e0af68'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#e0af68'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=#bb9af7'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ff9e64'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ff9e64'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ff9e64'
ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]='fg=#7dcfff'
ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]='fg=#7dcfff'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#c0caf5'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#89ddff'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#565f89,italic'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#7aa2f7'
