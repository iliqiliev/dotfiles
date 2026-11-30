# `./conf.d` is loaded first.

# Add directories to `PATH`.
fish_add_path --global \
    $HOME/.local/share/mise/shims \
    $HOME/.local/bin \
    /var/lib/flatpak/exports/bin

# Source configs only for interactive sessions.
if not status is-interactive
    return
end

fzf --fish | source
starship init fish | source
zoxide init fish | source
