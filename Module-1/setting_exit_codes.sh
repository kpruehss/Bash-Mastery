#!/usr/bin/env bash
set -euo pipefail

function do_work() {
  if [ some_condition ]; then
    return 0 # return SUCCESS
  else
    return 1 # return FAILURE
  fi
}

# Script exit code
if ! do_work; then
  echo "Work failed"
  exit 1 # exit with FAILURE
fi

exit 0 # exit with SUCCESS
