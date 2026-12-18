#!/usr/bin/env fish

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

set names "English (US)" "Portuguese (Brazil)"
set layouts us br

set curlayout (swaymsg -t get_inputs \
    | jq -r '
        .[]
        | select(.type=="keyboard")
        | .xkb_layout_names[.xkb_active_layout_index]
    ' \
    | head -n1)

set pos (contains -i -- "$curlayout" $names; or echo 0)
set next (math "$pos % "(count $names)" + 1")

swaymsg input type:keyboard xkb_layout $layouts[$next]
show_msg $layouts[$next]
