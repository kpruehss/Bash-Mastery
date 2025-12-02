# Lesson 1.2: Variables, Quoting & Parameter Expansion

**Duration:** 60 minutes  
**Difficulty:** Beginner to Intermediate

## Learning Objectives

By the end of this lesson, you will:

- Understand variable scoping and lifetime
- Master the three types of quoting and when to use each
- Leverage parameter expansion for string manipulation
- Work with arrays (indexed and associative)
- Avoid common variable-related bugs

---

## 1. Variable Basics

### Assignment and Retrieval

```bash
# Assignment (no spaces around =)
name="Alice"
age=30

# Retrieval
echo $name        # Basic form
echo "$name"      # Quoted (preferred)
echo "${name}"    # Braced (required in some contexts)

# Wrong!
name = "Alice"    # Error: spaces around =
```

### Variable Naming Conventions

```bash
# Valid variable names
user_name="Alice"
USER_NAME="Alice"
userName="Alice"
_private_var="secret"
VAR123="value"

# Invalid variable names
2nd_var="no"      # Can't start with number
user-name="no"    # Hyphens not allowed
my var="no"       # Spaces not allowed

# Convention recommendations
readonly MAX_RETRIES=3        # Constants: UPPER_CASE
local temp_file="/tmp/data"   # Local vars: lower_case
export API_KEY="secret"       # Exported vars: UPPER_CASE
```

### Readonly Variables

```bash
readonly PI=3.14159
PI=3.14  # Error: PI: readonly variable

# Readonly with declare
declare -r MAX_SIZE=100
```

---

## 2. Variable Scope

### Global vs Local

```bash
#!/usr/bin/env bash
set -euo pipefail

# Global variable
global_var="I'm global"

my_function() {
    # Without local, this modifies global scope
    global_var="Modified by function"
    
    # Local variable (only exists in function)
    local local_var="I'm local"
    
    echo "Inside function:"
    echo "  global_var: $global_var"
    echo "  local_var: $local_var"
}

echo "Before function: $global_var"
my_function
echo "After function: $global_var"
# echo "$local_var"  # Error: local_var doesn't exist here
```

**Output:**
```
Before function: I'm global
Inside function:
  global_var: Modified by function
  local_var: I'm local
After function: Modified by function
```

### Best Practice: Always Use `local`

```bash
process_data() {
    local input="$1"
    local result=""
    local temp=""
    
    # All variables scoped to function
    result=$(echo "$input" | tr '[:lower:]' '[:upper:]')
    echo "$result"
}
```

### Environment Variables

```bash
# Current shell only
MY_VAR="value"

# Export to child processes
export MY_VAR="value"

# Or in one line
export MY_VAR="value"

# Check if variable is exported
declare -p MY_VAR
```

---

## 3. Quoting: The Most Important Concept

Quoting determines how bash interprets your text. Get this wrong, and you'll have bugs.

### Double Quotes: Variable Expansion

```bash
name="Alice"
age=30

# Double quotes allow variable expansion
echo "Hello, $name! You are $age years old."
# Output: Hello, Alice! You are 30 years old.

# Also works with command substitution
echo "Current directory: $(pwd)"
echo "Files: $(ls -1 | wc -l)"

# Preserves whitespace
text="line 1
line 2
line 3"
echo "$text"  # Preserves newlines
```

### Single Quotes: Literal String

```bash
name="Alice"

# Single quotes: everything is literal
echo 'Hello, $name!'
# Output: Hello, $name!

# Useful for literal strings with special characters
echo 'Price: $100, file: test.txt'
echo 'Using $(commands) and $variables literally'

# Can't escape anything inside single quotes
echo 'Can\'t do this'  # Error
echo 'Can'"'"'t do this'  # Workaround: end quote, add escaped quote, start quote
```

### No Quotes: Word Splitting and Globbing (Usually Wrong!)

```bash
# Without quotes: word splitting occurs
files="file1.txt file2.txt file3.txt"
echo $files    # Works, but...
wc -l $files   # Passes as 3 separate arguments (correct by accident)

# The problem: spaces in values
filename="my document.txt"
touch "$filename"      # Creates: "my document.txt" ✓
touch $filename        # Creates: "my" and "document.txt" ✗

# Globbing without quotes
pattern="*.txt"
echo $pattern    # Expands to matching files!
echo "$pattern"  # Prints: *.txt

# Always quote variables unless you specifically want splitting/globbing
```

### ANSI-C Quoting: Escape Sequences

```bash
# $'...' allows escape sequences
echo $'Line 1\nLine 2\nLine 3'
echo $'Tab\there'
echo $'Quote: \' and backslash: \\'

# Useful for special characters
null_char=$'\0'
newline=$'\n'
tab=$'\t'
```

### Quoting Rules Summary

| Type | Syntax | Expands Variables | Expands Commands | Escape Sequences |
|------|--------|-------------------|------------------|------------------|
| Double | `"..."` | Yes | Yes | Limited |
| Single | `'...'` | No | No | No |
| ANSI-C | `$'...'` | No | No | Yes |
| None | `...` | Yes + Splitting | Yes + Splitting | No |

**Rule of thumb: Use double quotes by default.**

---

## 4. Parameter Expansion

Parameter expansion is bash's built-in string manipulation. It's faster than calling external tools.

### Basic Expansion

```bash
name="Alice"

echo $name        # Basic
echo "$name"      # Quoted (preferred)
echo "${name}"    # Braced (required in some cases)

# When braces are required
echo "$name_suffix"     # Looks for variable name_suffix
echo "${name}_suffix"   # Appends _suffix to value of name
```

### Default Values

```bash
# Use default if variable is unset or empty
echo "${var:-default}"

# Examples
unset username
echo "${username:-guest}"  # Prints: guest

username=""
echo "${username:-guest}"  # Prints: guest

username="alice"
echo "${username:-guest}"  # Prints: alice

# Assign default if unset
echo "${var:=default}"  # Sets var to default if unset

# Use alternate value if set
echo "${var:+alternate}"  # Prints alternate if var is set

# Error if unset
echo "${var:?Error: var is required}"  # Exits with error if var unset
```

### Real-World Example: Configuration with Defaults

```bash
#!/usr/bin/env bash
set -euo pipefail

# Configuration with sensible defaults
: "${DB_HOST:=localhost}"
: "${DB_PORT:=5432}"
: "${DB_NAME:=myapp}"
: "${DB_USER:=postgres}"
: "${LOG_LEVEL:=INFO}"
: "${MAX_RETRIES:=3}"

# Require some variables
: "${API_KEY:?Error: API_KEY environment variable is required}"

echo "Configuration:"
echo "  DB_HOST: $DB_HOST"
echo "  DB_PORT: $DB_PORT"
echo "  DB_NAME: $DB_NAME"
echo "  LOG_LEVEL: $LOG_LEVEL"
```

### String Length

```bash
text="Hello, World!"
echo "${#text}"  # Prints: 13

# Useful for validation
password="secret"
if [ "${#password}" -lt 8 ]; then
    echo "Password must be at least 8 characters"
fi
```

### Substring Extraction

```bash
text="Hello, World!"

# ${var:offset:length}
echo "${text:0:5}"    # Hello
echo "${text:7:5}"    # World
echo "${text:7}"      # World! (from offset to end)
echo "${text: -6}"    # World! (last 6 chars, note the space)
echo "${text: -6:5}"  # World
```

### Remove Prefix (from beginning)

```bash
filepath="/home/user/documents/file.txt"

# Remove shortest match from beginning: ${var#pattern}
echo "${filepath#*/}"     # home/user/documents/file.txt

# Remove longest match from beginning: ${var##pattern}
echo "${filepath##*/}"    # file.txt (basename)

# Real-world example: extract filename
filename="${filepath##*/}"
echo "$filename"  # file.txt
```

### Remove Suffix (from end)

```bash
filepath="/home/user/documents/file.txt"

# Remove shortest match from end: ${var%pattern}
echo "${filepath%.*}"     # /home/user/documents/file

# Remove longest match from end: ${var%%pattern}
echo "${filepath%%/*}"    # (empty - removes everything after first /)

# Real-world example: remove extension
filename="archive.tar.gz"
echo "${filename%.*}"     # archive.tar
echo "${filename%%.*}"    # archive
```

### String Replacement

```bash
text="Hello, World! Hello, Universe!"

# Replace first match: ${var/pattern/replacement}
echo "${text/Hello/Hi}"  # Hi, World! Hello, Universe!

# Replace all matches: ${var//pattern/replacement}
echo "${text//Hello/Hi}"  # Hi, World! Hi, Universe!

# Delete pattern (empty replacement)
echo "${text//Hello, /}"  # World! Universe!

# Replace at beginning: ${var/#pattern/replacement}
echo "${text/#Hello/Hi}"  # Hi, World! Hello, Universe!

# Replace at end: ${var/%pattern/replacement}
echo "${text/%Universe!/Everyone!}"  # Hello, World! Hello, Everyone!
```

### Case Conversion (Bash 4.0+)

```bash
text="Hello, World!"

# Convert to lowercase
echo "${text,,}"          # hello, world!
echo "${text,}"           # hello, World! (first char only)

# Convert to uppercase
echo "${text^^}"          # HELLO, WORLD!
echo "${text^}"           # Hello, World! (first char only)

# Toggle case
echo "${text~~}"          # hELLO, wORLD!
echo "${text~}"           # hello, World! (first char only)
```

---

## 5. Arrays

### Indexed Arrays

```bash
# Declaration
fruits=("apple" "banana" "cherry")

# Or build incrementally
fruits=()
fruits+=("apple")
fruits+=("banana")
fruits+=("cherry")

# Access elements (0-indexed)
echo "${fruits[0]}"     # apple
echo "${fruits[1]}"     # banana
echo "${fruits[2]}"     # cherry

# All elements
echo "${fruits[@]}"     # apple banana cherry
echo "${fruits[*]}"     # apple banana cherry

# Number of elements
echo "${#fruits[@]}"    # 3

# Array indices
echo "${!fruits[@]}"    # 0 1 2

# Slice array
echo "${fruits[@]:1:2}" # banana cherry (from index 1, 2 elements)
```

### Iterating Over Arrays

```bash
fruits=("apple" "banana" "cherry")

# Method 1: Iterate over elements
for fruit in "${fruits[@]}"; do
    echo "Fruit: $fruit"
done

# Method 2: Iterate over indices
for i in "${!fruits[@]}"; do
    echo "Index $i: ${fruits[$i]}"
done

# Method 3: C-style
for ((i=0; i<${#fruits[@]}; i++)); do
    echo "Index $i: ${fruits[$i]}"
done
```

### Array Operations

```bash
# Append element
fruits+=("date")

# Remove element (unset leaves a gap)
unset 'fruits[1]'
echo "${fruits[@]}"      # apple cherry date (banana removed)
echo "${!fruits[@]}"     # 0 2 3 (index 1 is missing)

# Replace element
fruits[2]="dragonfruit"

# Copy array
fruits_copy=("${fruits[@]}")

# Concatenate arrays
array1=("a" "b" "c")
array2=("d" "e" "f")
combined=("${array1[@]}" "${array2[@]}")
echo "${combined[@]}"    # a b c d e f
```

### Associative Arrays (Bash 4.0+)

```bash
# Must declare associative array
declare -A config

# Assignment
config["host"]="localhost"
config["port"]="8080"
config["debug"]="true"

# Access
echo "${config["host"]}"    # localhost

# All keys
echo "${!config[@]}"        # host port debug

# All values
echo "${config[@]}"         # localhost 8080 true

# Check if key exists
if [[ -v config["host"] ]]; then
    echo "Host is configured"
fi

# Iterate over associative array
for key in "${!config[@]}"; do
    echo "$key: ${config[$key]}"
done
```

### Arrays with Spaces in Elements

```bash
# This is why quoting is critical
files=("my document.txt" "report 2024.pdf" "data.csv")

# Wrong: word splitting occurs
for file in ${files[@]}; do
    echo "File: $file"  # Splits "my document.txt" into "my" and "document.txt"
done

# Correct: preserve spaces
for file in "${files[@]}"; do
    echo "File: $file"  # Each file is one element
done
```

---

## 6. Special Variables

```bash
# Script arguments
$0    # Script name
$1    # First argument
$2    # Second argument
$9    # Ninth argument
${10} # Tenth argument (braces required for >9)

$@    # All arguments as separate words
$*    # All arguments as single word

$#    # Number of arguments

# Process info
$$    # Current process ID
$!    # PID of last background process
$?    # Exit code of last command

# Special
$-    # Current options set
$_    # Last argument of previous command
```

### Quoting `$@` vs `$*`

```bash
#!/usr/bin/env bash
set -euo pipefail

demo() {
    echo "Number of arguments: $#"
    
    echo "\"\$@\" version:"
    for arg in "$@"; do
        echo "  [$arg]"
    done
    
    echo "\"\$*\" version:"
    for arg in "$*"; do
        echo "  [$arg]"
    done
}

demo "arg 1" "arg 2" "arg 3"
```

**Output:**
```
Number of arguments: 3
"$@" version:
  [arg 1]
  [arg 2]
  [arg 3]
"$*" version:
  [arg 1 arg 2 arg 3]
```

**Rule: Almost always use `"$@"` for arguments.**

---

## Practice Exercises

### Exercise 1: Parameter Expansion

Extract information from this filename using only parameter expansion:

```bash
filename="backup_database_2024-01-15_143022.tar.gz"

# Extract:
# 1. Name without extension: backup_database_2024-01-15_143022.tar
# 2. Base name without any extension: backup_database_2024-01-15_143022
# 3. Extension: tar.gz
# 4. Date portion: 2024-01-15
```

<details>
<summary>Solution</summary>

```bash
filename="backup_database_2024-01-15_143022.tar.gz"

# Name without extension
echo "${filename%.*}"
# backup_database_2024-01-15_143022.tar

# Base name without any extension
echo "${filename%%.*}"
# backup_database_2024-01-15_143022

# Extension
echo "${filename#*.}"
# tar.gz

# Date portion (assuming format)
temp="${filename#*_}"
temp="${temp#*_}"
date="${temp%%_*}"
echo "$date"
# 2024-01-15
```
</details>

### Exercise 2: Array Processing

Given an array of file paths, extract just the filenames:

```bash
paths=(
    "/home/user/documents/report.pdf"
    "/var/log/app/error.log"
    "/tmp/cache/data.json"
)

# Extract just the filenames
```

<details>
<summary>Solution</summary>

```bash
paths=(
    "/home/user/documents/report.pdf"
    "/var/log/app/error.log"
    "/tmp/cache/data.json"
)

filenames=()
for path in "${paths[@]}"; do
    filename="${path##*/}"
    filenames+=("$filename")
done

echo "Filenames:"
printf "  %s\n" "${filenames[@]}"
```
</details>

### Exercise 3: Configuration Parser

Parse key=value configuration lines into an associative array:

```bash
config_text='
host=localhost
port=8080
debug=true
max_connections=100
'

# Parse into associative array
```

<details>
<summary>Solution</summary>

```bash
#!/usr/bin/env bash
set -euo pipefail

config_text='
host=localhost
port=8080
debug=true
max_connections=100
'

declare -A config

while IFS='=' read -r key value; do
    # Skip empty lines
    [[ -z "$key" ]] && continue
    
    # Trim whitespace
    key="${key// /}"
    value="${value// /}"
    
    config["$key"]="$value"
done <<< "$config_text"

# Display configuration
for key in "${!config[@]}"; do
    echo "$key: ${config[$key]}"
done
```
</details>

---

## Real-World Problem: Configuration Loader

Build a configuration loader that reads from environment variables with validation and defaults.

### Requirements:

1. Accept these environment variables with defaults:
   - `DB_HOST` (default: "localhost")
   - `DB_PORT` (default: "5432")
   - `API_KEY` (required, no default - script must fail if missing)
   - `ENVIRONMENT` (default: "development", must be one of: development, staging, production)
   - `DATA_DIR` (default: "./data")

2. Validate:
   - `DB_PORT` is a number between 1 and 65535
   - `ENVIRONMENT` is one of the allowed values
   - `DATA_DIR` exists and is writable (create if doesn't exist)
   - `API_KEY` is set and non-empty

3. Handle file paths with spaces correctly

4. Print configuration summary

5. Exit with code 1 if validation fails, with specific error messages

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

# Color codes for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m'

error() {
    echo -e "${RED}ERROR: $*${NC}" >&2
}

success() {
    echo -e "${GREEN}$*${NC}"
}

warn() {
    echo -e "${YELLOW}WARNING: $*${NC}" >&2
}

# Set defaults for optional variables
: "${DB_HOST:=localhost}"
: "${DB_PORT:=5432}"
: "${ENVIRONMENT:=development}"
: "${DATA_DIR:=./data}"

# Validation flag
validation_failed=false

# Validate API_KEY (required)
if [[ -z "${API_KEY:-}" ]]; then
    error "API_KEY environment variable is required"
    validation_failed=true
fi

# Validate DB_PORT is a number in valid range
if ! [[ "$DB_PORT" =~ ^[0-9]+$ ]]; then
    error "DB_PORT must be a number, got: $DB_PORT"
    validation_failed=true
elif [[ $DB_PORT -lt 1 || $DB_PORT -gt 65535 ]]; then
    error "DB_PORT must be between 1 and 65535, got: $DB_PORT"
    validation_failed=true
fi

# Validate ENVIRONMENT is allowed value
case "$ENVIRONMENT" in
    development|staging|production)
        # Valid
        ;;
    *)
        error "ENVIRONMENT must be one of: development, staging, production (got: $ENVIRONMENT)"
        validation_failed=true
        ;;
esac

# Validate DATA_DIR
if [[ ! -d "$DATA_DIR" ]]; then
    warn "DATA_DIR does not exist: $DATA_DIR"
    echo "Attempting to create directory..."
    
    if mkdir -p "$DATA_DIR" 2>/dev/null; then
        success "Created directory: $DATA_DIR"
    else
        error "Failed to create DATA_DIR: $DATA_DIR"
        validation_failed=true
    fi
fi

if [[ -d "$DATA_DIR" ]] && [[ ! -w "$DATA_DIR" ]]; then
    error "DATA_DIR is not writable: $DATA_DIR"
    validation_failed=true
fi

# Exit if validation failed
if [[ "$validation_failed" == true ]]; then
    error "Configuration validation failed"
    exit 1
fi

# Print configuration summary
success "Configuration validation passed"
echo ""
echo "Configuration Summary:"
echo "  DB_HOST: $DB_HOST"
echo "  DB_PORT: $DB_PORT"
echo "  API_KEY: ${API_KEY:0:4}...${API_KEY: -4} (masked)"
echo "  ENVIRONMENT: $ENVIRONMENT"
echo "  DATA_DIR: $DATA_DIR"
echo ""

# Test with spaces in DATA_DIR
echo "Testing file operations in DATA_DIR..."
test_file="${DATA_DIR}/test_$(date +%s).txt"
if echo "test" > "$test_file" 2>/dev/null; then
    success "Successfully wrote test file: $test_file"
    rm "$test_file"
else
    error "Failed to write test file"
    exit 1
fi

success "All validations passed!"
exit 0
```

**Test the script:**

```bash
# Should fail - no API_KEY
./config_loader.sh

# Should pass
API_KEY="secret123" ./config_loader.sh

# Should fail - invalid port
DB_PORT=99999 API_KEY="secret123" ./config_loader.sh

# Should fail - invalid environment
ENVIRONMENT=testing API_KEY="secret123" ./config_loader.sh

# Should pass - custom config
DB_HOST="db.example.com" \
DB_PORT=3306 \
API_KEY="secret123" \
ENVIRONMENT="production" \
DATA_DIR="/tmp/my data" \
./config_loader.sh
```
</details>

---

## Key Takeaways

1. **Always quote variables**: `"$var"` not `$var`
2. **Use local in functions**: Prevent accidental global modifications
3. **Default values**: `${var:-default}` is your friend
4. **Parameter expansion**: Learn it - faster than calling external tools
5. **Arrays need quotes**: Use `"${array[@]}"` to preserve elements with spaces
6. **Associative arrays**: Perfect for configuration and lookup tables

---

## Common Pitfalls

### Pitfall 1: Unquoted Variables

```bash
# Wrong
filename=$USER_INPUT
rm $filename  # Dangerous if filename has spaces!

# Right
filename="$USER_INPUT"
rm "$filename"
```

### Pitfall 2: Confusing `$*` and `$@`

```bash
# Wrong: loses argument boundaries
backup() {
    rsync $* /backup/
}
backup "file 1.txt" "file 2.txt"  # Becomes: file 1.txt file 2.txt (4 args!)

# Right: preserves arguments
backup() {
    rsync "$@" /backup/
}
backup "file 1.txt" "file 2.txt"  # Stays as 2 arguments
```

### Pitfall 3: Forgetting to Use `local`

```bash
# Wrong: modifies global
count=0
increment() {
    count=$((count + 1))  # Modifies global count!
}

# Right: local scope
count=0
increment() {
    local count=$1
    count=$((count + 1))
    echo "$count"
}
result=$(increment "$count")
```

---

## Additional Resources

- [Bash Parameter Expansion](https://www.gnu.org/software/bash/manual/html_node/Shell-Parameter-Expansion.html)
- [Arrays in Bash](https://www.gnu.org/software/bash/manual/html_node/Arrays.html)
- [Quoting Guide](http://mywiki.wooledge.org/Quotes)
- [Bash Variables](http://mywiki.wooledge.org/BashGuide/Parameters)

---

## Next Lesson

Ready to master control flow?

[→ Lesson 1.3: Control Flow](./lesson-1.3-control-flow.md)

[← Lesson 1.1: Bash Basics & Script Structure](./lesson-1.1-bash-basics.md)

[← Back to Module 1 Overview](./module-1-foundations.md)
