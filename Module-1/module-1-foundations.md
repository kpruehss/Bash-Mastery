# Module 1: Foundations

**Duration:** ~2.5 hours  
**Goal:** Master the fundamentals of bash scripting - script structure, variables, control flow, and quoting rules.

## Overview

This module establishes the foundation for writing reliable, production-ready bash scripts. You'll learn the critical building blocks that prevent common bugs and make scripts maintainable.

## Learning Objectives

By the end of this module, you will be able to:

- Write properly structured bash scripts with appropriate safety flags
- Handle variables, strings, and arrays correctly with proper quoting
- Understand and leverage parameter expansion for string manipulation
- Implement robust control flow with conditionals and loops
- Debug and troubleshoot common bash pitfalls

## Module Structure

### Lesson 1.1: Bash Basics & Script Structure (45 min)
Learn how to structure scripts for reliability, understand exit codes, and make scripts fail predictably.

**Key Skills:**
- Shebang lines and script portability
- Safety flags: `set -euo pipefail`
- Exit codes and error handling
- Basic I/O operations

**Problem:** Fix a deployment script that fails silently

---

### Lesson 1.2: Variables, Quoting & Parameter Expansion (60 min)
Master the art of working with variables, strings, and arrays - the source of most bash bugs.

**Key Skills:**
- Variable scoping and assignment
- The three types of quoting
- Parameter expansion techniques
- String manipulation without external tools
- Arrays (indexed and associative)

**Problem:** Build a configuration loader with validation

---

### Lesson 1.3: Control Flow (45 min)
Implement sophisticated logic with conditionals and loops while avoiding common pitfalls.

**Key Skills:**
- Modern conditional syntax with `[[ ]]`
- File tests and comparisons
- Case statements for multiple conditions
- Loops and loop control
- Short-circuit evaluation

**Problem:** Create an input validation system for a backup script

---

## Prerequisites

- Basic command-line familiarity (navigating directories, running commands)
- A Unix-like environment (Linux, macOS, or WSL on Windows)
- Bash version 4.0 or higher (check with `bash --version`)

## Setup

Before starting, ensure you have:

```bash
# Check bash version (should be 4.0+)
bash --version

# Install shellcheck (optional but recommended)
# macOS:
brew install shellcheck

# Ubuntu/Debian:
sudo apt-get install shellcheck

# Create a workspace for exercises
mkdir -p ~/bash-mastery/module-1
cd ~/bash-mastery/module-1
```

## Module Philosophy

### Fail Fast, Fail Loud
Scripts should stop immediately when something goes wrong, not silently continue with bad data.

### Quote Everything
When in doubt, use double quotes. This prevents 90% of bash bugs related to word splitting and globbing.

### Test Thoroughly
Use `[[ ]]` for conditionals - it's more powerful and consistent than the old `[ ]` syntax.

### Composition Over Complexity
Break scripts into small, testable functions that do one thing well.

---

## Navigation

- [Lesson 1.1: Bash Basics & Script Structure →](./lesson-1.1-bash-basics.md)
- [Lesson 1.2: Variables, Quoting & Parameter Expansion →](./lesson-1.2-variables-quoting.md)
- [Lesson 1.3: Control Flow →](./lesson-1.3-control-flow.md)

---

## Quick Reference

### Essential Commands for This Module

```bash
set -euo pipefail    # Safety flags
echo "$variable"     # Print with proper quoting
printf "%s\n" "$var" # Safer printing
read -r variable     # Read input safely
[[ condition ]]      # Modern conditional test
```

### Common Pitfalls to Avoid

1. **Unquoted variables** - Always quote: `"$var"` not `$var`
2. **Ignoring exit codes** - Use `set -e` or check explicitly
3. **Using `[ ]` instead of `[[ ]]`** - Modern syntax is better
4. **Word splitting issues** - Quote everything by default
5. **Not using `local`** - Variables in functions should be local

---

Ready to begin? Start with [Lesson 1.1: Bash Basics & Script Structure](./lesson-1.1-bash-basics.md)
