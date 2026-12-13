# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export PATH="$HOME/.local/bin:$PATH"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="bira"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change the frequency the auto-updater is run (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line to set how old an update must be before it's applied, manually or via the auto-updater (in days).
# zstyle ':omz:update' cooldown 10

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  docker
  dotnet
  git
  kubectl
  opentofu
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='hx'
# fi

# ---------------------------------------------------------------------------
# Editor, and broot as a standalone file browser
#
# nvim (LazyVim, config/nvim) is the editor and owns its own file tree; the
# zellij layouts start it directly. broot is no longer part of the layouts and
# is kept for browsing from a plain shell, where its stock Enter opens a text
# file in $EDITOR and anything else with xdg-open.
#
# EDITOR is set here rather than in the block above so it reads as one with
# the editor choice. Re-enabling the SSH conditional above means moving these
# two lines below it, or the conditional will have no effect.
#
# br() is broot's own recommended shell integration, not our own script: `cd`
# run inside broot has no effect on this shell, so broot writes the command
# it wants run (usually a cd to wherever you quit) to a temp file, and this
# function evals it after broot exits. That's what makes quitting broot leave
# the shell in the last directory, the way quitting nnn used to.
# ---------------------------------------------------------------------------
export EDITOR=nvim
export VISUAL=$EDITOR

br() {
    local cmd cmd_file
    cmd_file=$(mktemp)
    if broot --outcmd "$cmd_file" "$@"; then
        cmd=$(<"$cmd_file")
        command rm -f "$cmd_file"
        eval "$cmd"
    else
        local code=$?
        command rm -f "$cmd_file"
        return "$code"
    fi
}

# ---------------------------------------------------------------------------
# The "ide" zellij layouts (config/zellij/layouts/ide.kdl, ide-<language>.kdl)
#
# Its nvim pane sets no cwd of its own, so on a fresh session
# it falls back to zellij's own default, which is $HOME rather than the
# directory this was run from (confirmed by inspecting a running session's
# `zellij action dump-layout`: an unset session cwd resolves to $HOME, not
# the invoking shell's $PWD). `options --default-cwd` overrides that for
# this invocation only, so the panes start where you actually are, and nvim's
# file tree opens on that directory.
#
# An optional first argument names a language, selecting the ide-<language>
# layout (e.g. `ide dotnet` -> ide-dotnet.kdl) instead of the plain one.
# ---------------------------------------------------------------------------
ide() {
    local layout="ide"
    if [ -n "$1" ]; then
        layout="ide-$1"
    fi
    zellij --layout "$layout" options --default-cwd "$PWD"
}

# ---------------------------------------------------------------------------
# Shift+Enter continues the command on a new line
#
# kitty sends Shift+Enter as Alt+Enter (see config/kitty/kitty.conf). This
# ends the line with " \" and keeps editing the same buffer, so the result
# runs as one command and every line stays editable before it does. zsh's
# own default for this key inserts a bare newline, which runs as two.
# ---------------------------------------------------------------------------
_continue-line() {
    [[ $LBUFFER == *' ' ]] || LBUFFER+=' '
    LBUFFER+=$'\\\n'
}
zle -N _continue-line
bindkey '^[^M' _continue-line

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
