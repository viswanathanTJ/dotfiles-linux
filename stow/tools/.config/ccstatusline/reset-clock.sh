#!/bin/sh
# ccstatusline: 5-hour limit reset as local clock time, e.g. "Reset 2 pm" / "Reset 2:30 pm"
t=$(jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)
[ -n "$t" ] || exit 0
case $t in *[!0-9]*) t=$(date -d "$t" +%s) ;; esac
m=$(date -d "@$t" +%M); [ "$m" = 00 ] && f='%-I %P' || f='%-I:%M %P'
echo "Reset $(date -d "@$t" +"$f")"
