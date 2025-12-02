# Lesson 2.2: Higher-Order Patterns & Pipelines

**Duration:** 60 minutes  
**Difficulty:** Intermediate

## Learning Objectives

By the end of this lesson, you will:
- Implement map/filter/reduce patterns in bash
- Build composable pipeline functions
- Use process substitution effectively
- Create higher-order functions that accept callbacks

---

## 1. Functional Programming Concepts in Bash

While bash isn't a functional language, we can apply functional principles:

- **Pure functions:** Same input → same output, no side effects
- **Composition:** Combine small functions to build complex behavior
- **Immutability:** Prefer creating new values over modifying existing ones
- **Higher-order functions:** Functions that accept functions as arguments

---

## 2. Map Pattern

Transform each element in a collection.

### Basic Map Implementation

```bash
# Map: Apply function to each element
map() {
    local func=$1
    shift
    
    for item in "$@"; do
        "$func" "$item"
    done
}

# Example transformation function
double() {
    echo $(($1 * 2))
}

uppercase() {
    echo "${1^^}"
}

# Usage
map double 1 2 3 4 5
# Output: 2 4 6 8 10

map uppercase apple banana cherry
# Output: APPLE BANANA CHERRY
```

### Map with Array Input/Output

```bash
map_array() {
    local func=$1
    shift
    local -a input=("$@")
    local -a output=()
    
    for item in "${input[@]}"; do
        output+=("$("$func" "$item")")
    done
    
    # Return as array (one per line)
    printf '%s\n' "${output[@]}"
}

# Capture into array
mapfile -t doubled < <(map_array double 1 2 3 4 5)
echo "${doubled[@]}"    # 2 4 6 8 10
```

### Practical Map Example

```bash
# Transform filenames
add_timestamp() {
    local filename=$1
    local basename="${filename%.*}"
    local ext="${filename##*.}"
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)
    
    echo "${basename}_${timestamp}.${ext}"
}

# Process multiple files
files=("report.pdf" "data.csv" "image.png")
mapfile -t timestamped < <(map_array add_timestamp "${files[@]}")

for file in "${timestamped[@]}"; do
    echo "$file"
done
# Output:
# report_20240115_143045.pdf
# data_20240115_143045.csv
# image_20240115_143045.png
```

---

## 3. Filter Pattern

Select elements that match a condition.

### Basic Filter Implementation

```bash
# Filter: Keep elements that pass predicate
filter() {
    local predicate=$1
    shift
    
    for item in "$@"; do
        if "$predicate" "$item"; then
            echo "$item"
        fi
    done
}

# Predicate functions return 0 for true, 1 for false
is_even() {
    (($1 % 2 == 0))
}

is_positive() {
    (($1 > 0))
}

# Usage
filter is_even 1 2 3 4 5 6
# Output: 2 4 6

filter is_positive -2 -1 0 1 2
# Output: 1 2
```

### String Filter Example

```bash
# Filter files by extension
has_extension() {
    local file=$1
    local ext=$2
    [[ "$file" == *."$ext" ]]
}

# Create predicate with fixed extension
is_txt_file() {
    has_extension "$1" "txt"
}

is_log_file() {
    has_extension "$1" "log"
}

# Usage
files=(document.txt readme.md server.log app.log data.txt)
mapfile -t txt_files < <(filter is_txt_file "${files[@]}")
echo "Text files: ${txt_files[*]}"
# Output: document.txt data.txt
```

---

## 4. Reduce Pattern

Combine all elements into a single value.

### Basic Reduce Implementation

```bash
# Reduce: Fold elements using accumulator
reduce() {
    local func=$1
    local accumulator=$2
    shift 2
    
    for item in "$@"; do
        accumulator=$("$func" "$accumulator" "$item")
    done
    
    echo "$accumulator"
}

# Reducer functions take accumulator and item
add() {
    echo $(($1 + $2))
}

multiply() {
    echo $(($1 * $2))
}

# Usage
reduce add 0 1 2 3 4 5
# Output: 15

reduce multiply 1 1 2 3 4 5
# Output: 120
```

### String Reduce Example

```bash
# Concatenate with separator
join_with() {
    local separator=$1
    local accumulator=$2
    local item=$3
    
    if [[ -z "$accumulator" ]]; then
        echo "$item"
    else
        echo "${accumulator}${separator}${item}"
    fi
}

# Create specialized joiner
join_with_comma() {
    join_with "," "$1" "$2"
}

# Usage
reduce join_with_comma "" apple banana cherry
# Output: apple,banana,cherry
```

---

## 5. Composing Map, Filter, Reduce

### Pipeline Composition

```bash
# Process numbers: filter evens, double them, sum them
numbers=(1 2 3 4 5 6 7 8 9 10)

# Step 1: Filter even numbers
mapfile -t evens < <(filter is_even "${numbers[@]}")

# Step 2: Double them
mapfile -t doubled < <(map_array double "${evens[@]}")

# Step 3: Sum them
sum=$(reduce add 0 "${doubled[@]}")

echo "Sum of doubled evens: $sum"
# Evens: 2 4 6 8 10
# Doubled: 4 8 12 16 20
# Sum: 60
```

### Practical Example: Log Processing

```bash
#!/usr/bin/env bash

# Predicates
is_error() {
    [[ "$1" =~ ERROR ]]
}

is_recent() {
    local log_line=$1
    local timestamp
    timestamp=$(echo "$line" | grep -oP '\d{4}-\d{2}-\d{2}')
    # Check if from today (simplified)
    [[ "$timestamp" == "$(date +%Y-%m-%d)" ]]
}

# Transformations
extract_message() {
    echo "$1" | sed 's/.*ERROR: //'
}

# Process log file
process_logs() {
    local logfile=$1
    
    # Read lines into array
    mapfile -t lines < "$logfile"
    
    # Filter: only errors
    mapfile -t errors < <(filter is_error "${lines[@]}")
    
    # Filter: only recent
    mapfile -t recent_errors < <(filter is_recent "${errors[@]}")
    
    # Transform: extract messages
    mapfile -t messages < <(map_array extract_message "${recent_errors[@]}")
    
    # Output
    echo "Found ${#messages[@]} recent errors:"
    printf '  - %s\n' "${messages[@]}"
}
```

---

## 6. Higher-Order Functions

Functions that accept other functions as arguments.

### Retry with Custom Logic

```bash
retry_until() {
    local predicate=$1
    local max_attempts=$2
    shift 2
    local command=("$@")
    
    local attempt=1
    while ((attempt <= max_attempts)); do
        local result
        if result=$("${command[@]}" 2>&1); then
            if "$predicate" "$result"; then
                echo "$result"
                return 0
            fi
        fi
        
        ((attempt++))
        sleep 1
    done
    
    return 1
}

# Predicates
is_json() {
    echo "$1" | jq empty 2>/dev/null
}

contains_success() {
    [[ "$1" =~ success ]]
}

# Usage
retry_until is_json 5 curl -s "https://api.example.com/status"
```

### Apply Function to File Contents

```bash
process_file_with() {
    local func=$1
    local file=$2
    
    while IFS= read -r line; do
        "$func" "$line"
    done < "$file"
}

# Example processors
print_uppercase() {
    echo "${1^^}"
}

add_line_numbers() {
    echo "$line_num: $1"
    ((line_num++))
}

# Usage
line_num=1
process_file_with add_line_numbers "input.txt"
```

---

## 7. Process Substitution

Process substitution allows command output to appear as a file.

### Basic Syntax

```bash
# <(command) - creates a temporary file descriptor

# Compare output of two commands
diff <(ls dir1) <(ls dir2)

# Feed multiple inputs
paste <(seq 1 5) <(seq 10 14)
# Output:
# 1    10
# 2    11
# 3    12
# 4    13
# 5    14
```

### Practical Examples

```bash
# Read from multiple sources simultaneously
while IFS= read -r line1 && IFS= read -r line2 <&3; do
    echo "File1: $line1 | File2: $line2"
done < file1.txt 3< file2.txt

# Process command output as file
while IFS= read -r line; do
    echo "Process: $line"
done < <(ps aux | grep bash)

# Multiple process substitutions
join <(sort file1.txt) <(sort file2.txt)
```

### Building Complex Pipelines

```bash
# Extract and process data from multiple sources
process_sources() {
    local source1=$1
    local source2=$2
    
    # Join data from two sources, process, and sort
    join -t ',' \
        <(cat "$source1" | sort -t ',' -k1) \
        <(cat "$source2" | sort -t ',' -k1) \
        | while IFS=',' read -r key val1 val2; do
            echo "$key: $((val1 + val2))"
        done \
        | sort -t ':' -k2 -n
}
```

---

## 8. Command Substitution

Capture command output in variables.

### Modern Syntax: `$(command)`

```bash
# Preferred syntax
current_date=$(date +%Y-%m-%d)
file_count=$(ls -1 | wc -l)
username=$(whoami)

# Nested substitution
backup_name="backup_$(hostname)_$(date +%Y%m%d).tar.gz"
```

### Backticks: `` `command` `` (Avoid)

```bash
# Old syntax - harder to nest, harder to read
current_date=`date +%Y-%m-%d`

# Difficult to nest
backup_name="backup_`hostname`_`date +%Y%m%d`.tar.gz"
```

### Capturing with Error Handling

```bash
# Capture stdout and stderr separately
output=$(command 2>&1)
status=$?

# Capture only if successful
if output=$(complex_command 2>&1); then
    echo "Success: $output"
else
    echo "Failed: $output"
    exit 1
fi
```

---

## 9. Building Reusable Pipelines

### Pipeline Functions

```bash
# Extract field from CSV
extract_field() {
    local field_num=$1
    cut -d ',' -f "$field_num"
}

# Filter by pattern
filter_lines() {
    local pattern=$1
    grep -E "$pattern"
}

# Count unique
count_unique() {
    sort | uniq -c | sort -rn
}

# Take first N
take() {
    local n=$1
    head -n "$n"
}

# Pretty print counts
format_counts() {
    while read -r count item; do
        printf "%5d - %s\n" "$count" "$item"
    done
}
```

### Composing the Pipeline

```bash
# Find top 10 IPs with 404 errors
analyze_access_log() {
    local logfile=$1
    
    cat "$logfile" \
        | filter_lines '404' \
        | extract_field 1 \
        | count_unique \
        | take 10 \
        | format_counts
}

# Or more explicitly
analyze_access_log_v2() {
    local logfile=$1
    
    # Each step is clear and testable
    local errors
    errors=$(cat "$logfile" | filter_lines '404')
    
    local ips
    ips=$(echo "$errors" | extract_field 1)
    
    local counted
    counted=$(echo "$ips" | count_unique)
    
    local top_10
    top_10=$(echo "$counted" | take 10)
    
    echo "$top_10" | format_counts
}
```

---

## 10. Currying and Partial Application

Create specialized functions from general ones.

```bash
# General function
filter_by_field() {
    local field=$1
    local pattern=$2
    awk -F ',' -v field="$field" -v pattern="$pattern" \
        '$field ~ pattern { print }'
}

# Create specialized versions (currying)
make_field_filter() {
    local field=$1
    local func_name="filter_by_${field}"
    
    eval "
    ${func_name}() {
        filter_by_field $field \"\$1\"
    }
    "
}

# Create specialized filters
make_field_filter 1  # Creates filter_by_1
make_field_filter 2  # Creates filter_by_2

# Usage
echo "$csv_data" | filter_by_1 "ERROR"
echo "$csv_data" | filter_by_2 "^192"
```

---

## Real-World Problem

**Scenario:** Build a log analysis tool that processes web server access logs. Create composable functions that can be piped together to answer questions like: "What are the top 10 IP addresses that received 404 errors in the last hour?"

**Your Task:** Create `log_analyzer.sh`

**Log Format:**
```
192.168.1.100 2024-01-15T14:30:45 GET /api/users 200 1234
192.168.1.101 2024-01-15T14:31:12 POST /api/login 401 432
192.168.1.102 2024-01-15T14:32:05 GET /missing 404 256
```

**Requirements:**

1. **Function: `filter_by_status`** - Filter lines matching status code
2. **Function: `extract_field`** - Extract field by number (1=IP, 2=timestamp, etc.)
3. **Function: `count_unique`** - Count unique values and sort by frequency
4. **Function: `top_n`** - Take top N results
5. **Function: `filter_by_time`** - Filter logs from last N minutes
6. These should be composable via pipes

**Test Cases:**

```bash
# Find top 5 IPs with 404 errors
./log_analyzer.sh access.log filter_by_status 404 \
    | extract_field 1 | count_unique | top_n 5

# Find top 10 requested paths in last hour
./log_analyzer.sh access.log filter_by_time 60 \
    | extract_field 4 | count_unique | top_n 10

# Count errors by status code
./log_analyzer.sh access.log filter_by_status '^[45]' \
    | extract_field 5 | count_unique
```

### Solution Template

```bash
#!/usr/bin/env bash

set -euo pipefail

# TODO: Implement filter_by_status
filter_by_status() {
    local status=$1
    # TODO
}

# TODO: Implement extract_field
extract_field() {
    local field_num=$1
    # TODO
}

# TODO: Implement count_unique
count_unique() {
    # TODO
}

# TODO: Implement top_n
top_n() {
    local n=$1
    # TODO
}

# TODO: Implement filter_by_time
filter_by_time() {
    local minutes=$1
    # TODO
}

# Main pipeline orchestration
main() {
    local logfile=$1
    shift
    
    # Start pipeline with log file content
    # Allow user to pipe through functions
    # TODO
}

main "$@"
```

---

## Practice Exercises

1. **Data Pipeline:** Build a CSV processor with `select_columns`, `filter_rows`, `sort_by_column`, `aggregate` functions.

2. **File Processor:** Create `find_files`, `filter_by_size`, `filter_by_date`, `process_each` that compose via pipes.

3. **Text Transformer:** Build `trim`, `normalize_whitespace`, `remove_empty_lines`, `add_line_numbers` that work in pipelines.

4. **Async Processor:** Create a parallel map function that processes items concurrently while maintaining order.

---

## Key Takeaways

✅ Map transforms each element independently  
✅ Filter selects elements matching a condition  
✅ Reduce combines elements into a single value  
✅ Process substitution `<()` makes commands appear as files  
✅ Command substitution `$()` captures output  
✅ Small, composable functions are more maintainable  
✅ Higher-order functions enable powerful abstractions  

---

## Next Lesson

In Lesson 3.1, you'll master stream processing with pipes, redirection, and here documents—the foundation of Unix-style data processing.

## Additional Resources

- [Process Substitution](https://www.gnu.org/software/bash/manual/html_node/Process-Substitution.html)
- [Command Substitution](https://www.gnu.org/software/bash/manual/html_node/Command-Substitution.html)
