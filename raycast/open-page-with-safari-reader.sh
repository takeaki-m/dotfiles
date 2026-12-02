#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Open Page with Safari Reader
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖

# Documentation:
# @raycast.description Open Page with Safari Reader
# @raycast.author take-m
# @raycast.authorURL https://raycast.com/take-m

/usr/bin/open -a Safari `pbpaste`
