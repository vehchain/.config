#!/usr/bin/env fish

while true
    set dt_info (date +'%Y-%m-%d %X')
    printf "| %s |\n" "$dt_info"
    sleep 60
end
