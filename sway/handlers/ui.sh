#!/usr/bin/env fish

#swaymsg -t subscribe '["window"]' | while read -l event
    #set window_title (swaymsg -t get_tree | jq -r '.. | select(.type=="floating_con" or .type=="con") | select(.focused==true).name')
    #echo "$window_title"
    #echo "meow"
#end
