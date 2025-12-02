#!/usr/bin/env bash

# Read into a variable
# The '-r' option prevents backslash escapes from being interpreted.
read -r -p "Enter your name: " name
echo "Hello, $name!"

# Read with 5 second timeout
if read -r -t 5 -p "Enter your age: " age; then
  echo "Your age is $age."
else
  echo "Timeout reached."
fi

# Read a password (no echo)
read -r -s -p "Password: " password
echo "Password entered."
