#!/bin/bash
set -e
cd "$(dirname "$0")"

NAME="sunshine-vmon"
VIRTUAL_OUTPUT="Virtual-${NAME}"
ENABLED_OUTPUTS_FILE=enabled_outputs.txt

# Restore physical monitors
ENABLE_OUTPUTS=$(cat "$ENABLED_OUTPUTS_FILE" | sed 's/^.*$/output.\0.enable/' | tr '\n' ' ')
kscreen-doctor ${ENABLE_OUTPUTS}
printf "" > "$ENABLED_OUTPUTS_FILE"

# Kill virtual display
if [ -f /tmp/sunshine-vmon.pid ]; then
  kill "$(cat /tmp/sunshine-vmon.pid)" 2>/dev/null || true
  rm -f /tmp/sunshine-vmon.pid
fi
