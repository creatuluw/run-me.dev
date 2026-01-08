#!/bin/bash

# PRD-TEST-001 - Run Script
# Generated from template: /tpl/templates/base-run-script.sh
# Title: Test PRD Verification
# Type: New Feature
# Priority: 1

set -euo pipefail

# ============================================
# Configuration
# ============================================

PRD_ID="PRD-TEST-001"
TITLE="Test PRD Verification"
TYPE="New Feature"
PRIORITY="1"

# Colors
color_header='\033[0;36m'    # Cyan
color_success='\033[0;32m'   # Green
color_warning='\033[0;33m'   # Yellow
color_error='\033[0;31m'     # Red
color_info='\033[0;34m'      # Blue
color_step='\033[0;35m'      # Magenta
color_reset='\033[0m'       # Reset

# Special characters
checkmark=$'\u2713'
crossmark=$'\u2717'
warning="!"
info="i"

# Determine project root: navigate up from run-me.dev/prd/runs/<prd-id>/ to the root
# Script location: run-me.dev/prd/runs/<prd-id>/
# Project root is 4 levels up from here
if [[ -n "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
fi
BASE_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
PRD_PATH="${BASE_DIR}/run-me.dev/prd/prd.json"
CONFIG_PATH="${SCRIPT_DIR}/${PRD_ID}-config.json"
LOG_PATH="${BASE_DIR}/run-me.dev/prd/logs/${PRD_ID}.md"

# Default timeout in seconds
TIMEOUT=${TIMEOUT:-180}
MAX_RETRIES=5
RETRY_DELAY=30

# ============================================
# Utility Functions
# ============================================

write_ralph_header() {
    local title="$1"
    local line
    line=$(printf '═%.0s' {1..80})

    echo ""
    echo -e "${color_header}${line}${color_reset}"
    echo -e "${color_header}║ ${title} ${color_reset}"
    echo -e "${color_header}${line}${color_reset}"
    echo ""
}

write_step() {
    local step_number="$1"
    local description="$2"
    local timestamp
    timestamp=$(date '+%H:%M:%S')

    echo -n "[$timestamp] "
    echo -e "${color_step}STEP ${step_number}${color_reset}: ${color_info}${description}${color_reset}"
}

update_log() {
    local event_type="$1"
    local event="$2"
    local details="${3:-}"
    local timestamp
    timestamp=$(date '+%Y-%m-%dT%H:%M:%SZ')

    if [ "$event_type" == "Event" ]; then
        echo "" >> "$LOG_PATH"
        echo "### $event" >> "$LOG_PATH"
        echo "- **Timestamp**: $timestamp" >> "$LOG_PATH"
        echo "- **Event**: $details" >> "$LOG_PATH"
    elif [ "$event_type" == "Achievement" ]; then
        if ! grep -q "## Achievements" "$LOG_PATH"; then
            echo "" >> "$LOG_PATH"
            echo "## Achievements" >> "$LOG_PATH"
        fi
        echo "- $details" >> "$LOG_PATH"
    elif [ "$event_type" == "Issue" ]; then
        if ! grep -q "## Issues" "$LOG_PATH"; then
            echo "" >> "$LOG_PATH"
            echo "## Issues" >> "$LOG_PATH"
        fi
        echo "- $details" >> "$LOG_PATH"
    elif [ "$event_type" == "StatusChange" ]; then
        if ! grep -q "## Status Changes" "$LOG_PATH"; then
            echo "" >> "$LOG_PATH"
            echo "## Status Changes" >> "$LOG_PATH"
        fi
        local status_text
        status_text="$(date '+%Y-%m-%dT%H:%M:%SZ'): $details"
        echo "- $status_text" >> "$LOG_PATH"
    fi
}

update_prd_status() {
    local status="$1"
    local passes="${2:-false}"

    local temp_file
    temp_file=$(mktemp)

    if command -v jq &> /dev/null; then
        jq "(.[] | select(.id == \"$PRD_ID\")) |= (.status = \"$status\"; .passes = $passes)" "$PRD_PATH" > "$temp_file"
        mv "$temp_file" "$PRD_PATH"
    else
        echo "Warning: jq not found, skipping JSON update"
        return 1
    fi

    update_log "StatusChange" "$status" "PRD status updated to $status"
}

# ============================================
# AI Protection and Execution Safety
# ============================================

test_ai_protection() {
    echo ""
    echo -e "${color_warning}=== AI EXECUTION SAFETY CHECK ===${color_reset}"
    echo ""

    # Check if being run directly (not sourced by AI)
    local invoked_directly=true
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
        invoked_directly=false
    fi

    # Check for explicit user confirmation
    local explicit_confirmation=false
    if [[ "${RALPH_EXECUTE:-false}" == "true" ]] || [[ "${PRD_CONFIRM_EXECUTE:-false}" == "true" ]]; then
        explicit_confirmation=true
    fi

    # Check if running in interactive terminal
    local interactive=false
    if [[ -t 0 ]] && [[ -t 1 ]]; then
        interactive=true
    fi

    if [ "$invoked_directly" == "false" ] && [ "$explicit_confirmation" == "false" ]; then
        echo -e "${color_error}${crossmark} SECURITY VIOLATION DETECTED${color_reset}"
        echo ""
        echo -e "${color_error}This script must be run directly by user.${color_reset}"
        echo -e "${color_error}AI agents are NOT permitted to execute this script autonomously.${color_reset}"
        echo ""
        echo -e "${color_info}To run this script:${color_reset}"
        echo -e "${color_info}  1. Set environment variable: export RALPH_EXECUTE=\"true\"${color_reset}"
        echo -e "${color_info}  2. Or run script directly in your terminal${color_reset}"
        echo ""
        echo -e "${color_warning}This PRD work will ONLY be handled by CLI tool defined in this script.${color_reset}"
        exit 1
    fi

    if [ "$interactive" == "false" ] && [ "$explicit_confirmation" == "false" ]; then
        echo -e "${color_warning}${warning} Non-interactive session detected${color_reset}"
        echo ""
        echo -e "${color_warning}This script requires interactive execution unless explicitly confirmed.${color_reset}"
        echo -e "${color_info}Set environment variable to confirm: export RALPH_EXECUTE=\"true\"${color_reset}"
        echo ""
    fi

    echo -e "${color_success}${checkmark} Execution context validated${color_reset}"
    echo ""
}

# Request explicit confirmation before AI work starts
request_ai_confirmation() {
    local action_description="$1"

    echo ""
    echo -e "${color_warning}=== AI EXECUTION CONFIRMATION ===${color_reset}"
    echo ""
    echo -e "${color_info}The script is about to:${color_reset}"
    echo -e "${color_success}  ${action_description}${color_reset}"
    echo ""
    echo -e "${color_warning}IMPORTANT: This PRD work will ONLY be handled by CLI tool defined in this script.${color_reset}"
    echo -e "${color_warning}AI agents will NOT start work in current session/client.${color_reset}"
    echo ""
    echo -e "${color_info}Do you want to proceed?${color_reset}"
    echo -e "${color_info}  [Y] Yes  [N] No  [C] Cancel${color_reset}"

    read -p "Your choice: " response

    if [ "$response" != "Y" ] && [ "$response" != "y" ]; then
        echo ""
        echo -e "${color_warning}Execution cancelled by user.${color_reset}"
        exit 1
    fi

    echo ""
    echo -e "${color_success}${checkmark} Confirmed - proceeding with execution${color_reset}"
    echo ""
}

# Execute OpenCode with timeout and proper output capture
execute_opencode() {
    local prompt_file="$1"
    local timeout_seconds="$2"

    local output_file
    local error_file
    output_file=$(mktemp)
    error_file=$(mktemp)

    echo ""
    echo -e "${color_info}  Executing opencode run --file \"$prompt_file\"${color_reset}"
    echo -e "${color_info}  Timeout: ${timeout_seconds}s${color_reset}"
    echo ""

    # Run opencode with timeout, capturing stdout and stderr
    if timeout "$timeout_seconds" opencode run --file "$prompt_file" > "$output_file" 2> "$error_file"; then
        local exit_code=$?

        # Capture output
        local output
        local error
        output=$(cat "$output_file")
        error=$(cat "$error_file")

        rm -f "$output_file" "$error_file"

        return 0
    else
        local exit_code=$?
        local timed_out=false

        # Check if it was a timeout
        if [ $exit_code -eq 124 ]; then
            timed_out=true
        fi

        # Capture output even on failure
        local output
        local error
        output=$(cat "$output_file" 2>/dev/null || echo "")
        error=$(cat "$error_file" 2>/dev/null || echo "")

        rm -f "$output_file" "$error_file"

        if [ "$timed_out" == "true" ]; then
            echo -e "${color_warning}  ${warning} OpenCode execution timed out after ${timeout_seconds}s${color_reset}"
            return 124
        else
            echo -e "${color_error}  ${crossmark} OpenCode execution failed with exit code: $exit_code${color_reset}"
            if [ -n "$error" ]; then
                echo -e "${color_error}  Error output:${color_reset}"
                echo "$error" | while IFS= read -r line; do
                    echo -e "${color_error}    $line${color_reset}"
                done
            fi
            return $exit_code
        fi
    fi
}

# ============================================
# Main Execution
# ============================================

# Perform AI safety checks first
test_ai_protection

write_ralph_header "RALPH PRD EXECUTION"
echo -e "${color_info}PRD ID: $PRD_ID${color_reset}"
echo -e "${color_success}Title: Test PRD Verification${color_reset}"
echo -e "${color_info}Type: New Feature${color_reset}"
echo -e "${color_info}Script Path: $BASE_DIR${color_reset}"
echo -e "${color_info}Timeout: ${TIMEOUT}s${color_reset}"

# Step 1: Load PRD
write_step "1" "Loading PRD from database"

if [ ! -f "$PRD_PATH" ]; then
    echo -e "${color_error}  ${crossmark} PRD file not found${color_reset}"
    exit 1
fi

if command -v jq &> /dev/null; then
    prd_data=$(jq -r ".[] | select(.id == \"$PRD_ID\")" "$PRD_PATH")
    if [ -z "$prd_data" ]; then
        echo -e "${color_error}  ${crossmark} PRD not found${color_reset}"
        exit 1
    fi
    echo -e "${color_success}  ${checkmark} PRD loaded${color_reset}"
else
    echo -e "${color_warning}  ${warning} jq not found, skipping PRD load${color_reset}"
fi

# Step 2: Update status to IN_PROGRESS
write_step "2" "Updating PRD status to IN_PROGRESS"

update_prd_status "IN_PROGRESS"
update_log "Event" "Execution Started" "PRD execution script started"

# Step 3: Load configuration
write_step "3" "Loading configuration"

if [ -f "$CONFIG_PATH" ]; then
    echo -e "${color_success}  ${checkmark} Configuration loaded${color_reset}"
    timeout_value=$(jq -r '.execution.timeout' "$CONFIG_PATH" 2>/dev/null || echo "$TIMEOUT")
else
    echo -e "${color_warning}  ${warning} No configuration file found, using defaults${color_reset}"
    timeout_value="$TIMEOUT"
fi

# Step 4: Check for prompt file
write_step "4" "Checking for OpenCode prompt"

prompt_file="${SCRIPT_DIR}/${PRD_ID}-prompt.md"

if [ ! -f "$prompt_file" ]; then
    echo -e "${color_error}  ${crossmark} Prompt file not found: $prompt_file${color_reset}"
    update_log "Issue" "Prompt Missing" "Prompt file not found at $prompt_file"
    update_prd_status "FAILED"
    exit 1
fi

echo -e "${color_success}  ${checkmark} Prompt file found: $prompt_file${color_reset}"
echo -e "${color_info}  Size: $(wc -c < "$prompt_file") bytes${color_reset}"

# Step 5: Execute OpenCode
write_step "5" "Executing OpenCode"

# Request explicit user confirmation before executing OpenCode
request_ai_confirmation "Execute OpenCode CLI tool to implement PRD: $PRD_ID"

update_log "Event" "OpenCode Execution Started" "Executing OpenCode with ${timeout_value}s timeout"

# Change to base directory for execution
cd "$BASE_DIR"

# Execute OpenCode with proper timeout handling
if execute_opencode "$prompt_file" "$timeout_value"; then
    echo ""
    echo -e "${color_success}  ${checkmark} OpenCode completed successfully${color_reset}"
    update_log "Achievement" "Code Generation Complete" "OpenCode completed implementation successfully"
    opencode_success=true
else
    local exit_code=$?
    echo ""

    if [ $exit_code -eq 124 ]; then
        echo -e "${color_error}  ${crossmark} OpenCode timed out${color_reset}"
        update_log "Issue" "OpenCode Timeout" "OpenCode execution timed out after ${timeout_value}s"
        update_prd_status "FAILED"
        exit 1
    else
        echo -e "${color_error}  ${crossmark} OpenCode execution failed${color_reset}"
        update_log "Issue" "OpenCode Error" "OpenCode failed with exit code $exit_code"
        update_prd_status "FAILED"
        exit 1
    fi
fi

# Step 6: Run acceptance criteria tests
write_step "6" "Running acceptance criteria tests"

test_file="${SCRIPT_DIR}/${PRD_ID}-test.ps1"
all_tests_passed=true

if [ -f "$test_file" ]; then
    echo -e "${color_info}  Running test file: $test_file${color_reset}"

    # Run PowerShell test script
    if powershell -ExecutionPolicy Bypass -File "$test_file" 2>&1; then
        echo -e "${color_success}  ${checkmark} All tests passed${color_reset}"
        update_log "Achievement" "Tests Passed" "All acceptance criteria tests passed"
    else
        echo -e "${color_error}  ${crossmark} Some tests failed${color_reset}"
        update_log "Issue" "Tests Failed" "Some acceptance criteria tests did not pass"
        all_tests_passed=false
    fi
else
    echo -e "${color_warning}  ${warning} Test file not found: $test_file${color_reset}"
    echo -e "${color_info}  Skipping automated tests${color_reset}"
    update_log "Issue" "Test File Missing" "Test file not found at $test_file"
    all_tests_passed=false
fi

# Step 7: Run additional feedback loops
write_step "7" "Running feedback loops"

# Check for package.json and run tests
if [ -f "${BASE_DIR}/package.json" ]; then
    echo -e "${color_info}  → Running npm test...${color_reset}"
    if npm test &> /dev/null; then
        echo -e "${color_success}  ${checkmark} Tests passed${color_reset}"
        update_log "Achievement" "npm Test Passed" "All npm tests passed"
    else
        echo -e "${color_error}  ${crossmark} Tests failed${color_reset}"
        update_log "Issue" "npm Test Failed" "npm tests failed"
        all_tests_passed=false
    fi
fi

# Check for TypeScript and run type check
if [ -f "${BASE_DIR}/tsconfig.json" ]; then
    echo -e "${color_info}  → Running TypeScript type check...${color_reset}"
    if npx tsc --noEmit &> /dev/null; then
        echo -e "${color_success}  ${checkmark} Type check passed${color_reset}"
        update_log "Achievement" "Type Check Passed" "TypeScript type check passed"
    else
        echo -e "${color_error}  ${crossmark} Type check failed${color_reset}"
        update_log "Issue" "Type Check Failed" "TypeScript type check failed"
        all_tests_passed=false
    fi
fi

# Step 8: Create Git commit (if applicable)
write_step "8" "Creating Git commit"

cd "$BASE_DIR"
if git status --short &> /dev/null; then
    if [ -n "$(git status --porcelain)" ]; then
        git add -A
        git commit -m "Complete: Test PRD Verification (PRD: PRD-TEST-001)"
        hash=$(git rev-parse HEAD)
        echo -e "${color_success}  ${checkmark} Committed: $hash${color_reset}"
        update_log "Achievement" "Git Commit" "Changes committed: $hash"
    else
        echo -e "${color_info}  ${info} No changes to commit${color_reset}"
    fi
fi

# Step 9: Update final PRD status
write_step "9" "Updating PRD status"

if $all_tests_passed; then
    update_prd_status "DONE" "true"
    update_log "Event" "Execution Completed" "PRD completed successfully"
else
    update_prd_status "FAILED" "false"
    update_log "Event" "Execution Failed" "PRD execution failed - tests did not pass"
fi

# ============================================
# Summary
# ============================================

write_ralph_header "EXECUTION SUMMARY"

echo -e "${color_info}PRD ID: $PRD_ID${color_reset}"
echo -e "${color_info}Title: Test PRD Verification${color_reset}"
echo -e "${color_info}Type: New Feature${color_reset}"
echo ""

if $all_tests_passed; then
    echo -e "${color_success}Status: ${checkmark} COMPLETED${color_reset}"
    echo ""
    echo -e "${color_info}Files to Review:${color_reset}"
    echo -e "${color_info}  - $PRD_PATH (PRD database)${color_reset}"
    echo -e "${color_info}  - $LOG_PATH (execution log)${color_reset}"
    echo -e "${color_info}  - Git history (new commits)${color_reset}"
    echo ""
    echo -e "${color_info}Next Steps:${color_reset}"
    echo -e "${color_info}  1. Review the code changes (git diff)${color_reset}"
    echo -e "${color_info}  2. Review the progress log (cat $LOG_PATH)${color_reset}"
    echo -e "${color_info}  3. Test the implementation manually if needed${color_reset}"
    echo -e "${color_info}  4. Verify the PRD status (cat $PRD_PATH)${color_reset}"
else
    echo -e "${color_warning}Status: ⚠ INCOMPLETE${color_reset}"
    echo ""
    echo -e "${color_info}The PRD was not marked as passing because tests failed.${color_reset}"
    echo -e "${color_info}It will be attempted again on next run.${color_reset}"
    echo ""
    echo -e "${color_info}Review the log file for details: $LOG_PATH${color_reset}"
fi

echo ""
echo -e "${color_header}Happy coding!${color_reset}"
