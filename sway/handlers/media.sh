#!/usr/bin/env fish

function get_display_percent
    set curr (brightnessctl get)
    set max (brightnessctl max)
    echo "scale=2; ($curr / $max) * 100" | bc
end

function get_volume_percent
    pamixer --get-volume-human
end

function show_msg
    yad \
        --undecorated \
        --no-buttons \
        --fixed \
        --skip-taskbar \
        --no-focus \
        --close-on-unfocus \
        --timeout 1 \
        --borders=10 \
        --text="$argv[1]"
end

function adjust_display
    set percents ""
    for bus in (string match -ra '\S+' < "$HOME/.config/sway/displays.cache")
        ddcutil --bus "$bus" setvcp 10 $argv[1] $BF --noverify
        set percent (ddcutil getvcp 10 --bus "$bus" --terse | awk '/VCP/ {print $4}' | sed 's/$/%/')
        set percents "$percents|$percent|"
    end
    show_msg "$percents"
end

switch "$OP"
    case v0
        if pamixer --get-mute | grep -q true
            pamixer --unmute
        else
            pamixer --mute
        end
        show_msg (get_volume_percent)

    case 'v+'
        if pamixer --get-mute | grep -q true
            pamixer --unmute
        end
        pamixer -i $VF
        show_msg (get_volume_percent)

    case 'v-'
        if pamixer --get-mute | grep -q true
            pamixer --unmute
        end
        pamixer -d $VF
        show_msg (get_volume_percent)

    case 'd+'
        adjust_display +

    case 'd-'
        adjust_display -
end
