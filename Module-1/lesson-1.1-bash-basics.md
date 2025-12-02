# Lesson 1.1: Bash Basics & Script Structure

**Duration:** 45 minutes  
**Difficulty:** Beginner

## Learning Objectives

By the end of this lesson, you will:

- Understand the purpose and importance of shebang lines
- Know which `set` options make scripts robust and why
- Handle exit codes properly
- Use basic I/O operations safely
- Structure scripts for maintainability

---

## 1. The Shebang Line

### What is a Shebang?

The shebang (`#!`) tells the operating system which interpreter to use for the script.

```bash
#!/bin/bash
```

### Shebang Best Practices

**Option 1: Direct path (faster, but less portable)**
```bash
#!/bin/bash
```
- Assumes bash is in `/bin/bash`
- Slightly faster (no PATH lookup)
- Common on most Linux systems

**Option 2: Using `env` (more portable)**
```bash
#!/usr/bin/env bash
```
- Finds bash wherever it is in PATH
- More portable across systems
- Recommended for scripts you'll share

**When to use which:**
- Use `/bin/bash` for system scripts on specific platforms
- Use `/usr/bin/env bash` for portable scripts shared across teams

### Making Scripts Executable

```bash
# Make script executable
chmod +x script.sh

# Run it
./script.sh

# Or run without execute permissions
bash script.sh
```

---

## 2. Safety Flags: `set` Options

The most critical line in any bash script after the shebang:

```bash
set -euo pipefail
```

Let's break down each flag:

### `-e`: Exit on Error

```bash
set -e  # Exit immediately if any command fails

# Without set -e:
false
echo "This runs even though false failed"

# With set -e:
set -e
false
echo "This never runs"
```

**Why it matters:**
```bash
# Dangerous without set -e:
rm -rf /tmp/data/*
cd /backup
cp -r /tmp/data/* .
# If cd fails, you just deleted and tried to copy from wrong location!

# Safe with set -e:
set -e
rm -rf /tmp/data/*
cd /backup  # Script stops here if this fails
cp -r /tmp/data/* .
```

### `-u`: Treat Unset Variables as Errors

```bash
set -u  # Error on undefined variables

# Without set -u:
echo "Hello $USRE_NAME"  # Typo! Prints "Hello " silently

# With set -u:
set -u
echo "Hello $USRE_NAME"  # Errors immediately: "USRE_NAME: unbound variable"
```

### `-o pipefail`: Fail on Pipe Errors

```bash
set -o pipefail  # Pipe fails if any command in pipe fails

# Without pipefail:
false | true
echo $?  # Prints 0 (success!) because last command succeeded

# With pipefail:
set -o pipefail
false | true
echo $?  # Prints 1 (failure) because false failed
```

**Real-world example:**
```bash
# Dangerous without pipefail:
cat non_existent_file.txt | grep "pattern" | wc -l
# Returns 0 (no matches) - you don't know cat failed!

# Safe with pipefail:
set -o pipefail
cat non_existent_file.txt | grep "pattern" | wc -l
# Exits with error - you know something went wrong
```

### Combining All Three

```bash
#!/usr/bin/env bash
set -euo pipefail
```

This is your script's armor - it catches errors early and loudly.

### When to Disable Temporarily

Sometimes you need to allow failures:

```bash
set -euo pipefail

# Temporarily disable exit-on-error
set +e
optional_command_that_might_fail
result=$?
set -e

# Or use if to handle the failure
if ! command_that_might_fail; then
    echo "Command failed, but that's okay"
fi
```

---

## 3. Exit Codes

Every command returns an exit code (0-255):
- `0` = success
- `1-255` = failure (meaning varies by command)

### Checking Exit Codes

```bash
# Most recent exit code
echo $?

# Capture and check
command
if [ $? -eq 0 ]; then
    echo "Success"
else
    echo "Failed"
fi

# Better: use if directly
if command; then
    echo "Success"
else
    echo "Failed"
fi
```

### Setting Exit Codes

```bash
#!/usr/bin/env bash
set -euo pipefail

function do_work() {
    if [ some_condition ]; then
        return 0  # Success
    else
        return 1  # Failure
    fi
}

# Script exit code
if ! do_work; then
    echo "Work failed"
    exit 1  # Exit entire script with code 1
fi

exit 0  # Explicit success
```

### Common Exit Code Conventions

```bash
# Standard codes
exit 0   # Success
exit 1   # General error
exit 2   # Misuse of shell command
exit 126 # Command cannot execute
exit 127 # Command not found
exit 130 # Terminated by Ctrl+C
```

---

## 4. Basic Input/Output

### Echo vs Printf

**`echo` - Simple but has quirks:**
```bash
echo "Hello World"
echo "Line 1"
echo "Line 2"

# Quirks:
echo -n "No newline"    # -n flag not portable
echo "$variable"        # Interprets backslashes by default
```

**`printf` - More reliable and portable:**
```bash
printf "%s\n" "Hello World"
printf "Name: %s, Age: %d\n" "Alice" 30
printf "%s\n" "$variable"  # Safer - doesn't interpret backslashes

# No automatic newline
printf "No newline"
printf "\n"

# Format multiple items
printf "%s\n" "Item 1" "Item 2" "Item 3"
```

**When to use which:**
- Use `echo` for simple messages to humans
- Use `printf` when you need reliable output or formatting

### Reading Input

```bash
# Read a line
read -r line
echo "You entered: $line"

# Read into variable
read -r -p "Enter your name: " name
echo "Hello, $name"

# Read with timeout (5 seconds)
if read -r -t 5 -p "Enter input (5 sec timeout): " input; then
    echo "Got: $input"
else
    echo "Timeout or EOF"
fi

# Read password (no echo)
read -r -s -p "Password: " password
echo  # New line after password
```

**Always use `-r` with read:**
- Without `-r`: backslashes are interpreted
- With `-r`: backslashes are literal (almost always what you want)

```bash
# Without -r (dangerous):
echo "C:\Users\Name" | read line
echo "$line"  # Prints: C:UsersName (backslash interpreted!)

# With -r (safe):
echo "C:\Users\Name" | read -r line
echo "$line"  # Prints: C:\Users\Name
```

### Standard File Descriptors

```bash
# 0 = stdin (input)
# 1 = stdout (normal output)
# 2 = stderr (error output)

echo "Normal output"          # Goes to stdout
echo "Error message" >&2      # Goes to stderr

# Read from stdin
while read -r line; do
    echo "Processing: $line"
done
```

---

## 5. Comments and Documentation

### Inline Comments

```bash
# This is a comment
echo "Hello"  # This is also a comment
```

### Script Headers

Every script should start with documentation:

```bash
#!/usr/bin/env bash
set -euo pipefail

#
# Script: deploy.sh
# Description: Deploys application to staging environment
# Usage: ./deploy.sh [--dry-run] <version>
# Author: Your Name
# Date: 2024-01-15
#

# More detailed documentation
: '
This script performs the following steps:
1. Validates the version format
2. Downloads artifacts from CI
3. Deploys to staging servers
4. Runs smoke tests
'
```

### Function Documentation

```bash
# Validates that a version string follows semantic versioning
# Arguments:
#   $1 - version string (e.g., "1.2.3")
# Returns:
#   0 if valid, 1 if invalid
# Example:
#   if validate_version "1.2.3"; then
#       echo "Valid"
#   fi
validate_version() {
    local version=$1
    [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
}
```

---

## 6. Script Structure Template

Here's a production-ready script template:

```bash
#!/usr/bin/env bash

#
# Script: template.sh
# Description: Brief description of what this script does
# Usage: ./template.sh [options] arguments
#

set -euo pipefail

# Constants
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "${BASH_SOURCE[0]}")"

# Configuration (can be overridden by environment)
: "${LOG_LEVEL:=INFO}"
: "${DRY_RUN:=false}"

# Color codes for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

# Helper functions
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" >&2
}

error() {
    echo -e "${RED}ERROR: $*${NC}" >&2
}

success() {
    echo -e "${GREEN}$*${NC}"
}

warn() {
    echo -e "${YELLOW}WARNING: $*${NC}" >&2
}

die() {
    error "$@"
    exit 1
}

# Cleanup function
cleanup() {
    # Remove temporary files, etc.
    log "Cleaning up..."
}

# Register cleanup to run on exit
trap cleanup EXIT

# Main function
main() {
    log "Starting ${SCRIPT_NAME}"
    
    # Your script logic here
    
    success "Script completed successfully"
}

# Script entry point
main "$@"
```

---

## 7. Debugging Techniques

### Debug Mode

```bash
# Enable debug output (prints each command before executing)
set -x

some_command
another_command

# Disable debug output
set +x

# Or run entire script in debug mode:
bash -x script.sh
```

### Custom Debug Output

```bash
# Customize debug prompt
export PS4='+ ${BASH_SOURCE}:${LINENO}: ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'
set -x

# Now debug output shows file, line, and function name
```

### Conditional Debugging

```bash
: "${DEBUG:=false}"

debug() {
    if [[ $DEBUG == true ]]; then
        echo "DEBUG: $*" >&2
    fi
}

debug "Variable value: $some_var"

# Enable with:
# DEBUG=true ./script.sh
```

---

## Practice Exercises

### Exercise 1: Basic Script Structure

Create a script that:
1. Has proper shebang and safety flags
2. Prints your name and the current date
3. Exits with code 0

```bash
#!/usr/bin/env bash
set -euo pipefail

# Your code here
```

<details>
<summary>Solution</summary>

```bash
#!/usr/bin/env bash
set -euo pipefail

name="Your Name"
current_date=$(date +"%Y-%m-%d")

printf "Name: %s\n" "$name"
printf "Date: %s\n" "$current_date"

exit 0
```
</details>

### Exercise 2: Exit Code Handling

Create a script that:
1. Tries to create a directory
2. If it fails, prints an error and exits with code 1
3. If it succeeds, prints success and exits with code 0

<details>
<summary>Solution</summary>

```bash
#!/usr/bin/env bash
set -euo pipefail

dir_name="test_directory"

if mkdir "$dir_name" 2>/dev/null; then
    echo "Successfully created $dir_name"
    exit 0
else
    echo "Failed to create $dir_name" >&2
    exit 1
fi
```
</details>

### Exercise 3: Safety Flags in Action

Compare these two scripts. Run them and explain why they behave differently:

**Script A (no safety flags):**
```bash
#!/usr/bin/env bash

cd /nonexistent
rm -rf *
echo "Done!"
```

**Script B (with safety flags):**
```bash
#!/usr/bin/env bash
set -euo pipefail

cd /nonexistent
rm -rf *
echo "Done!"
```

---

## Real-World Problem: Fix the Broken Deployment Script

You've inherited this deployment script that sometimes fails silently:

```bash
#!/bin/bash

ARTIFACT_URL="https://builds.example.com/app-${VERSION}.tar.gz"
DEPLOY_DIR="/opt/application"

cd $DEPLOY_DIR
curl -O $ARTIFACT_URL
tar xzf app-${VERSION}.tar.gz
rm -rf current
ln -s app-${VERSION} current
systemctl restart app
echo "Deployment complete"
```

### Problems with this script:

1. No safety flags - continues even after failures
2. No input validation
3. Unquoted variables (will break with spaces)
4. No error messages
5. No logging

### Your Task:

Fix this script to:
1. Add proper shebang and safety flags
2. Validate that VERSION environment variable is set
3. Add error handling and informative messages
4. Quote all variables properly
5. Add logging with timestamps
6. Report which step failed if something goes wrong

### Starter Template:

```bash
#!/usr/bin/env bash
set -euo pipefail

# Your solution here
```

<details>
<summary>Solution</summary>

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly ARTIFACT_URL="https://builds.example.com/app-${VERSION}.tar.gz"
readonly DEPLOY_DIR="/opt/application"

log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $*" >&2
}

error() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: $*" >&2
}

# Validate VERSION is set
if [[ -z "${VERSION:-}" ]]; then
    error "VERSION environment variable is not set"
    exit 1
fi

log "Starting deployment of version ${VERSION}"

# Change to deploy directory
log "Changing to deployment directory: ${DEPLOY_DIR}"
if ! cd "${DEPLOY_DIR}"; then
    error "Failed to change to directory: ${DEPLOY_DIR}"
    exit 1
fi

# Download artifact
log "Downloading artifact from ${ARTIFACT_URL}"
if ! curl -f -O "${ARTIFACT_URL}"; then
    error "Failed to download artifact from ${ARTIFACT_URL}"
    exit 1
fi

# Extract archive
log "Extracting app-${VERSION}.tar.gz"
if ! tar xzf "app-${VERSION}.tar.gz"; then
    error "Failed to extract archive"
    exit 1
fi

# Update symlink
log "Updating current symlink"
if ! rm -rf current; then
    error "Failed to remove old current symlink"
    exit 1
fi

if ! ln -s "app-${VERSION}" current; then
    error "Failed to create symlink to app-${VERSION}"
    exit 1
fi

# Restart service
log "Restarting application service"
if ! systemctl restart app; then
    error "Failed to restart application service"
    exit 1
fi

log "Deployment of version ${VERSION} completed successfully"
exit 0
```
</details>

---

## Key Takeaways

1. **Always use `set -euo pipefail`** - This is your safety net
2. **Quote your variables** - Use `"$var"` not `$var`
3. **Use `#!/usr/bin/env bash`** for portability
4. **Check exit codes** - Don't assume commands succeeded
5. **Log informatively** - Include timestamps and context
6. **Fail fast and loud** - Make errors obvious and immediate

---

## Additional Resources

- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Bash Pitfalls](http://mywiki.wooledge.org/BashPitfalls)
- [ShellCheck](https://www.shellcheck.net/) - Online bash linter
- [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)

---

## Next Lesson

Ready to dive into variables, quoting, and parameter expansion?

[→ Lesson 1.2: Variables, Quoting & Parameter Expansion](./lesson-1.2-variables-quoting.md)

[← Back to Module 1 Overview](./module-1-foundations.md)
