#!/bin/bash

status=$(codeburn status --format json 2>/dev/null) || {
  sketchybar --set "$NAME" label="N/A"
  exit 0
}

currency=$(jq -r '.currency // "USD"' <<<"$status")
today_cost=$(jq -r '.today.cost // empty' <<<"$status")
month_cost=$(jq -r '.month.cost // empty' <<<"$status")

if [[ ! "$today_cost" =~ ^[0-9]+(\.[0-9]+)?$ || ! "$month_cost" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  sketchybar --set "$NAME" label="N/A"
  exit 0
fi

if [[ "$currency" == "USD" ]]; then
  label=$(printf '$%.2f/$%.2f' "$today_cost" "$month_cost")
else
  label=$(printf '%s %.2f/%s %.2f' "$currency" "$today_cost" "$currency" "$month_cost")
fi

sketchybar --set "$NAME" label="$label"
