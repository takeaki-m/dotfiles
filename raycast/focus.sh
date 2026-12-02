#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title focus
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🧘

# Documentation:
# @raycast.description start toggle truck and focus session
# @raycast.author take-m
# @raycast.authorURL https://raycast.com/take-m


focus="raycast://focus/start?goal=Deep%20Focus&categories=social,gaming,messaging&duration=1500&mode=block"
open $focus
sleep 1 
toggl="raycast://extensions/franzwilhelm/toggl-track/index"
open $toggl
sleep 1500
toggl="raycast://extensions/franzwilhelm/toggl-track/index"
open $toggl
