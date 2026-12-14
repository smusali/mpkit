# mpkit: safe to source with missing optional tools.
# No native command aliases, authentication, downloads or service starts.
if (( ! $+commands[brew] )); then
    if [[ "$(uname -m)" == arm64 && -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi
if (( $+commands[brew] )); then
    _mpkit_prefix=$(brew --prefix)
    if [[ -n $_mpkit_prefix ]]; then
        for _mpkit_dir in "$_mpkit_prefix/share/google-cloud-sdk/bin" "$_mpkit_prefix/opt/libpq/bin"; do
            if [[ -d $_mpkit_dir && ":$PATH:" != *":$_mpkit_dir:"* ]]; then
                export PATH="$_mpkit_dir:$PATH"
            fi
        done
    fi
    unset _mpkit_prefix _mpkit_dir
fi
_mpkit_dir="${KREW_ROOT:-$HOME/.krew}/bin"
if [[ -d $_mpkit_dir && ":$PATH:" != *":$_mpkit_dir:"* ]]; then
    export PATH="$_mpkit_dir:$PATH"
fi
unset _mpkit_dir
# Guard against repeatedly installing hooks in the same shell.
if [[ -z ${_MPKIT_HOOKS_LOADED:-} ]]; then
    _MPKIT_HOOKS_LOADED=1
    if (( $+commands[zoxide] )); then eval "$(zoxide init zsh)"; fi
    if (( $+commands[direnv] )); then eval "$(direnv hook zsh)"; fi
    if (( $+commands[fzf] )); then
        if _mpkit_fzf=$(fzf --zsh 2>/dev/null); then eval "$_mpkit_fzf"; fi
        unset _mpkit_fzf
    fi
    if (( $+commands[mise] )); then eval "$(mise activate zsh)"; fi
fi
if (( $+commands[bat] )); then alias bcat='bat --paging=never'; fi
if (( $+commands[eza] )); then
    alias ll='eza -lah --git'
    alias lt='eza --tree --level=2'
fi
if (( $+commands[kubectl] )); then
    alias k='kubectl'
    alias kg='kubectl get'
    alias kd='kubectl describe'
    alias kl='kubectl logs'
    alias kgp='kubectl get pods'
    alias kgn='kubectl get nodes'
    alias kgs='kubectl get services'
    alias kgd='kubectl get deployments'
    alias kctx='kubectl config current-context'
fi
if (( $+commands[terraform] )); then alias tf='terraform'; fi
if (( $+commands[pulumi] )); then alias p='pulumi'; fi
if (( $+commands[docker] )); then alias dc='docker compose'; fi
