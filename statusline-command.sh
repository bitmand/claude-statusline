#!/bin/bash
# Claude Code statusline: model, effort, context/5h/7d usage as progress bars.

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "unknown"')
effort=$(echo "$input" | jq -r '.effort.level // empty')
context_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

DIM='\033[2m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
RESET='\033[0m'

BAR_WIDTH=10

# Builds a colored progress bar for a given percentage.
# Usage: bar <percentage>  -> prints "<color><blocks><RESET> <pct>%"
bar() {
  local pct
  pct=$(printf '%.0f' "$1")

  local color="$GREEN"
  [ "$pct" -ge 70 ] && color="$YELLOW"
  [ "$pct" -ge 90 ] && color="$RED"

  local filled=$((pct * BAR_WIDTH / 100))
  [ "$filled" -gt "$BAR_WIDTH" ] && filled=$BAR_WIDTH
  local empty=$((BAR_WIDTH - filled))

  local filled_str="" empty_str=""
  [ "$filled" -gt 0 ] && printf -v fill "%${filled}s" && filled_str="${fill// /▓}"
  [ "$empty" -gt 0 ] && printf -v pad "%${empty}s" && empty_str="${pad// /░}"

  printf "%b" "${color}${filled_str}${empty_str}${RESET} ${pct}%"
}

out="${DIM}${model}${RESET}"

if [ -n "$effort" ]; then
  out="$out ${DIM}|${RESET} ${DIM}effort: ${effort}${RESET}"
fi

if [ -n "$context_pct" ]; then
  out="$out ${DIM}|${RESET} ${DIM}ctx:${RESET} $(bar "$context_pct")"
fi

if [ -n "$five_hour" ]; then
  out="$out ${DIM}|${RESET} ${DIM}5h:${RESET} $(bar "$five_hour")"
fi

if [ -n "$seven_day" ]; then
  out="$out ${DIM}|${RESET} ${DIM}7d:${RESET} $(bar "$seven_day")"
fi

printf "%b\n" "$out"
