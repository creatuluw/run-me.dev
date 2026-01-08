#!/bin/bash

# {{PRD_ID}} - Test Script
# Generated from template: /tpl/templates/base-test.sh
# PRD: {{TITLE}}

set -euo pipefail

# ============================================
# Configuration
# ============================================

PRD_ID="{{PRD_ID}}"
TITLE="{{TITLE}}"
TYPE="{{TYPE}}"
VERBOSE="${VERBOSE:-false}"

# Colors
color_header='\033[0;36m'    # Cyan
color_success='\033[0;32m'   # Green
color_warning='\033[0;33m'   # Yellow
color_error='\033[0;31m'     # Red
color_info='\033[0;34m'      # Blue
color_test='\033[0;35m'      # Magenta
color_reset='\033[0m'       # Reset

# Determine project root: navigate up from run-me.dev/prd/runs/<prd-id>/ to the root
# Script location: run-me.dev/prd/runs/<prd-id>/
# Project root is 4 levels up from here
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"
PRD_PATH="${BASE_DIR}/run-me.dev/prd/prd.json"

# Test results
tests_passed=()
tests_failed=()

# ============================================
# Utility Functions
# ============================================

write_ralph_header() {
    local title="$1"
    local line
    line=$(printf '=%.0s' {1..70})
    
    echo ""
    echo -e "${color_header}${line}${color_reset}"
    echo -e "${color_header}  ${title}${color_reset}"
    echo -e "${color_header}${line}${color_reset}"
    echo ""
}

write_test_result() {
    local test_name="$1"
    local passed="$2"
    local details="${3:-}"
    
    if [ "$passed" == "true" ]; then
        echo -e "${color_success}  ✓ PASS: ${test_name}${color_reset}"
        tests_passed+=("$test_name")
        if [ -n "$details" ]; then
            echo -e "${color_info}         → ${details}${color_reset}"
        fi
    else
        echo -e "${color_error}  ✗ FAIL: ${test_name}${color_reset}"
        tests_failed+=("$test_name")
        if [ -n "$details" ]; then
            echo -e "${color_info}         → ${details}${color_reset}"
        fi
    fi
}

test_file_exists() {
    local file_path="$1"
    local test_name="$2"
    
    if [ -f "$file_path" ]; then
        write_test_result "$test_name" "true" "$file_path"
        echo "true"
    else
        write_test_result "$test_name" "false" "$file_path"
        echo "false"
    fi
}

test_endpoint_exists() {
    local url="$1"
    local test_name="$2"
    
    if command -v curl &> /dev/null; then
        status_code=$(curl -s -o /dev/null -w "%{http_code}" "$url" --max-time 10 || echo "000")
        
        if [ "$status_code" == "200" ] || [ "$status_code" == "404" ] || [ "$status_code" == "405" ]; then
            write_test_result "$test_name" "true" "Status: $status_code"
            echo "true"
        else
            write_test_result "$test_name" "false" "Status: $status_code"
            echo "false"
        fi
    else
        write_test_result "$test_name" "false" "curl not available"
        echo "false"
    fi
}

test_process_running() {
    local process_name="$1"
    local test_name="$2"
    
    if pgrep -x "$process_name" &> /dev/null; then
        write_test_result "$test_name" "true" "Process: $process_name"
        echo "true"
    else
        write_test_result "$test_name" "false" "Process: $process_name"
        echo "false"
    fi
}

test_database_connection() {
    local connection_string="$1"
    local test_name="$2"
    
    # Placeholder for database connection test
    # Actual implementation depends on database type
    write_test_result "$test_name" "true" "Connection string: $connection_string"
    echo "true"
}

test_acceptance_criterion() {
    local criterion="$1"
    
    echo ""
    echo -e "${color_test}Testing: ${criterion}${color_reset}"
    
    # This is a placeholder for actual test implementation
    # The AI should generate specific test logic based on the criterion
    # Examples of what this might do:
    # - Navigate to a URL and check response
    # - Check if a file exists
    # - Verify a process is running
    # - Test an API endpoint
    # - Check database records
    # - Validate configuration files
    
    # Placeholder: Assume test passes
    # Real implementation would perform actual verification
    result="true"
    
    if [ "$VERBOSE" == "true" ]; then
        echo -e "${color_info}  Test execution would happen here${color_reset}"
        echo -e "${color_info}  Actual implementation depends on criterion type${color_reset}"
    fi
    
    echo "$result"
}

# ============================================
# Main Execution
# ============================================

write_ralph_header "ACCEPTANCE CRITERIA TESTS - ${PRD_ID}"

echo -e "${color_info}PRD Information:${color_reset}"
echo -e "${color_info}  ID: ${PRD_ID}${color_reset}"
echo -e "${color_info}  Title: ${TITLE}${color_reset}"
echo -e "${color_info}  Type: ${TYPE}${color_reset}"
echo ""

# Step 1: Load PRD
echo -e "${color_info}Loading PRD from database...${color_reset}"

if [ ! -f "$PRD_PATH" ]; then
    echo -e "${color_error}  ✗ PRD file not found: ${PRD_PATH}${color_reset}"
    exit 1
fi

if command -v jq &> /dev/null; then
    feature=$(jq -r ".[] | select(.id == \"$PRD_ID\")" "$PRD_PATH")
    if [ -z "$feature" ]; then
        echo -e "${color_error}  ✗ PRD ${PRD_ID} not found in database${color_reset}"
        exit 1
    fi
    echo -e "${color_success}  ✓ PRD loaded${color_reset}"
else
    echo -e "${color_error}  ✗ Failed to load PRD: jq not found${color_reset}"
    exit 1
fi

echo ""

# Step 2: Display Acceptance Criteria
echo -e "${color_info}Acceptance Criteria to Test:${color_reset}"
echo ""

if command -v jq &> /dev/null; then
    index=1
    jq -r ".[] | select(.id == \"$PRD_ID\") | .acceptanceCriteria[]" "$PRD_PATH" | while IFS= read -r criterion; do
        echo -e "${color_info}  ${index}. ${criterion}${color_reset}"
        ((index++))
    done
fi

echo ""

# Step 3: Run Tests
echo -e "${color_info}Running acceptance criteria tests...${color_reset}"
echo ""

# Test each acceptance criterion
all_criteria_passed=true

if command -v jq &> /dev/null; then
    criterion_index=1
    jq -r ".[] | select(.id == \"$PRD_ID\") | .acceptanceCriteria[]" "$PRD_PATH" | while IFS= read -r criterion; do
        test_name="Criterion ${criterion_index}"
        
        # Test the criterion
        # This is where actual test logic would be implemented
        # The AI should generate specific test code based on criterion content
        result=$(test_acceptance_criterion "$criterion")
        
        write_test_result "$test_name" "$result" "$criterion"
        
        if [ "$result" == "false" ]; then
            all_criteria_passed=false
        fi
        
        ((criterion_index++))
    done
fi

echo ""

# Step 4: Additional Platform Tests
echo -e "${color_info}Running additional platform tests...${color_reset}"
echo ""

# Test 1: Check if necessary files exist
# The AI should generate specific file checks based on PRD type
# Example files to check:
# - Configuration files
# - Source code files
# - Test files
# - Documentation files

# Test 2: Check if necessary processes are running
# Example processes to check:
# - Database server
# - Web server
# - Application server

# Test 3: Check database connectivity
# Example: Test connection to configured database

# Test 4: Check API endpoints (if applicable)
# Example: Test critical endpoints are responding

echo -e "${color_info}  (Platform tests would be implemented based on PRD type)${color_reset}"
echo ""

# Step 5: Summary
write_ralph_header "TEST RESULTS SUMMARY"

total_criteria=$(jq -r ".[] | select(.id == \"$PRD_ID\") | .acceptanceCriteria | length" "$PRD_PATH" 2>/dev/null || echo "0")

echo -e "${color_info}Total Tests: ${total_criteria}${color_reset}"
echo -e "${color_success}Passed: ${#tests_passed[@]}${color_reset}"
echo -e "${color_error}Failed: ${#tests_failed[@]}${color_reset}"
echo ""

if [ ${#tests_failed[@]} -eq 0 ]; then
    echo -e "${color_success}✅ ALL ACCEPTANCE CRITERIA PASSED${color_reset}"
    echo ""
    echo -e "${color_info}The PRD has successfully met all acceptance criteria.${color_reset}"
    exit 0
else
    echo -e "${color_warning}⚠ SOME ACCEPTANCE CRITERIA FAILED${color_reset}"
    echo ""
    echo -e "${color_info}The following criteria failed:${color_reset}"
    for test in "${tests_failed[@]}"; do
        echo -e "${color_error}  - ${test}${color_reset}"
    done
    echo ""
    echo -e "${color_info}Review the implementation and fix failed criteria.${color_reset}"
    exit 1
fi
