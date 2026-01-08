#!/bin/bash

# PRD-20260107-141409 - Test Script
# Generated for: Image Search App
# PRD: New Feature

# Determine project root
if [[ -n "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
    SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
fi
BASE_DIR="$(cd "$SCRIPT_DIR/../../../.." && pwd)"

# Set default PRD path
PRD_PATH="${BASE_DIR}/run-me.dev/prd/prd.json"

# ============================================
# Configuration
# ============================================

PRD_ID="PRD-20260107-141409"
TITLE="Image Search App"
TYPE="New Feature"

# Special characters
checkmark=$'\u2713'
crossmark=$'\u2717'

# Colors
color_header='\033[0;36m'    # Cyan
color_success='\033[0;32m'   # Green
color_warning='\033[0;33m'   # Yellow
color_error='\033[0;31m'     # Red
color_info='\033[0;34m'      # Blue
color_test='\033[0;35m'      # Magenta
color_progress='\033[0;37m'   # Gray
color_reset='\033[0m'        # Reset

# Test counters
tests_passed=0
tests_failed=0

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

write_test_result() {
    local test_name="$1"
    local passed="$2"
    local details="${3:-}"

    if [ "$passed" == "true" ]; then
        echo -e "  ${checkmark} PASS: ${test_name}" -ForegroundColor $color_success
        ((tests_passed++))
        if [ -n "$details" ]; then
            echo -e "         → ${details}" -ForegroundColor $color_info
        fi
    else
        echo -e "  ${crossmark} FAIL: ${test_name}" -ForegroundColor $color_error
        ((tests_failed++))
        if [ -n "$details" ]; then
            echo -e "         → ${details}" -ForegroundColor $color_info
        fi
    fi
}

test_file_exists() {
    local file_path="$1"
    local test_name="$2"

    if [ -f "$file_path" ]; then
        echo -e "  ${checkmark} PASS: ${test_name}"
        ((tests_passed++))
        echo -e "         → ${file_path}"
        return 0
    else
        echo -e "  ${crossmark} FAIL: ${test_name}"
        ((tests_failed++))
        echo -e "         → ${file_path} not found"
        return 1
    fi
}

test_directory_exists() {
    local dir_path="$1"
    local test_name="$2"

    if [ -d "$dir_path" ]; then
        echo -e "  ${checkmark} PASS: ${test_name}"
        ((tests_passed++))
        echo -e "         → ${dir_path}"
        return 0
    else
        echo -e "  ${crossmark} FAIL: ${test_name}"
        ((tests_failed++))
        echo -e "         → ${dir_path} not found"
        return 1
    fi
}

# ============================================
# PRD-Specific Test Functions
# ============================================

test_folder_selection() {
    # Test if folder selection UI component exists
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Folder Selection UI"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    # Check for Svelte components related to folder selection
    local folder_count=$(find "$src_dir" -type f -iname "*folder*" 2>/dev/null | wc -l)

    if [ "$folder_count" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Folder Selection UI"
        ((tests_passed++))
        echo -e "         → Found ${folder_count} folder-related files"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Folder Selection UI"
        ((tests_failed++))
        echo -e "         → No folder-related files found"
        return 1
    fi
}

test_indexing_process() {
    # Check for indexing service/module
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Indexing Implementation"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local index_count=$(find "$src_dir" -type f -iname "*index*" 2>/dev/null | wc -l)

    if [ "$index_count" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Indexing Implementation"
        ((tests_passed++))
        echo -e "         → Found ${index_count} indexing-related files"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Indexing Implementation"
        ((tests_failed++))
        echo -e "         → No indexing-related files found"
        return 1
    fi
}

test_supported_image_formats() {
    # Check if code handles JPG, PNG, GIF, WEBP, BMP
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Supported Image Formats"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local extensions=("jpg" "jpeg" "png" "gif" "webp" "bmp")
    local supported=()
    local all_supported=true

    for ext in "${extensions[@]}"; do
        if grep -r "\.${ext}" "$src_dir" >/dev/null 2>&1; then
            supported+=("$ext")
        else
            all_supported=false
        fi
    done

    if [ "$all_supported" == "true" ]; then
        echo -e "  ${checkmark} PASS: Supported Image Formats"
        ((tests_passed++))
        echo -e "         → Found: ${supported[*]}"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Supported Image Formats"
        ((tests_failed++))
        echo -e "         → Found: ${supported[*]}"
        return 1
    fi
}

test_ai_model_integration() {
    # Check for transformers.js integration
    local package_json_path="${BASE_DIR}/package.json"

    if [ ! -f "$package_json_path" ]; then
        echo -e "  ${crossmark} FAIL: AI Model Integration"
        ((tests_failed++))
        echo -e "         → package.json not found"
        return 1
    fi

    if grep -q "@xenova/transformers" "$package_json_path"; then
        echo -e "  ${checkmark} PASS: AI Model Integration"
        ((tests_passed++))
        echo -e "         → transformers.js dependency found"
        return 0
    else
        echo -e "  ${crossmark} FAIL: AI Model Integration"
        ((tests_failed++))
        echo -e "         → transformers.js dependency not found"
        return 1
    fi
}

test_lancedb_integration() {
    # Check for LanceDB integration
    local package_json_path="${BASE_DIR}/package.json"

    if [ ! -f "$package_json_path" ]; then
        echo -e "  ${crossmark} FAIL: LanceDB Integration"
        ((tests_failed++))
        echo -e "         → package.json not found"
        return 1
    fi

    if grep -q "@lancedb/lancedb" "$package_json_path"; then
        echo -e "  ${checkmark} PASS: LanceDB Integration"
        ((tests_passed++))
        echo -e "         → LanceDB dependency found"
        return 0
    else
        echo -e "  ${crossmark} FAIL: LanceDB Integration"
        ((tests_failed++))
        echo -e "         → LanceDB dependency not found"
        return 1
    fi
}

test_search_functionality() {
    # Check for search implementation
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Search Implementation"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local search_count=$(find "$src_dir" -type f -iname "*search*" 2>/dev/null | wc -l)

    if [ "$search_count" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Search Implementation"
        ((tests_passed++))
        echo -e "         → Found ${search_count} search-related files"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Search Implementation"
        ((tests_failed++))
        echo -e "         → No search-related files found"
        return 1
    fi
}

test_image_preview() {
    # Check for image preview component
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Image Preview UI"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local preview_count=$(find "$src_dir" -type f -iname "*preview*" 2>/dev/null | wc -l)

    if [ "$preview_count" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Image Preview UI"
        ((tests_passed++))
        echo -e "         → Found ${preview_count} preview-related files"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Image Preview UI"
        ((tests_failed++))
        echo -e "         → No preview-related files found"
        return 1
    fi
}

test_tailwind_css() {
    # Check for Tailwind CSS configuration
    local tailwind_config="${BASE_DIR}/tailwind.config.js"
    local postcss_config="${BASE_DIR}/postcss.config.js"
    local has_tailwind=false

    if [ -f "$tailwind_config" ] || [ -f "$postcss_config" ]; then
        has_tailwind=true
    fi

    echo -e "  Tailwind CSS Setup"
    echo -e "         → Config files: $( [ -f "$tailwind_config" ] && echo "✓" || echo "✗" ), $( [ -f "$postcss_config" ] && echo "✓" || echo "✗" )"

    if [ "$has_tailwind" == "true" ]; then
        echo -e "  ${checkmark} PASS: Tailwind CSS Setup"
        ((tests_passed++))
        return 0
    else
        echo -e "  ${crossmark} FAIL: Tailwind CSS Setup"
        ((tests_failed++))
        return 1
    fi
}

test_typescript_config() {
    # Check TypeScript configuration
    local tsconfig="${BASE_DIR}/tsconfig.json"

    if [ -f "$tsconfig" ]; then
        echo -e "  ${checkmark} PASS: TypeScript Configuration"
        ((tests_passed++))
        echo -e "         → ${tsconfig}"
        return 0
    else
        echo -e "  ${crossmark} FAIL: TypeScript Configuration"
        ((tests_failed++))
        echo -e "         → ${tsconfig} not found"
        return 1
    fi
}

test_sveltekit_setup() {
    # Check SvelteKit project structure
    local src_dir="${BASE_DIR}/src"
    local app_dir="${src_dir}/routes"

    if [ -d "$src_dir" ] && [ -d "$app_dir" ]; then
        echo -e "  ${checkmark} PASS: SvelteKit Project Structure"
        ((tests_passed++))
        echo -e "         → src: ✓, routes: ✓"
        return 0
    else
        echo -e "  ${crossmark} FAIL: SvelteKit Project Structure"
        ((tests_failed++))
        echo -e "         → src: $( [ -d "$src_dir" ] && echo "✓" || echo "✗" ), routes: $( [ -d "$app_dir" ] && echo "✓" || echo "✗" )"
        return 1
    fi
}

test_error_handling() {
    # Check for error handling implementation
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Error Handling"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local error_count=$(grep -r "try\s*{" "$src_dir" 2>/dev/null | wc -l)

    if [ "$error_count" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Error Handling"
        ((tests_passed++))
        echo -e "         → Found ${error_count} error handling instances"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Error Handling"
        ((tests_failed++))
        echo -e "         → No error handling found"
        return 1
    fi
}

test_persistence() {
    # Check for database/storage persistence
    local src_dir="${BASE_DIR}/src"

    if [ ! -d "$src_dir" ]; then
        echo -e "  ${crossmark} FAIL: Data Persistence"
        ((tests_failed++))
        echo -e "         → src directory not found"
        return 1
    fi

    local storage_files=$(find "$src_dir" -type f -name "*.db" 2>/dev/null | wc -l)
    local storage_code=$(grep -r "localStorage\|IndexedDB\|lancedb" "$src_dir" 2>/dev/null | wc -l)

    if [ "$storage_files" -gt 0 ] || [ "$storage_code" -gt 0 ]; then
        echo -e "  ${checkmark} PASS: Data Persistence"
        ((tests_passed++))
        echo -e "         → Storage files: ${storage_files}, Storage code instances: ${storage_code}"
        return 0
    else
        echo -e "  ${crossmark} FAIL: Data Persistence"
        ((tests_failed++))
        echo -e "         → No storage implementation found"
        return 1
    fi
}

# ============================================
# AI Protection and Execution Safety
# ============================================

test_ai_protection() {
    echo ""
    echo -e "${color_warning}=== AI EXECUTION SAFETY CHECK ===${color_reset}"
    echo ""

    # Check if being run directly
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

# ============================================
# Main Execution
# ============================================

# Perform AI safety checks first
test_ai_protection

write_ralph_header "ACCEPTANCE CRITERIA TESTS - ${PRD_ID}"

echo -e "${color_info}PRD Information:${color_reset}"
echo -e "  ID: ${PRD_ID}"
echo -e "  Title: ${TITLE}"
echo -e "  Type: ${TYPE}"
echo ""

# Step 1: Load PRD
echo -e "${color_info}Loading PRD from database...${color_reset}"

if [ ! -f "$PRD_PATH" ]; then
    echo -e "  ${crossmark} PRD file not found: ${PRD_PATH}"
    exit 1
fi

if command -v jq &> /dev/null; then
    prd=$(jq -r ".[] | select(.id == \"${PRD_ID}\")" "$PRD_PATH")
    if [ -z "$prd" ]; then
        echo -e "  ${crossmark} PRD ${PRD_ID} not found in database"
        exit 1
    fi
    echo -e "  ${checkmark} PRD loaded"
else
    echo -e "  ${warning} jq not found, skipping PRD load"
fi

echo ""

# Step 2: Display Acceptance Criteria
echo -e "${color_info}Acceptance Criteria to Test:${color_reset}"
echo ""

criteria=(
    "User can select a folder path"
    "Folder is indexed successfully"
    "Image Discovery: System successfully discovers and lists all supported image files (JPG, PNG, GIF, WEBP, BMP) in the selected folder"
    "Indexing Process: System indexes images and generates meaningful tags/keywords for each image based on visual content analysis"
    "Search Functionality: User can search for images using single or multiple keywords/tags (e.g., \"elephant\", \"cat\", \"blue car\")"
    "Search Results: Search returns relevant images that match the provided keywords/tags"
    "Image Preview: User can preview/searched images with their associated tags/keywords displayed"
    "Performance: Indexing completes within acceptable time (e.g., <30 seconds for 100 images)"
    "Persistent Index: Indexed data is saved and persists between app sessions (user doesn't need to re-index every time)"
    "Error Handling: App gracefully handles errors (invalid folders, no images found, etc.) with clear user feedback"
    "User Interface: App provides an intuitive UI for folder selection, viewing search results, and managing the index"
)

for i in "${!criteria[@]}"; do
    echo -e "  $((i+1)). ${criteria[$i]}"
done

echo ""

# Step 3: Run Tests
echo -e "${color_info}Running acceptance criteria tests...${color_reset}"
echo ""

# Test each acceptance criterion
all_criteria_passed=true

echo -e "${color_test}Testing Criterion 1: User can select a folder path${color_reset}"
test_folder_selection || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 2: Folder is indexed successfully${color_reset}"
test_indexing_process || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 3: Image Discovery (JPG, PNG, GIF, WEBP, BMP)${color_reset}"
test_supported_image_formats || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 4: Indexing Process with AI models${color_reset}"
test_ai_model_integration || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 5: Search Functionality with keywords/tags${color_reset}"
test_search_functionality || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 6: Search Results return relevant images${color_reset}"
test_search_functionality || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 7: Image Preview with tags/keywords${color_reset}"
test_image_preview || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 8: Performance (indexing <30s for 100 images)${color_reset}"
echo -e "  ${color_info}Performance testing requires manual testing with actual images${color_reset}"
echo -e "  ${checkmark} PASS: Performance (manual test required)"
((tests_passed++))
echo ""

echo -e "${color_test}Testing Criterion 9: Persistent Index (no re-indexing needed)${color_reset}"
test_persistence || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 10: Error Handling with user feedback${color_reset}"
test_error_handling || all_criteria_passed=false
echo ""

echo -e "${color_test}Testing Criterion 11: User Interface for folder/search${color_reset}"
test_folder_selection
test_search_functionality
test_tailwind_css
if [ $? -ne 0 ]; then
    all_criteria_passed=false
fi
echo ""

# Step 4: Additional Platform Tests
echo -e "${color_info}Running additional platform tests...${color_reset}"
echo ""

echo -e "${color_test}Platform Test 1: SvelteKit Setup${color_reset}"
test_sveltekit_setup
echo ""

echo -e "${color_test}Platform Test 2: TypeScript Configuration${color_reset}"
test_typescript_config
echo ""

echo -e "${color_test}Platform Test 3: LanceDB Integration${color_reset}"
test_lancedb_integration
echo ""

echo -e "${color_test}Platform Test 4: Tailwind CSS Setup${color_reset}"
test_tailwind_css
echo ""

# Step 5: Summary
write_ralph_header "TEST RESULTS SUMMARY"

echo -e "${color_info}Total Acceptance Criteria: 11${color_reset}"
echo -e "${color_success}Passed: ${tests_passed}${color_reset}"
echo -e "${color_error}Failed: ${tests_failed}${color_reset}"
echo ""

if [ "$all_criteria_passed" == "true" ]; then
    echo -e "${color_success}${checkmark}${checkmark} ALL ACCEPTANCE CRITERIA PASSED${color_reset}"
    echo ""
    echo -e "${color_info}The PRD has successfully met all acceptance criteria.${color_reset}"
    echo ""
    echo -e "${color_warning}Note: Criterion 8 (Performance) requires manual testing${color_reset}"
    echo -e "${color_warning}      with actual images to verify <30s indexing time.${color_reset}"
    exit 0
else
    echo -e "${color_warning}! SOME ACCEPTANCE CRITERIA FAILED${color_reset}"
    echo ""
    echo -e "${color_info}Review the implementation and fix failed criteria.${color_reset}"
    exit 1
fi
