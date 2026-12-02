#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title password generator
# @raycast.mode silent

# Optional parameters:
# @raycast.icon 🤖

# Documentation:
# @raycast.description generate password 
# @raycast.author take-m
# @raycast.authorURL https://raycast.com/take-m

pwgen -N 1 12 -y -B | pbcopy
echo "Password generated!"
