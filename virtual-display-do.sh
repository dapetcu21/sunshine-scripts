#!/bin/bash
set -e
cd "$(dirname "$0")"

WIDTH="${SUNSHINE_CLIENT_WIDTH:-1920}"
HEIGHT="${SUNSHINE_CLIENT_HEIGHT:-1080}"
FPS="${SUNSHINE_CLIENT_FPS%.*}"
FPS="${FPS:-60}"
FPS_MHZ=$(( FPS * 1000 ))
RES="${WIDTH}x${HEIGHT}"

NAME="sunshine-vmon"
VIRTUAL_OUTPUT="Virtual-${NAME}"
ENABLED_OUTPUTS_FILE=enabled_outputs.txt

LOG_FILE=log.txt
exec 3>&1 1>>${LOG_FILE} 2>&1

# Create virtual display at client resolution
krfb-virtualmonitor --resolution "$RES" --name "$NAME" --password "sunshinepass" --port 5905 &
echo $! > /tmp/sunshine-vmon.pid

# Wait for KDE to register the new display
sleep 3

# Disables all OTHER monitors
while getopts 'x' opt; do
  case "$opt" in
    x)
      EXTEND_DISPLAY=1
      ;;
  esac
done

if [ -n "${EXTEND_DISPLAY}" ]; then
  DISABLE_OUTPUTS=""
else
  ENABLED_OUTPUTS=$(kscreen-doctor -j \
    | jq -r --arg vname "Virtual-${NAME}" \
      '.outputs | map(select(.enabled)) | map(select(.name != $vname)) | .[].name' \
    | tee -a "$ENABLED_OUTPUTS_FILE")

  DISABLE_OUTPUTS=$(echo "$ENABLED_OUTPUTS" | sed 's/^.*$/output.\0.disable/' | tr '\n' ' ')
fi

HDR_ACTION="disable"
if [ "$SUNSHINE_CLIENT_HDR" = "true" ]; then
  HDR_ACTION="enable"
fi

# Add custom mode support for the correct frame rate
kscreen-doctor \
  output.${VIRTUAL_OUTPUT}.addCustomMode.${WIDTH}.${HEIGHT}.${FPS_MHZ}.full \
  output.${VIRTUAL_OUTPUT}.mode.${WIDTH}x${HEIGHT}@${FPS} \
  output.${VIRTUAL_OUTPUT}.hdr.${HDR_ACTION} \
  output.${VIRTUAL_OUTPUT}.enable \
  ${DISABLE_OUTPUTS}
