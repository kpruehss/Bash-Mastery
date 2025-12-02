# Lesson 2.1: Functions & Local Scope

**Duration:** 45 minutes  
**Difficulty:** Intermediate

## Learning Objectives

By the end of this lesson, you will:
- Write reusable functions with proper scoping
- Handle function arguments effectively
- Understand return values vs exit codes
- Compose functions for maintainable code

---

## 1. Function Definition

### Basic Syntax

```bash
# Method 1: function keyword (bash-specific)
function greet() {
    echo "Hello, World!"
}

# Method 2: POSIX-compatible (preferred)
greet() {
    echo "Hello, World!"
}

# Calling the function
greet    # No parentheses needed
```

**Best Practice:** Use POSIX syntax (`name() { }`) for better compatibility.

---

## 2. Function Arguments

Functions access arguments through positional parameters, just like scripts.

```bash
greet() {
    local name=$1
    echo "Hello, $name!"
}

greet "Alice"              # Hello, Alice!
greet "Bob"                # Hello, Bob!

# Multiple arguments
full_greeting() {
    local first=$1
    local last=$2
    echo "Hello, $first $last!"
}

full_greeting "Alice" "Smith"    # Hello, Alice Smith!
```

### Working with All Arguments

```bash
# Using $@ - each argument as separate word
process_files() {
    echo "Processing ${#@} files:"
    for file in "$@"; do
        echo "  - $file"
    done
}

process_files file1.txt file2.txt file3.txt

# Forwarding arguments to another command
run_with_logging() {
    echo "[$(date)] Running: $*"
    "$@"  # Execute all arguments as a command
}

run_with_logging ls -la /tmp
```

### Argument Validation

```bash
deploy() {
    if [[ $# -lt 2 ]]; then
        echo "Usage: deploy <environment> <version>" >&2
        return 1
    fi
    
    local env=$1
    local version=$2
    
    echo "Deploying $version to $env"
}
```

---

## 3. Local vs Global Scope

### The Critical Importance of `local`

```bash
# BAD: Modifies global variable
counter=0

increment_bad() {
    counter=$((counter + 1))    # Modifies global!
}

increment_bad
echo $counter    # 1 - global was modified

# GOOD: Uses local variable
counter=0

increment_good() {
    local counter=$1
    counter=$((counter + 1))
    echo $counter
}

result=$(increment_good $counter)
echo $counter    # Still 0 - global unchanged
echo $result     # 1 - returned value
```

### Why Local Matters

```bash
#!/usr/bin/env bash

# Global configuration
timeout=30

connect_to_service() {
    # BUG: Forgot 'local', overwrites global timeout!
    timeout=5
    
    # ... connection logic ...
}

connect_to_service

# Now global timeout is 5 instead of 30!
echo "Timeout: $timeout"    # 5 (BAD!)
```

**Best Practice:** Always use `local` for function variables.

---

## 4. Return Values vs Exit Codes

### Exit Codes (0-255)

```bash
# Return exit code (success/failure)
check_file() {
    local file=$1
    
    if [[ -f "$file" ]]; then
        return 0    # Success
    else
        return 1    # Failure
    fi
}

# Use in conditionals
if check_file "config.txt"; then
    echo "File exists"
fi
```

### Returning Data (stdout)

```bash
# Return data via stdout
get_timestamp() {
    date +%Y-%m-%d_%H-%M-%S
}

# Capture output
timestamp=$(get_timestamp)
echo "Backup_$timestamp.tar.gz"

# Return multiple values (as lines)
get_db_config() {
    echo "localhost"
    echo "5432"
    echo "mydb"
}

# Capture into array
mapfile -t config < <(get_db_config)
echo "Host: ${config[0]}"
echo "Port: ${config[1]}"
echo "DB: ${config[2]}"
```

### Combining Both Patterns

```bash
# Return data via stdout, status via exit code
parse_json() {
    local json=$1
    local key=$2
    
    if ! command -v jq &>/dev/null; then
        echo "Error: jq not installed" >&2
        return 1
    fi
    
    local value
    if ! value=$(echo "$json" | jq -r ".$key"); then
        echo "Error: Failed to parse JSON" >&2
        return 1
    fi
    
    echo "$value"
    return 0
}

# Use it
if result=$(parse_json "$data" "username"); then
    echo "Username: $result"
else
    echo "Parse failed"
fi
```

---

## 5. Function Composition Patterns

### Building Blocks

```bash
# Small, focused functions
is_valid_email() {
    local email=$1
    [[ "$email" =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]
}

is_valid_port() {
    local port=$1
    [[ "$port" =~ ^[0-9]+$ ]] && ((port >= 1 && port <= 65535))
}

# Compose them
validate_config() {
    local email=$1
    local port=$2
    
    if ! is_valid_email "$email"; then
        echo "Invalid email: $email" >&2
        return 1
    fi
    
    if ! is_valid_port "$port"; then
        echo "Invalid port: $port" >&2
        return 1
    fi
    
    return 0
}

# Use composition
if validate_config "user@example.com" "8080"; then
    echo "Config valid"
fi
```

### Pipeline Pattern

```bash
# Each function transforms input
normalize_string() {
    local str=$1
    # Convert to lowercase, remove special chars
    echo "$str" | tr '[:upper:]' '[:lower:]' | tr -cd '[:alnum:]_-'
}

truncate_string() {
    local str=$1
    local max_length=${2:-50}
    
    if [[ ${#str} -gt $max_length ]]; then
        echo "${str:0:$max_length}..."
    else
        echo "$str"
    fi
}

# Compose in pipeline
process_filename() {
    local filename=$1
    local normalized
    
    normalized=$(normalize_string "$filename")
    truncate_string "$normalized" 30
}

result=$(process_filename "My Document (2024)!.txt")
echo "$result"    # my_document_2024.txt
```

### Higher-Order Function Pattern (Callbacks)

```bash
# Function that accepts another function as argument
retry_with_backoff() {
    local max_attempts=$1
    local base_delay=$2
    shift 2
    local command=("$@")
    
    local attempt=1
    local delay=$base_delay
    
    while ((attempt <= max_attempts)); do
        if "${command[@]}"; then
            return 0
        fi
        
        echo "Attempt $attempt failed, retrying in ${delay}s..." >&2
        sleep "$delay"
        
        ((attempt++))
        ((delay *= 2))
    done
    
    return 1
}

# Use it with different commands
fetch_data() {
    curl -sf "https://api.example.com/data"
}

retry_with_backoff 5 1 fetch_data
```

---

## 6. Error Handling in Functions

### Defensive Function Design

```bash
safe_division() {
    local numerator=$1
    local denominator=$2
    
    # Validate arguments
    if [[ $# -ne 2 ]]; then
        echo "Error: Expected 2 arguments" >&2
        return 1
    fi
    
    # Check for division by zero
    if [[ "$denominator" -eq 0 ]]; then
        echo "Error: Division by zero" >&2
        return 2
    fi
    
    # Perform calculation
    echo $((numerator / denominator))
    return 0
}

# Handle errors explicitly
if result=$(safe_division 10 2); then
    echo "Result: $result"
else
    echo "Division failed with code $?"
fi
```

### Error Propagation

```bash
# Inner function
read_config_file() {
    local file=$1
    
    if [[ ! -f "$file" ]]; then
        echo "Config file not found: $file" >&2
        return 1
    fi
    
    cat "$file"
}

# Outer function propagates errors
load_configuration() {
    local config_dir=$1
    local config_file="$config_dir/app.conf"
    
    local content
    if ! content=$(read_config_file "$config_file"); then
        # Error already logged by read_config_file
        return 1
    fi
    
    echo "$content"
}

# Caller handles the error
if config=$(load_configuration "/etc/myapp"); then
    echo "Config loaded"
else
    echo "Failed to load config"
    exit 1
fi
```

---

## 7. Practical Function Library Pattern

### Creating a Library

```bash
# lib/logging.sh

# Log levels
readonly LOG_DEBUG=0
readonly LOG_INFO=1
readonly LOG_WARN=2
readonly LOG_ERROR=3

# Current log level (can be overridden)
: "${LOG_LEVEL:=$LOG_INFO}"

# Internal function for logging
_log() {
    local level=$1
    local level_name=$2
    local message=$3
    
    if ((level >= LOG_LEVEL)); then
        local timestamp
        timestamp=$(date '+%Y-%m-%d %H:%M:%S')
        echo "[$timestamp] [$level_name] $message" >&2
    fi
}

# Public API
log_debug() {
    _log $LOG_DEBUG "DEBUG" "$*"
}

log_info() {
    _log $LOG_INFO "INFO" "$*"
}

log_warn() {
    _log $LOG_WARN "WARN" "$*"
}

log_error() {
    _log $LOG_ERROR "ERROR" "$*"
}

# Set log level dynamically
set_log_level() {
    local level=$1
    
    case "$level" in
        DEBUG) LOG_LEVEL=$LOG_DEBUG ;;
        INFO)  LOG_LEVEL=$LOG_INFO ;;
        WARN)  LOG_LEVEL=$LOG_WARN ;;
        ERROR) LOG_LEVEL=$LOG_ERROR ;;
        *)
            echo "Invalid log level: $level" >&2
            return 1
            ;;
    esac
}
```

### Using the Library

```bash
#!/usr/bin/env bash

set -euo pipefail

# Source the library
source "lib/logging.sh"

# Set log level
set_log_level "DEBUG"

# Use logging functions
log_debug "Starting application"
log_info "Configuration loaded"
log_warn "Using default timeout"
log_error "Failed to connect to database"
```

---

## 8. Advanced Function Patterns

### Named Parameters (Using Associative Arrays)

```bash
create_user() {
    local -A params=()
    
    # Parse named parameters
    while [[ $# -gt 0 ]]; do
        case $1 in
            --username)
                params[username]=$2
                shift 2
                ;;
            --email)
                params[email]=$2
                shift 2
                ;;
            --role)
                params[role]=$2
                shift 2
                ;;
            *)
                echo "Unknown parameter: $1" >&2
                return 1
                ;;
        esac
    done
    
    # Use parameters with defaults
    local username=${params[username]:-}
    local email=${params[email]:-}
    local role=${params[role]:-user}
    
    echo "Creating user: $username ($email) with role: $role"
}

# Call with named parameters (in any order!)
create_user --email "alice@example.com" --username "alice" --role "admin"
```

### Memoization (Caching Function Results)

```bash
declare -A _fibonacci_cache

fibonacci() {
    local n=$1
    
    # Check cache
    if [[ -n "${_fibonacci_cache[$n]:-}" ]]; then
        echo "${_fibonacci_cache[$n]}"
        return 0
    fi
    
    # Calculate
    local result
    if ((n <= 1)); then
        result=$n
    else
        local a b
        a=$(fibonacci $((n - 1)))
        b=$(fibonacci $((n - 2)))
        result=$((a + b))
    fi
    
    # Cache result
    _fibonacci_cache[$n]=$result
    echo "$result"
}

# Much faster on second call
time fibonacci 30
time fibonacci 30
```

---

## Real-World Problem

**Scenario:** Create a logging utility library with functions for `log_info`, `log_warn`, `log_error`, and `log_debug`. Each should prefix messages with timestamps and log levels. Add a `set_log_level` function that controls which messages are displayed.

**Your Task:** Build `logging_lib.sh`

**Requirements:**

1. Four logging functions: `log_debug`, `log_info`, `log_warn`, `log_error`
2. Timestamps in format: `[2024-01-15 14:30:45]`
3. Log level filtering (DEBUG shows all, INFO hides debug, WARN hides info/debug, ERROR shows only errors)
4. `set_log_level` function to change the level dynamically
5. Info messages to stdout, warnings/errors to stderr
6. Debug messages should only appear when explicitly enabled

**Test Cases:**

```bash
source logging_lib.sh

# Test 1: Default level (INFO)
log_debug "This should not appear"
log_info "This should appear"
log_warn "This should appear as warning"
log_error "This should appear as error"

# Test 2: Change to DEBUG
set_log_level DEBUG
log_debug "Now this should appear"

# Test 3: Change to ERROR
set_log_level ERROR
log_info "This should not appear"
log_error "Only errors appear"
```

### Solution Template

```bash
#!/usr/bin/env bash
# logging_lib.sh

# TODO: Define log level constants

# TODO: Set default log level

# TODO: Internal logging function

# TODO: Public logging functions
log_debug() {
    # TODO
}

log_info() {
    # TODO
}

log_warn() {
    # TODO
}

log_error() {
    # TODO
}

# TODO: Set log level function
set_log_level() {
    # TODO
}
```

**Bonus Challenges:**

1. Add colored output (red for errors, yellow for warnings)
2. Add option to log to file in addition to console
3. Add `log_fatal` that logs and exits the script
4. Add structured logging (output as JSON)

---

## Practice Exercises

1. **Calculator Library:** Create functions for add, subtract, multiply, divide with proper error handling.

2. **String Utils:** Build functions like `trim`, `uppercase`, `lowercase`, `reverse`, `contains`.

3. **File Utils:** Create `file_exists`, `is_readable`, `is_writable`, `get_extension`, `change_extension`.

4. **Retry Logic:** Write a generic retry function that accepts a command and retries it with exponential backoff.

---

## Key Takeaways

✅ Always use `local` for function variables  
✅ Return exit codes (0-255) for success/failure  
✅ Return data via stdout (echo)  
✅ Validate function arguments at the start  
✅ Keep functions small and focused (single responsibility)  
✅ Compose small functions to build complex behavior  
✅ Use meaningful function names (verbs for actions)  

---

## Common Mistakes

```bash
# ❌ DON'T: Forget local keyword
my_function() {
    value="something"    # Modifies global!
}

# ❌ DON'T: Use return for data
my_function() {
    return 42           # Only returns exit code!
}

# ❌ DON'T: Ignore argument validation
my_function() {
    local file=$1       # What if $1 is empty?
    cat "$file"
}

# ✅ DO: Use local, echo for data, validate args
my_function() {
    local file=$1
    
    if [[ -z "$file" ]]; then
        echo "Error: file required" >&2
        return 1
    fi
    
    cat "$file"
}
```

---

## Next Lesson

In Lesson 2.2, you'll learn advanced composition patterns including higher-order functions, map/filter/reduce patterns, and building reusable pipelines—bringing functional programming concepts to bash.

## Additional Resources

- [Bash Functions](https://www.gnu.org/software/bash/manual/html_node/Shell-Functions.html)
- [Advanced Bash Scripting - Functions](https://tldp.org/LDP/abs/html/functions.html)
