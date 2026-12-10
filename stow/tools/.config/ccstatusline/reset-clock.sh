#!/bin/sh
# ccstatusline: 5-hour limit reset as local clock time, e.g. "Reset 2 pm" / "Reset 2:30 pm"
# Reads rate_limits.five_hour.resets_at from the Claude Code JSON on stdin. When that is
# missing (older Claude Code, some plans), falls back to sessionResetAt in ccstatusline's
# own usage cache (~/.cache/ccstatusline/usage*.json, newest file).
t=$(jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)
if [ -z "$t" ]; then
    c=$(ls -t "$HOME"/.cache/ccstatusline/usage*.json 2>/dev/null | head -1)
    [ -n "$c" ] && t=$(jq -r '.sessionResetAt // empty' "$c" 2>/dev/null)
fi
[ -n "$t" ] || exit 0
case $t in *[!0-9]*) t=$(date -d "$t" +%s 2>/dev/null) || exit 0 ;; esac
[ "$t" -gt "$(date +%s)" ] || exit 0   # stale cache: the window has already reset
t=$(( (t + 30) / 60 * 60 ))            # 14:49:59.9 -> 14:50
m=$(date -d "@$t" +%M); [ "$m" = 00 ] && f='%-I %P' || f='%-I:%M %P'
echo "Reset $(date -d "@$t" +"$f")"
