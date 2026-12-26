#!/bin/sh
umask 022
DIR=/sys/class/power_supply/sbs-2-000b
OUT=/var/lib/node-exporter/textfile/battery.prom
[ -d "$DIR" ] || exit 0
CAP=$(cat "$DIR/capacity" 2>/dev/null)
CUR=$(cat "$DIR/current_now" 2>/dev/null)
SYS_ST=$(cat "$DIR/status" 2>/dev/null)
[ -n "$CAP" ] || exit 0

# Derive status from real current flow (SBS: + charging, - discharging).
# The bq20z75 gauge status bit can stay stuck on "Charging" after unplugging.
ST="$SYS_ST"
if [ -n "$CUR" ]; then
  if [ "$CUR" -gt 50000 ]; then
    if [ "$CAP" -ge 99 ] 2>/dev/null; then ST="Full"; else ST="Charging"; fi
  elif [ "$CUR" -lt -50000 ]; then
    ST="Discharging"
  else
    ST="Not charging"
  fi
fi

T=/var/lib/node-exporter/textfile/.battery.tmp
{
  echo "# HELP node_battery_capacity_percent battery capacity percent"
  echo "# TYPE node_battery_capacity_percent gauge"
  echo "node_battery_capacity_percent $CAP"
  echo "# HELP node_battery_status battery status"
  echo "# TYPE node_battery_status gauge"
  echo "node_battery_status{state=\"$ST\"} 1"
} > "$T"
chmod 644 "$T"
mv "$T" "$OUT"
