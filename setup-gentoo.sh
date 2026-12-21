
#!/usr/bin/env fish

if test (id -u) -eq 0
    echo "Run as a regular user, not root."
    exit 1
end

function step
    echo
    echo "==> $argv"
end

function need
    $argv
    or begin
        echo "FAILED: $argv"
        exit 1
    end
end

function pm
    doas emerge --ask --update --newuse $argv
end

step "Checking global USE flags"

set -l use_flags (portageq envvar USE | string split ' ')

for flag in elogind wayland vulkan pulseaudio
    if not contains -- $flag $use_flags
        echo "WARNING: Global USE does not contain '$flag'. Check make.conf."
    end
end

if contains -- systemd $use_flags
    echo "WARNING: systemd is enabled. Consider -systemd."
end

step "Configuring Portage"

need doas mkdir -p \
    /etc/portage/package.use \
    /etc/portage/package.accept_keywords \
    /etc/portage/repos.conf

set -l use_file /etc/portage/package.use/dotfiles
set -l keywords_file /etc/portage/package.accept_keywords/dotfiles

if test -f $use_file
    need doas cp $use_file "$use_file.bak"
end

if test -f $keywords_file
    need doas cp $keywords_file "$keywords_file.bak"
end

printf '%s\n' \
    'gui-wm/sway tray X elogind' \
    'x11-terms/kitty wayland' \
    'x11-misc/rofi wayland' \
    'gui-apps/waybar pipewire' \
    'gui-libs/xdg-desktop-portal-wlr elogind' \
    'media-video/pipewire sound-server pipewire-alsa elogind' \
    'media-video/wireplumber elogind' \
    'sys-auth/pambase elogind' \
    'media-libs/mesa vulkan' \
    'media-fonts/nerdfonts iosevka' \
    'app-misc/ddcutil user-permissions' \
    | doas tee $use_file > /dev/null
or begin
    echo "Failed to write package.use."
    exit 1
end

printf '%s\n' \
    'app-misc/yazi ~amd64' \
    'app-misc/brightnessctl ~amd64' \
    'media-sound/pamixer ~amd64' \
    'dev-vcs/lazygit ~amd64' \
    'gnome-extra/yad ~amd64' \
    'media-fonts/nerdfonts ~amd64' \
    | doas tee $keywords_file > /dev/null
or begin
    echo "Failed to write package.accept_keywords."
    exit 1
end

step "Enabling GURU repository"

need doas emerge --ask --noreplace \
    app-eselect/eselect-repository \
    dev-vcs/git

need doas eselect repository enable guru
need doas emaint sync -r guru

step "Installing Rust"

need doas emerge --ask --noreplace dev-lang/rust-bin

step "Installing packages"

need pm \
    sys-apps/dbus \
    sys-auth/elogind \
    sys-auth/pambase \
    sys-auth/rtkit \
    gui-wm/sway \
    gui-apps/swaybg \
    gui-apps/waybar \
    media-video/pipewire \
    media-video/wireplumber \
    media-libs/libpulse \
    media-sound/pulsemixer \
    media-sound/pamixer \
    app-misc/brightnessctl \
    app-misc/ddcutil \
    x11-misc/rofi \
    gui-apps/slurp \
    gui-apps/grim \
    gui-apps/wl-clipboard \
    sys-apps/xdg-desktop-portal \
    sys-apps/xdg-desktop-portal-gtk \
    gui-libs/xdg-desktop-portal-wlr \
    media-fonts/terminus-font \
    media-fonts/noto-emoji \
    media-fonts/nerdfonts \
    gnome-extra/yad \
    lxqt-base/lxqt-policykit \
    app-misc/jq \
    media-libs/mesa \
    media-libs/vulkan-loader \
    dev-util/vulkan-tools \
    app-misc/yazi \
    app-editors/neovim \
    x11-terms/kitty \
    llvm-core/clang \
    net-misc/openssh \
    app-shells/fish \
    app-shells/fzf \
    sys-apps/lsd \
    app-misc/tmux \
    dev-vcs/lazygit \
    sys-devel/bc \
    sys-power/upower

step "Configuring system services"

need doas rc-update add dbus default
need doas rc-update add elogind boot

need doas rc-service dbus start
need doas rc-service elogind start

step "Configuring user services"

need rc-update --user add dbus default
need rc-update --user add pipewire default
need rc-update --user add pipewire-pulse default
need rc-update --user add wireplumber default

need rc-service --user dbus start
need rc-service --user pipewire start
need rc-service --user pipewire-pulse start
need rc-service --user wireplumber start

step "Configuring user permissions"

if getent group i2c > /dev/null
    need doas usermod -aG i2c $USER
end

step "Configuring desktop portals"

set -l portal_dir "$HOME/.config/xdg-desktop-portal"

mkdir -p $portal_dir

printf '%s\n' \
    '[preferred]' \
    'default=gtk' \
    'org.freedesktop.impl.portal.Screenshot=wlr' \
    'org.freedesktop.impl.portal.ScreenCast=wlr' \
    > "$portal_dir/sway-portals.conf"

step "Configuring Sway scripts"

for f in \
    ~/.config/sway/handlers/media.sh \
    ~/.config/sway/handlers/media-brightnessctl.sh \
    ~/.config/sway/handlers/metrics-battery.sh \
    ~/.config/sway/handlers/metrics-desktop.sh \
    ~/.config/sway/handlers/keyboard-switch-layout.sh \
    ~/.config/sway/sway-run.sh

    if test -f $f
        need chmod +x $f
    else
        echo "WARNING: Missing script: $f"
    end
end

step "Configuring Sway environment"

set -l sway_config ~/.config/sway/config

if test -f $sway_config
    if not grep -Fq 'dbus-update-activation-environment' $sway_config
        printf '%s\n' \
            '' \
            'exec dbus-update-activation-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=sway' \
            >> $sway_config
    end
else
    echo "WARNING: Sway configuration not found."
end

step "Configuring Fish autostart"

mkdir -p ~/.config/fish/conf.d

if not test -f ~/.config/sway/sway-run.sh
    echo "ERROR: sway-run.sh not found."
    exit 1
end

printf '%s\n' \
    'if status is-login' \
    '    and test (tty) = /dev/tty1' \
    '    exec ~/.config/sway/sway-run.sh' \
    'end' > ~/.config/fish/conf.d/sway.fish

echo
echo "The entire OS was sucessfully complety setup."
echo "bye."
