#!/bin/sh
# Prints a battery icon that follows the charge level, plus the percentage.
info=$(pmset -g batt 2>/dev/null) || exit 0
pct=$(printf '%s' "$info" | grep -Eo '[0-9]+%' | head -1 | tr -d '%')
[ -z "$pct" ] && exit 0                       # desktop Mac: no battery
if printf '%s' "$info" | grep -q 'AC Power'; then
  icon='\363\260\202\204'                     # 󰂄 charging / plugged
elif [ "$pct" -ge 80 ]; then icon='\357\211\200'   # 
elif [ "$pct" -ge 60 ]; then icon='\357\211\201'   # 
elif [ "$pct" -ge 35 ]; then icon='\357\211\202'   # 
elif [ "$pct" -ge 15 ]; then icon='\357\211\203'   # 
else                         icon='\357\211\204'   # 
fi
printf "$icon %s%%  " "$pct"
