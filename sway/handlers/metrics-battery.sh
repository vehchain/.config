#!/usr/bin/env fish

while true
    set up_output (upower -i (upower -e | grep BAT) | string collect)
    set percentage (echo "$up_output" | grep 'percentage:' | awk '{print $2}')
    set energy_rate (echo "$up_output" | grep 'energy-rate:' | awk '{print $2, $3}')

    if echo "$up_output" | grep -q 'state: *discharging'
        set time_info (echo "$up_output" | grep 'time to empty:' | awk '{print $4, $5}')
    else if echo "$up_output" | grep -q 'state: *charging'
        set time_info (echo "$up_output" | grep 'time to full:' | awk '{print $4, $5}')
    else
        set time_info Full
    end

    set dt_info (date +'%Y-%m-%d %X')
    printf "| %s - ~%s - %s | %s |\n" "$percentage" "$energy_rate" "$time_info" "$dt_info"
    sleep 60
end
