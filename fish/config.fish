set -g fish_greeting

set -gx EDITOR nvim
set -gx VISUAL nvim

if status is-login
    and test (tty) = /dev/tty1
    ~/.config/sway/sway-run.sh
end

if status is-interactive
    type -q fzf; and fzf --fish | source

    alias n nvim
    alias vi nvim
    alias vim nvim
    alias t tmux
    alias ta 'tmux attach'
    alias tk 'tmux kill-server'
    alias tl 'tmux ls'
    alias gc 'git clone'
    alias ga 'git add .'
    alias gcm 'git commit -m'
    alias gp 'git push -u origin main'
    alias gs 'git status'
    alias cd.. 'cd ..'
    alias ll 'ls -Alh --color=never'
    alias la 'ls -Alh --color=never'
    alias ls 'lsd --group-dirs first'
    alias s 'yay -Ss'
    alias i 'yay -S'
    alias u 'yay -Syu'
    alias gpp 'g++ -o o'
    alias py python3
    alias y yazi
    alias lg lazygit
    alias dev 'cd ~/Downloads/things/programming'
    alias sudo doas
end
