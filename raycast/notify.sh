#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title notify
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖
# @raycast.argument1 { "type": "text", "placeholder": "Message" }
# @raycast.argument2 { "type": "text", "placeholder": "(min)" }

# Documentation:
# @raycast.description notify
# @raycast.author take-m
# @raycast.authorURL https://raycast.com/take-m

title="Notify" 
message="$1"
wait_time="$2" 
start_time=$(date "+%m-%d %H:%M:%S")
if [[ "$wait_time" =~ ^([0-9]+)$ ]]
then
	wait_time=${BASH_REMATCH[1]}
  wait_time_for_command=$(( wait_time * 60 ))
fi
echo "${wait_time}分後に通知します: ${message}"

sleep "$wait_time_for_command" && osascript -e "display notification \"Requested: ${start_time}\" & return & \"${message}\" with title \"${title}\" sound name \"Glass\""

