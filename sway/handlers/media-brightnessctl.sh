#!/usr/bin/env fish

function get_display_percent
    set curr (brightnessctl get)
    set max (brightnessctl max)
    echo "scale=2; ($curr / $max) * 100" | bc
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

switch "$OP"
    case 'd+'
        brightnessctl set +$BF%
        show_msg (get_display_percent)%

    case 'd-'
        brightnessctl set $BF%-
        show_msg (get_display_percent)%
end
