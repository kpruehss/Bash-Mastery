# Bash Scripting Mastery Course

A comprehensive, hands-on curriculum designed to take you from bash fundamentals to writing production-ready scripts.

## 📚 Course Overview

This course consists of **7 modules** with **23 lessons** covering everything from basic script structure to building production-grade automation tools. Each lesson includes:

- **Clear learning objectives**
- **In-depth explanations with examples**
- **Real-world problems** that mirror actual development scenarios
- **Practice exercises** for reinforcement
- **Key takeaways** and common pitfalls to avoid

**Total Duration:** ~40 hours of focused learning  
**Prerequisites:** Basic command-line familiarity  
**Outcome:** Ability to write complex, production-ready bash scripts

---

## 🎯 Learning Philosophy

This course emphasizes:

1. **Functional patterns** - Composition, higher-order functions, pipelines
2. **Real-world applicability** - Every problem could happen in production
3. **Best practices** - From day one, learn to write maintainable code
4. **Progressive complexity** - Each lesson builds on previous concepts
5. **Hands-on learning** - You'll write code, not just read about it

---

## 📖 Course Structure

### Module 1: Foundations
Build a solid foundation in bash basics, variables, and control flow.

- **Lesson 1.1:** Bash Basics & Script Structure _(45 min)_
  - Shebang lines, exit codes, `set` options
  - **Problem:** Fix a broken deployment script that fails silently

- **Lesson 1.2:** Variables, Quoting & Parameter Expansion _(60 min)_
  - Variable scoping, quoting rules, string manipulation
  - **Problem:** Build a config loader with defaults and validation

- **Lesson 1.3:** Control Flow _(45 min)_
  - Conditionals, loops, case statements
  - **Problem:** Validate backup script inputs

### Module 2: Functions & Composition
Learn to write reusable, testable functions and compose them effectively.

- **Lesson 2.1:** Functions & Local Scope _(45 min)_
  - Function definition, arguments, return values
  - **Problem:** Create a logging utility library

- **Lesson 2.2:** Higher-Order Patterns & Pipelines _(60 min)_
  - Function composition, map/filter/reduce patterns
  - **Problem:** Build composable log analysis tools

### Module 3: Text Processing & Data Manipulation
Master the Unix text processing toolkit.

- **Lesson 3.1:** Stream Processing with Pipes _(60 min)_
  - stdin/stdout/stderr, redirection, pipelines
  - **Problem:** Log aggregation with color-coded output

- **Lesson 3.2:** Text Processing with sed & awk _(90 min)_
  - grep, sed, awk for field-based processing
  - **Problem:** Merge and normalize CSV reports from multiple sources

- **Lesson 3.3:** Regular Expressions Deep Dive _(60 min)_
  - BRE vs ERE, capture groups, practical patterns
  - **Problem:** Parse and sanitize mixed log formats

### Module 4: Process Management & System Interaction
Control processes, manage files, and understand execution contexts.

- **Lesson 4.1:** Process Control & Job Management _(60 min)_
  - Background processes, signals, trap handlers
  - **Problem:** Orchestrate concurrent tasks with dependencies

- **Lesson 4.2:** Working with Files & Directories _(45 min)_
  - File operations, find, xargs, file locking
  - **Problem:** Safe log rotation with locking

- **Lesson 4.3:** Subshells & Execution Context _(45 min)_
  - Subshells, environment variables, execution isolation
  - **Problem:** Build a safe script sandbox

### Module 5: Advanced Patterns
Write sophisticated error handling, CLIs, and parallel processing.

- **Lesson 5.1:** Error Handling & Debugging _(60 min)_
  - Stack traces, custom error handlers, debugging techniques
  - **Problem:** Implement error handling framework with retry logic

- **Lesson 5.2:** Parsing Arguments & Building CLIs _(60 min)_
  - getopts, subcommands, help text
  - **Problem:** Build a multi-subcommand CLI tool

- **Lesson 5.3:** Parallel Processing & Performance _(60 min)_
  - GNU parallel, xargs -P, named pipes
  - **Problem:** Parallel image processing pipeline

### Module 6: Integration & Real-World Patterns
Work with APIs, manage secrets, and integrate with CI/CD.

- **Lesson 6.1:** Working with APIs & JSON _(60 min)_
  - curl, jq, error handling, rate limiting
  - **Problem:** GitHub release automation

- **Lesson 6.2:** Security & Secrets Management _(45 min)_
  - Never hardcode secrets, AWS Secrets Manager integration
  - **Problem:** Secure database backup script

- **Lesson 6.3:** Testing & CI/CD Integration _(60 min)_
  - bats-core, shellcheck, mocking, coverage
  - **Problem:** Add comprehensive tests to deployment script

### Module 7: Production Readiness
Make scripts observable, distributable, and production-grade.

- **Lesson 7.1:** Observability & Monitoring _(45 min)_
  - Structured logging, metrics, health checks
  - **Problem:** Instrument batch processing script

- **Lesson 7.2:** Deployment & Distribution _(45 min)_
  - Portability, dependency checking, packaging
  - **Problem:** Create auto-updating CLI distribution

- **Lesson 7.3:** Final Project _(120 min)_
  - **Problem:** Build a complete CI/CD pipeline script
  - Comprehensive challenge integrating all concepts

---

## 🚀 Getting Started

### Option 1: Sequential Learning (Recommended)

Work through modules in order:

```bash
cd module1
# Start with lesson-1.1-bash-basics.md
```

Each lesson builds on previous concepts. Complete the real-world problem before moving to the next lesson.

### Option 2: Topic-Specific Learning

If you're already familiar with basics, jump to specific topics:

```bash
# For text processing
cd module3

# For parallel processing
cd module5
cat lesson-5.3-parallel-processing.md

# For security
cd module6
cat lesson-6.2-security-secrets.md
```

### Option 3: Problem-Driven Learning

Want to solve a specific problem? Find the most relevant lesson:

- **"I need to process CSV files"** → Module 3, Lesson 3.2
- **"I need to call APIs"** → Module 6, Lesson 6.1
- **"I need to run things in parallel"** → Module 5, Lesson 5.3
- **"I need to manage secrets"** → Module 6, Lesson 6.2
- **"I need to test my scripts"** → Module 6, Lesson 6.3

---

## 💡 Study Tips

### For Each Lesson

1. **Read the entire lesson** before writing code
2. **Type out examples** - don't copy/paste
3. **Experiment** - change parameters, break things, fix them
4. **Complete the real-world problem** before moving on
5. **Do the practice exercises** for reinforcement

### Best Practices from Day One

```bash
# Every script should start with:
#!/usr/bin/env bash
set -euo pipefail
```

This makes your scripts:
- **Portable** (`env` finds bash)
- **Safe** (`-e` exits on error)
- **Predictable** (`-u` catches undefined variables)
- **Correct** (`pipefail` catches pipeline failures)

### Use ShellCheck

Install and use [ShellCheck](https://www.shellcheck.net/) to catch common mistakes:

```bash
# Install
brew install shellcheck  # macOS
apt install shellcheck   # Ubuntu/Debian

# Check your scripts
shellcheck myscript.sh
```

---

## 🛠️ Required Tools

Most lessons require only standard Unix tools. For specific lessons:

### Core Tools (Required)
- bash 4.0+ (check: `bash --version`)
- Standard Unix tools: `sed`, `awk`, `grep`, `find`

### Module-Specific Tools
- **Module 3:** `jq` for JSON processing
- **Module 5:** GNU `parallel` (optional but recommended)
- **Module 6:** `curl`, `jq`, `bats-core` for testing
- **Module 7:** `shellcheck` for linting

### Installation

```bash
# macOS
brew install bash jq parallel bats-core shellcheck

# Ubuntu/Debian
sudo apt install bash jq parallel bats shellcheck

# Test your setup
bash --version
jq --version
parallel --version
```

---

## 📝 Tracking Progress

Create a progress log:

```bash
touch ~/bash-mastery-progress.md
```

After each lesson, note:
- ✅ Concepts you mastered
- ❓ Things you need to review
- 💡 Interesting discoveries
- 🎯 How you'll apply this in your work

---

## 🎓 Completion Criteria

You've mastered bash scripting when you can:

- [ ] Write scripts that handle all error conditions gracefully
- [ ] Compose functions to build maintainable pipelines
- [ ] Process text data efficiently without external tools
- [ ] Manage concurrent processes safely
- [ ] Parse arguments and build professional CLIs
- [ ] Work with APIs and handle JSON data
- [ ] Secure scripts and manage secrets properly
- [ ] Write tested, linted, production-ready code
- [ ] Debug complex scripts effectively
- [ ] Make scripts portable and distributable

---

## 🔗 Additional Resources

### Official Documentation
- [Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [Advanced Bash-Scripting Guide](https://tldp.org/LDP/abs/html/)

### Style Guides
- [Google's Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- [ShellCheck Wiki](https://github.com/koalaman/shellcheck/wiki)

### Books
- "Classic Shell Scripting" by Robbins & Beebe
- "Bash Cookbook" by Albing, Vossen & Newham

### Tools
- [ShellCheck](https://www.shellcheck.net/) - Linting
- [shfmt](https://github.com/mvdan/sh) - Formatting
- [bats-core](https://github.com/bats-core/bats-core) - Testing
- [bash-language-server](https://github.com/bash-lsp/bash-language-server) - IDE support

---

## 🤝 Contributing

Found an error or have suggestions? Feel free to:
- Open an issue
- Submit a pull request
- Share your solutions to the problems

---

## 📜 License

This course material is provided for educational purposes.

---

## 🎯 Next Steps

Ready to begin? Start with:

```bash
cd module1
cat lesson-1.1-bash-basics.md
```

Good luck on your bash mastery journey! 🚀

---

**Remember:** The best way to learn bash is to write bash. Don't just read—code along with every example!
