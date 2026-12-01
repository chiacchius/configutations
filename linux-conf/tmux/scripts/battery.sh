#!/bin/sh
# Prints a battery icon that follows the charge level, plus the percentage.
# Reads /sys/class/power_supply (laptops); prints nothing on desktops/servers.
bat=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -1)
[ -n "$bat" ] && [ -r "$bat/capacity" ] || exit 0
pct=$(cat "$bat/capacity" 2>/dev/null)
status=$(cat "$bat/status" 2>/dev/null)
[ -n "$pct" ] || exit 0
if [ "$status" = "Charging" ] || [ "$status" = "Full" ]; then
  icon='\363\260\202\204'                                 # charging / plugged
elif [ "$pct" -ge 80 ]; then icon='\357\211\200'
elif [ "$pct" -ge 60 ]; then icon='\357\211\201'
elif [ "$pct" -ge 35 ]; then icon='\357\211\202'
elif [ "$pct" -ge 15 ]; then icon='\357\211\203'
else                         icon='\357\211\204'
fi
printf "$icon %s%%  " "$pct"
