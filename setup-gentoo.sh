#!/usr/bin/env fish

doas mkdir -p /etc/portage/package.use /etc/portage/package.accept_keywords /etc/portage/repos.conf

printf '%s\n' \
 'gui-wm/sway tray' \
 'gui-wm/sway X' \
 'x11-terms/kitty wayland' \
 'media-video/pipewire sound-server' \
 'media-video/wireplumber elogind' \
 'media-fonts/nerdfonts iosevka' \
 'app-misc/ddcutil user-permissions' \
 | doas tee /etc/portage/package.use/dotfiles > /dev/null

printf '%s\n' \
 'app-misc/yazi ~amd64' \
 'app-misc/brightnessctl ~amd64' \
 'media-sound/pamixer ~amd64' \
 'dev-vcs/lazygit ~amd64' \
 'gnome-extra/yad ~amd64' \
 'media-fonts/nerdfonts ~amd64' \
 | doas tee /etc/portage/package.accept_keywords/dotfiles > /dev/null

doas emerge --ask --noreplace app-eselect/eselect-repository dev-vcs/git
doas eselect repository enable guru
doas emaint sync -r guru

doas emerge --ask --noreplace dev-lang/rust-bin

doas emerge --ask --update --newuse \
 sys-apps/dbus sys-auth/elogind sys-auth/pambase \
 gui-wm/sway gui-apps/swaybg \
 media-video/pipewire media-video/wireplumber \
 media-sound/pulsemixer media-sound/pamixer \
 app-misc/brightnessctl app-misc/ddcutil x11-misc/rofi \
 gui-apps/slurp gui-apps/grim gui-apps/wl-clipboard \
 sys-apps/xdg-desktop-portal gui-libs/xdg-desktop-portal-wlr \
 media-fonts/terminus-font media-fonts/noto-emoji media-fonts/nerdfonts \
 gnome-extra/yad lxqt-base/lxqt-policykit app-misc/jq \
 media-libs/mesa media-libs/vulkan-loader dev-util/vulkan-tools \
 app-misc/yazi app-editors/neovim x11-terms/kitty \
 llvm-core/clang net-misc/openssh \
 app-shells/fish app-shells/fzf sys-apps/lsd \
 app-misc/tmux dev-vcs/lazygit sys-devel/bc sys-power/upower

doas rc-update add dbus default
doas rc-update add elogind boot
doas rc-service dbus start
doas rc-service elogind start

rc-update --user add dbus default
rc-update --user add pipewire default
rc-update --user add pipewire-pulse default
rc-update --user add wireplumber default
rc-service --user dbus start
rc-service --user pipewire start
rc-service --user pipewire-pulse start
rc-service --user wireplumber start

set -l real_user (whoami)
if doas getent group pipewire > /dev/null
    doas usermod -aG pipewire $real_user
end
if doas getent group i2c > /dev/null
    doas usermod -aG i2c $real_user
end
if doas getent group input > /dev/null; and doas getent group video > /dev/null
    doas usermod -aG input,video $real_user
end

chmod +x \
  ~/.config/sway/handlers/media.sh \
  ~/.config/sway/handlers/media-brightnessctl.sh \
  ~/.config/sway/handlers/metrics-battery.sh \
  ~/.config/sway/handlers/metrics-desktop.sh \
  ~/.config/sway/handlers/keyboard-switch-layout.sh \
  ~/.config/sway/sway-run.sh

mkdir -p ~/.config/fish/conf.d
printf '%s\n' \
 'if status is-login' \
 '    and test (tty) = /dev/tty1' \
 '    ~/.config/sway/sway-run.sh' \
 'end' > ~/.config/fish/conf.d/sway.fish

echo "The entire OS was sucessfully complety setup."
echo "bye."
