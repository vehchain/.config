#!/usr/bin/env fish

set -gx XDG_SESSION_TYPE wayland
set -gx XDG_SESSION_DESKTOP sway
set -gx XDG_CURRENT_DESKTOP sway
set -gx WLR_RENDERER vulkan

# Wayland stuff
set -gx MOZ_ENABLE_WAYLAND 1
#set -gx QT_QPA_PLATFORM wayland
set -gx SDL_VIDEODRIVER wayland
set -gx _JAVA_AWT_WM_NONREPARENTING 1

exec dbus-run-session sway
