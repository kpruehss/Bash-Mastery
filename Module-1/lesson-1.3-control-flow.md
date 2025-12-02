# Lesson 1.3: Control Flow

**Duration:** 45 minutes  
**Difficulty:** Beginner to Intermediate

## Learning Objectives

By the end of this lesson, you will:

- Master conditional expressions with `[[ ]]`
- Understand the differences between `[[ ]]`, `[ ]`, and `test`
- Implement complex conditional logic
- Use case statements for multiple conditions
- Write effective loops with proper control flow
- Apply short-circuit evaluation patterns

---

## 1. Conditional Expressions: `[[ ]]` vs `[ ]`

### Why `[[ ]]` is Better

**Use `[[ ]]` (modern syntax):**
- It's a bash keyword, not a command
- No word splitting or globbing
- Supports regex matching
- More operators available
- Cleaner syntax

**Avoid `[ ]` (POSIX syntax):**
- It's actually a command (`/usr/bin/[`)
- Variables must be quoted
- More error-prone
- Only use for POSIX compatibility

### Comparison

```bash
# Old style: [ ] (avoid unless you need POSIX compatibility)
[ "$var" = "value" ]    # Note the quotes are required
[ -f "$file" ]

# Modern style: [[ ]] (use this)
[[ $var == value ]]     # Quotes optional for RHS
[[ -f $file ]]          # Quotes optional (but still recommended)
```

---

## 2. String Comparisons

### Equality and Inequality

```bash
str1="hello"
str2="world"

# Equality
if [[ $str1 == "hello" ]]; then
    echo "Match!"
fi

# Can also use single =
if [[ $str1 = "hello" ]]; then
    echo "Match!"
fi

# Inequality
if [[ $str1 != $str2 ]]; then
    echo "Different!"
fi

# Less than / greater than (lexicographic)
if [[ "apple" < "banana" ]]; then
    echo "apple comes before banana"
fi

if [[ "zebra" > "aardvark" ]]; then
    echo "zebra comes after aardvark"
fi
```

### Pattern Matching

```bash
filename="report.pdf"

# Glob pattern matching
if [[ $filename == *.pdf ]]; then
    echo "PDF file"
fi

# Multiple patterns
if [[ $filename == *.pdf || $filename == *.doc ]]; then
    echo "Document file"
fi

# Case-insensitive matching (bash 4.0+)
shopt -s nocasematch
if [[ "HELLO" == "hello" ]]; then
    echo "Case-insensitive match"
fi
shopt -u nocasematch
```

### Regex Matching

```bash
email="user@example.com"

# Regex match with =~
if [[ $email =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
    echo "Valid email format"
fi

# Capture groups
version="v1.2.3"
if [[ $version =~ ^v([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
    major="${BASH_REMATCH[1]}"
    minor="${BASH_REMATCH[2]}"
    patch="${BASH_REMATCH[3]}"
    echo "Version: $major.$minor.$patch"
fi
```

### Empty String Checks

```bash
# Check if variable is empty
if [[ -z $var ]]; then
    echo "Variable is empty or unset"
fi

# Check if variable is not empty
if [[ -n $var ]]; then
    echo "Variable has content"
fi

# Alternative: check directly
if [[ $var ]]; then
    echo "Variable is set and non-empty"
fi

if [[ ! $var ]]; then
    echo "Variable is empty or unset"
fi
```

---

## 3. Numeric Comparisons

### Comparison Operators

```bash
num1=10
num2=20

# Equal
if [[ $num1 -eq $num2 ]]; then
    echo "Equal"
fi

# Not equal
if [[ $num1 -ne $num2 ]]; then
    echo "Not equal"
fi

# Less than
if [[ $num1 -lt $num2 ]]; then
    echo "$num1 is less than $num2"
fi

# Less than or equal
if [[ $num1 -le $num2 ]]; then
    echo "$num1 is less than or equal to $num2"
fi

# Greater than
if [[ $num1 -gt $num2 ]]; then
    echo "$num1 is greater than $num2"
fi

# Greater than or equal
if [[ $num1 -ge $num2 ]]; then
    echo "$num1 is greater than or equal to $num2"
fi
```

### Arithmetic Context

```bash
# Alternative: arithmetic context (( ))
num1=10
num2=20

if ((num1 < num2)); then
    echo "$num1 is less than $num2"
fi

if ((num1 == num2)); then
    echo "Equal"
fi

# No $ needed in (( ))
count=5
if ((count > 0)); then
    echo "Positive count"
fi

# Arithmetic comparisons support standard operators
if ((num1 + 5 > num2)); then
    echo "num1 + 5 is greater than num2"
fi
```

---

## 4. File Tests

### Common File Tests

```bash
file="/path/to/file.txt"

# File exists
if [[ -e $file ]]; then
    echo "File exists"
fi

# Regular file exists
if [[ -f $file ]]; then
    echo "Regular file exists"
fi

# Directory exists
if [[ -d $file ]]; then
    echo "Directory exists"
fi

# Symbolic link
if [[ -L $file ]]; then
    echo "Symbolic link"
fi

# File is readable
if [[ -r $file ]]; then
    echo "File is readable"
fi

# File is writable
if [[ -w $file ]]; then
    echo "File is writable"
fi

# File is executable
if [[ -x $file ]]; then
    echo "File is executable"
fi

# File is not empty
if [[ -s $file ]]; then
    echo "File is not empty"
fi

# File is owned by effective user ID
if [[ -O $file ]]; then
    echo "You own this file"
fi

# File is newer than another file
if [[ file1.txt -nt file2.txt ]]; then
    echo "file1.txt is newer than file2.txt"
fi

# File is older than another file
if [[ file1.txt -ot file2.txt ]]; then
    echo "file1.txt is older than file2.txt"
fi
```

### Combining File Tests

```bash
config_file="config.ini"

# Check if file exists and is readable
if [[ -f $config_file && -r $config_file ]]; then
    echo "Config file exists and is readable"
else
    echo "Error: Cannot read config file" >&2
    exit 1
fi

# Check if directory exists or create it
backup_dir="/backup"
if [[ ! -d $backup_dir ]]; then
    mkdir -p "$backup_dir"
fi

# Validate executable exists
if [[ ! -x /usr/bin/rsync ]]; then
    echo "Error: rsync is not installed or not executable" >&2
    exit 1
fi
```

---

## 5. Logical Operators

### AND, OR, NOT

```bash
# AND: both conditions must be true
if [[ $age -ge 18 && $has_license == true ]]; then
    echo "Can drive"
fi

# OR: at least one condition must be true
if [[ $role == "admin" || $role == "superuser" ]]; then
    echo "Has elevated privileges"
fi

# NOT: negates condition
if [[ ! -f $file ]]; then
    echo "File does not exist"
fi

# Complex combinations
if [[ ($age -ge 18 && $has_id == true) || $is_member == true ]]; then
    echo "Access granted"
fi
```

### Short-Circuit Evaluation

```bash
# && only runs second command if first succeeds
[[ -f config.ini ]] && echo "Config found"

# || only runs second command if first fails
[[ -f config.ini ]] || echo "Config missing"

# Chain them
command1 && command2 && command3
# command2 runs only if command1 succeeds
# command3 runs only if command2 succeeds

# Common pattern: create directory if needed
[[ -d "$backup_dir" ]] || mkdir -p "$backup_dir"

# Or fail with error
[[ -f "$config_file" ]] || { echo "Config missing" >&2; exit 1; }
```

---

## 6. If Statements

### Basic If-Else

```bash
if [[ condition ]]; then
    # do something
fi

if [[ condition ]]; then
    # do something
else
    # do something else
fi

if [[ condition ]]; then
    # do something
elif [[ other_condition ]]; then
    # do something else
else
    # default case
fi
```

### Practical Examples

```bash
# Validate argument count
if [[ $# -eq 0 ]]; then
    echo "Usage: $0 <filename>" >&2
    exit 1
fi

# Check file type and process
file="$1"
if [[ ! -e $file ]]; then
    echo "Error: File does not exist" >&2
    exit 1
elif [[ -d $file ]]; then
    echo "Processing directory: $file"
    # process directory
elif [[ -f $file ]]; then
    echo "Processing file: $file"
    # process file
else
    echo "Unknown file type" >&2
    exit 1
fi

# Validate environment
environment="${ENVIRONMENT:-development}"
if [[ $environment == "production" ]]; then
    echo "Running in PRODUCTION mode - extra checks enabled"
    perform_safety_checks
elif [[ $environment == "staging" ]]; then
    echo "Running in STAGING mode"
else
    echo "Running in DEVELOPMENT mode"
fi
```

---

## 7. Case Statements

Case statements are perfect for matching against multiple patterns.

### Basic Syntax

```bash
case $variable in
    pattern1)
        # commands
        ;;
    pattern2)
        # commands
        ;;
    *)
        # default case
        ;;
esac
```

### Practical Examples

```bash
# File extension handling
case "$filename" in
    *.jpg|*.jpeg|*.png|*.gif)
        echo "Image file"
        process_image "$filename"
        ;;
    *.mp4|*.avi|*.mov)
        echo "Video file"
        process_video "$filename"
        ;;
    *.txt|*.md)
        echo "Text file"
        process_text "$filename"
        ;;
    *)
        echo "Unknown file type"
        exit 1
        ;;
esac

# Command line option handling
case "$1" in
    start)
        echo "Starting service..."
        start_service
        ;;
    stop)
        echo "Stopping service..."
        stop_service
        ;;
    restart)
        echo "Restarting service..."
        stop_service
        start_service
        ;;
    status)
        check_service_status
        ;;
    --help|-h)
        show_usage
        ;;
    *)
        echo "Unknown command: $1" >&2
        echo "Use --help for usage information"
        exit 1
        ;;
esac
```

### Pattern Matching in Case

```bash
# Glob patterns
case "$input" in
    [0-9])
        echo "Single digit"
        ;;
    [0-9][0-9])
        echo "Two digits"
        ;;
    [0-9]*)
        echo "Starts with digit"
        ;;
    *[!0-9]*)
        echo "Contains non-digit"
        ;;
esac

# Multiple patterns with |
case "$fruit" in
    apple|pear|cherry)
        echo "Pome or stone fruit"
        ;;
    banana|plantain)
        echo "Tropical fruit"
        ;;
    *)
        echo "Other fruit"
        ;;
esac
```

---

## 8. Loops

### For Loops

```bash
# Iterate over list
for item in apple banana cherry; do
    echo "Fruit: $item"
done

# Iterate over array
fruits=("apple" "banana" "cherry")
for fruit in "${fruits[@]}"; do
    echo "Fruit: $fruit"
done

# Iterate over files
for file in *.txt; do
    # Check if glob matched anything
    [[ -e $file ]] || continue
    echo "Processing: $file"
done

# C-style for loop
for ((i=0; i<10; i++)); do
    echo "Count: $i"
done

# Iterate over range (bash 4.0+)
for i in {1..10}; do
    echo "Number: $i"
done

# With step
for i in {0..100..10}; do
    echo "Number: $i"
done
```

### While Loops

```bash
# Basic while loop
count=0
while [[ $count -lt 5 ]]; do
    echo "Count: $count"
    ((count++))
done

# Read file line by line
while read -r line; do
    echo "Line: $line"
done < file.txt

# Infinite loop
while true; do
    echo "Press Ctrl+C to stop"
    sleep 1
done

# Process command output
while read -r filename; do
    echo "Processing: $filename"
done < <(find . -name "*.txt")
```

### Until Loops

```bash
# Runs until condition becomes true
count=0
until [[ $count -ge 5 ]]; do
    echo "Count: $count"
    ((count++))
done

# Wait for file to appear
until [[ -f /tmp/ready ]]; do
    echo "Waiting for ready signal..."
    sleep 1
done
```

### Loop Control

```bash
# break: exit loop immediately
for i in {1..10}; do
    if [[ $i -eq 5 ]]; then
        break
    fi
    echo "$i"
done
# Output: 1 2 3 4

# continue: skip to next iteration
for i in {1..10}; do
    if [[ $((i % 2)) -eq 0 ]]; then
        continue
    fi
    echo "$i"
done
# Output: 1 3 5 7 9

# Nested loops with break/continue
for outer in {1..3}; do
    for inner in {1..3}; do
        if [[ $inner -eq 2 ]]; then
            continue
        fi
        echo "Outer: $outer, Inner: $inner"
    done
done
```

---

## Practice Exercises

### Exercise 1: Input Validation

Write a function that validates a version string (e.g., "1.2.3"):

```bash
validate_version() {
    local version="$1"
    # Your code here
}

# Should return 0 for valid, 1 for invalid
validate_version "1.2.3"    # valid
validate_version "1.2"      # invalid
validate_version "1.2.3.4"  # invalid
validate_version "abc"      # invalid
```

<details>
<summary>Solution</summary>

```bash
validate_version() {
    local version="$1"
    
    # Check if matches semantic version pattern
    if [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        return 0
    else
        return 1
    fi
}

# Test
if validate_version "1.2.3"; then
    echo "Valid version"
else
    echo "Invalid version"
fi
```
</details>

### Exercise 2: File Type Categorizer

Write a script that categorizes files by extension:

```bash
categorize_file() {
    local filename="$1"
    # Your code here
    # Should echo: "image", "video", "document", "code", or "other"
}
```

<details>
<summary>Solution</summary>

```bash
categorize_file() {
    local filename="$1"
    
    case "$filename" in
        *.jpg|*.jpeg|*.png|*.gif|*.bmp|*.svg)
            echo "image"
            ;;
        *.mp4|*.avi|*.mov|*.mkv|*.flv)
            echo "video"
            ;;
        *.pdf|*.doc|*.docx|*.txt|*.md)
            echo "document"
            ;;
        *.sh|*.bash|*.py|*.js|*.ts|*.java|*.c|*.cpp)
            echo "code"
            ;;
        *)
            echo "other"
            ;;
    esac
}

# Test
categorize_file "photo.jpg"      # image
categorize_file "script.sh"      # code
categorize_file "data.unknown"   # other
```
</details>

### Exercise 3: Countdown Timer

Write a countdown timer that takes seconds as an argument:

```bash
# Usage: countdown 10
countdown() {
    # Your code here
}
```

<details>
<summary>Solution</summary>

```bash
countdown() {
    local seconds="$1"
    
    # Validate input
    if ! [[ $seconds =~ ^[0-9]+$ ]]; then
        echo "Error: Argument must be a positive integer" >&2
        return 1
    fi
    
    while [[ $seconds -gt 0 ]]; do
        echo "Time remaining: $seconds seconds"
        sleep 1
        ((seconds--))
    done
    
    echo "Time's up!"
}

countdown 10
```
</details>

---

## Real-World Problem: Backup Script Input Validation

Create an input validation system for a backup script that accepts three arguments:

1. **Backup type**: must be one of `full`, `incremental`, or `differential`
2. **Destination path**: must be a writable directory (create if doesn't exist)
3. **Retention days** (optional): must be a positive integer if provided

### Requirements:

- Print specific error messages for each validation failure
- Exit with code 1 if validation fails
- Exit with code 0 if all validations pass
- Create destination directory if it doesn't exist
- If retention is not provided, default to 30 days

### Usage:

```bash
./backup_validate.sh <type> <destination> [retention_days]

# Examples:
./backup_validate.sh full /backup
./backup_validate.sh incremental /backup 60
./backup_validate.sh invalid /backup     # Should fail
./backup_validate.sh full /readonly      # Should fail if not writable
```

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

# Color codes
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

show_usage() {
    cat << EOF
Usage: $0 <type> <destination> [retention_days]

Arguments:
    type            Backup type: full, incremental, or differential
    destination     Destination directory path
    retention_days  Number of days to retain backups (default: 30)

Examples:
    $0 full /backup
    $0 incremental /backup 60
EOF
}

# Check argument count
if [[ $# -lt 2 || $# -gt 3 ]]; then
    error "Invalid number of arguments"
    show_usage
    exit 1
fi

# Parse arguments
backup_type="$1"
destination="$2"
retention_days="${3:-30}"

# Validation flag
validation_failed=false

# Validate backup type
case "$backup_type" in
    full|incremental|differential)
        success "Backup type '$backup_type' is valid"
        ;;
    *)
        error "Invalid backup type: '$backup_type'"
        error "Must be one of: full, incremental, differential"
        validation_failed=true
        ;;
esac

# Validate destination path
if [[ ! -e "$destination" ]]; then
    warn "Destination directory does not exist: $destination"
    echo "Attempting to create directory..."
    
    if mkdir -p "$destination" 2>/dev/null; then
        success "Created directory: $destination"
    else
        error "Failed to create destination directory: $destination"
        validation_failed=true
    fi
elif [[ ! -d "$destination" ]]; then
    error "Destination exists but is not a directory: $destination"
    validation_failed=true
fi

# Check if destination is writable
if [[ -d "$destination" ]]; then
    if [[ ! -w "$destination" ]]; then
        error "Destination directory is not writable: $destination"
        validation_failed=true
    else
        success "Destination directory is writable: $destination"
    fi
fi

# Validate retention days
if ! [[ $retention_days =~ ^[0-9]+$ ]]; then
    error "Retention days must be a positive integer, got: $retention_days"
    validation_failed=true
elif [[ $retention_days -lt 1 ]]; then
    error "Retention days must be at least 1, got: $retention_days"
    validation_failed=true
else
    success "Retention period: $retention_days days"
fi

# Exit if validation failed
if [[ $validation_failed == true ]]; then
    echo ""
    error "Validation failed"
    exit 1
fi

# All validations passed
echo ""
success "All validations passed!"
echo ""
echo "Backup Configuration:"
echo "  Type: $backup_type"
echo "  Destination: $destination"
echo "  Retention: $retention_days days"
echo ""

exit 0
```

**Test cases:**

```bash
# Valid cases
./backup_validate.sh full /tmp/backup
./backup_validate.sh incremental /tmp/backup 60

# Invalid backup type
./backup_validate.sh invalid /tmp/backup

# Invalid retention
./backup_validate.sh full /tmp/backup abc
./backup_validate.sh full /tmp/backup -5

# Not enough arguments
./backup_validate.sh full

# Test with spaces in path
./backup_validate.sh full "/tmp/my backup" 30
```
</details>

---

## Key Takeaways

1. **Use `[[ ]]` for conditionals** - It's more powerful and consistent than `[ ]`
2. **Pattern matching** - Use glob patterns and regex for flexible string matching
3. **File tests** - Know your file test operators (`-f`, `-d`, `-r`, `-w`, `-x`, etc.)
4. **Case statements** - Perfect for matching against multiple patterns
5. **Quote variables** - Even in `[[ ]]`, quoting is good practice
6. **Short-circuit evaluation** - Use `&&` and `||` for concise conditional execution
7. **Loop control** - `break` and `continue` give you fine-grained control

---

## Common Pitfalls

### Pitfall 1: Using `[ ]` Instead of `[[ ]]`

```bash
# Dangerous with [ ]
var="value with spaces"
[ $var = "value with spaces" ]  # Error: too many arguments

# Safe with [[ ]]
[[ $var == "value with spaces" ]]  # Works fine
```

### Pitfall 2: Confusing String and Numeric Comparisons

```bash
# Wrong: string comparison on numbers
[[ "10" > "9" ]]   # False! (lexicographic: "10" < "9")

# Right: numeric comparison
[[ 10 -gt 9 ]]     # True
((10 > 9))         # True (arithmetic context)
```

### Pitfall 3: Forgetting Quotes in File Tests (edge case)

```bash
# Can fail if variable contains special characters
file="test[1].txt"
[[ -f $file ]]  # Might interpret [1] as pattern

# Safer (though [[ ]] usually handles it)
[[ -f "$file" ]]
```

### Pitfall 4: Not Handling Loop with No Matches

```bash
# Fails if no .txt files exist
for file in *.txt; do
    process "$file"  # Tries to process literal "*.txt"
done

# Correct: check if glob matched
for file in *.txt; do
    [[ -e $file ]] || continue
    process "$file"
done
```

---

## Additional Resources

- [Bash Conditional Expressions](https://www.gnu.org/software/bash/manual/html_node/Bash-Conditional-Expressions.html)
- [Test Constructs](http://mywiki.wooledge.org/BashGuide/TestsAndConditionals)
- [Pattern Matching](http://mywiki.wooledge.org/glob)
- [Bash Loops](http://mywiki.wooledge.org/BashGuide/Loops)

---

## Module 1 Complete!

Congratulations! You've completed Module 1: Foundations. You now have the essential building blocks for writing robust bash scripts.

### What You've Learned:

- Script structure and safety flags
- Variables, quoting, and parameter expansion
- Control flow with conditionals and loops

### What's Next:

Module 2 will cover functions and composition patterns, teaching you how to build reusable, testable, and maintainable bash code.

---

[← Lesson 1.2: Variables, Quoting & Parameter Expansion](./lesson-1.2-variables-quoting.md)

[← Back to Module 1 Overview](./module-1-foundations.md)
