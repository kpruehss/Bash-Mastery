#!/usr/bin/env bash

set -euo pipefail

if ! command_that_might_fail; then
  echo "Command failed, but no worries"
fi

echo "Moving on..."
echo $? # Print exit status of previous command

# Capture and check exit codes
command
if [ $? -eq 0 ]; then
  echo "Command succeeded"
else
  echo "Command failed"
fi

# Better: use if directly
if command; then
  echo "Command succeeded"
else
  echo "Command failed"
fi
