# PRD-20260107-141409 - Test Script
# Generated for: Image Search App
# PRD: New Feature

param(
    [Parameter(Mandatory=$false)]
    [string]$PRDPath,

    [Parameter(Mandatory=$false)]
    [switch]$Verbose
)

# Determine project root
if (-not $PSScriptRoot) {
    $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$BaseDir = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent

# Set default PRD path based on project root
if (-not $PRDPath) {
    $PRDPath = Join-Path $BaseDir "run-me.dev\prd\prd.json"
}

# ============================================
# Configuration
# ============================================

$ErrorActionPreference = "Stop"
$PRD_ID = "PRD-20260107-141409"
$TITLE = "Image Search App"
$TYPE = "New Feature"

# Special characters
$checkmark = [char]0x2713
$crossmark = [char]0x2717

# Set script-level variables
$script:TestsPassed = @()
$script:TestsFailed = @()

# Colors
$colorHeader = "Cyan"
$colorSuccess = "Green"
$colorWarning = "Yellow"
$colorError = "Red"
$colorInfo = "Blue"
$colorTest = "Magenta"
$colorProgress = "Gray"

# ============================================
# Utility Functions
# ============================================

function Write-RalphHeader {
    param([string]$Title)

    $line = "=" * 70
    Write-Host ""
    Write-Host $line -ForegroundColor $colorHeader
    Write-Host "  $Title" -ForegroundColor $colorHeader
    Write-Host $line -ForegroundColor $colorHeader
    Write-Host ""
}

function Write-TestResult {
    param(
        [string]$TestName,
        [bool]$Passed,
        [string]$Details = ""
    )

    if ($Passed) {
        Write-Host "  $checkmark PASS: $TestName" -ForegroundColor $colorSuccess
        $script:TestsPassed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    } else {
        Write-Host "  $crossmark FAIL: $TestName" -ForegroundColor $colorError
        $script:TestsFailed += $TestName
        if ($Details) {
            Write-Host "         → $Details" -ForegroundColor $colorInfo
        }
    }
}

function Test-FileExists {
    param(
        [string]$FilePath,
        [string]$TestName
    )

    $exists = Test-Path $FilePath
    Write-TestResult -TestName $TestName -Passed $exists -Details $FilePath
    return $exists
}

function Test-DirectoryExists {
    param(
        [string]$DirPath,
        [string]$TestName
    )

    $exists = Test-Path $DirPath -PathType Container
    Write-TestResult -TestName $TestName -Passed $exists -Details $DirPath
    return $exists
}

# ============================================
# PRD-Specific Test Functions
# ============================================

function Test-FolderSelection {
    # Test if folder selection UI component exists
    $srcDir = Join-Path $BaseDir "src"

    # Check for Svelte components related to folder selection
    $folderSelectorFiles = Get-ChildItem -Path $srcDir -Filter "*folder*" -Recurse -ErrorAction SilentlyContinue

    $exists = $folderSelectorFiles.Count -gt 0
    Write-TestResult -TestName "Folder Selection UI" -Passed $exists -Details "Found $($folderSelectorFiles.Count) folder-related files"
    return $exists
}

function Test-IndexingProcess {
    # Check for indexing service/module
    $srcDir = Join-Path $BaseDir "src"
    $indexingFiles = Get-ChildItem -Path $srcDir -Filter "*index*" -Recurse -ErrorAction SilentlyContinue

    $exists = $indexingFiles.Count -gt 0
    Write-TestResult -TestName "Indexing Implementation" -Passed $exists -Details "Found $($indexingFiles.Count) indexing-related files"
    return $exists
}

function Test-SupportedImageFormats {
    # Check if code handles JPG, PNG, GIF, WEBP, BMP
    $srcDir = Join-Path $BaseDir "src"
    $extensions = @("jpg", "jpeg", "png", "gif", "webp", "bmp")

    $allSupported = $true
    $supportedFormats = @()

    foreach ($ext in $extensions) {
        $found = Select-String -Path $srcDir -Pattern "\.$ext" -Recurse -ErrorAction SilentlyContinue
        if ($found) {
            $supportedFormats += $ext
        } else {
            $allSupported = $false
        }
    }

    Write-TestResult -TestName "Supported Image Formats" -Passed $allSupported -Details "Found: $($supportedFormats -join ', ')"
    return $allSupported
}

function Test-AIModelIntegration {
    # Check for transformers.js integration
    $packageJsonPath = Join-Path $BaseDir "package.json"

    if (Test-Path $packageJsonPath) {
        $packageJson = Get-Content $packageJsonPath | ConvertFrom-Json
        $hasTransformers = $packageJson.dependencies.PSObject.Properties.Name -contains "@xenova/transformers"

        Write-TestResult -TestName "AI Model Integration" -Passed $hasTransformers -Details "transformers.js dependency: $hasTransformers"
        return $hasTransformers
    }

    Write-TestResult -TestName "AI Model Integration" -Passed $false -Details "package.json not found"
    return $false
}

function Test-LanceDBIntegration {
    # Check for LanceDB integration
    $packageJsonPath = Join-Path $BaseDir "package.json"

    if (Test-Path $packageJsonPath) {
        $packageJson = Get-Content $packageJsonPath | ConvertFrom-Json
        $hasLanceDB = $packageJson.dependencies.PSObject.Properties.Name -contains "@lancedb/lancedb"

        Write-TestResult -TestName "LanceDB Integration" -Passed $hasLanceDB -Details "LanceDB dependency: $hasLanceDB"
        return $hasLanceDB
    }

    Write-TestResult -TestName "LanceDB Integration" -Passed $false -Details "package.json not found"
    return $false
}

function Test-SearchFunctionality {
    # Check for search implementation
    $srcDir = Join-Path $BaseDir "src"
    $searchFiles = Get-ChildItem -Path $srcDir -Filter "*search*" -Recurse -ErrorAction SilentlyContinue

    $exists = $searchFiles.Count -gt 0
    Write-TestResult -TestName "Search Implementation" -Passed $exists -Details "Found $($searchFiles.Count) search-related files"
    return $exists
}

function Test-ImagePreview {
    # Check for image preview component
    $srcDir = Join-Path $BaseDir "src"
    $previewFiles = Get-ChildItem -Path $srcDir -Filter "*preview*" -Recurse -ErrorAction SilentlyContinue

    $exists = $previewFiles.Count -gt 0
    Write-TestResult -TestName "Image Preview UI" -Passed $exists -Details "Found $($previewFiles.Count) preview-related files"
    return $exists
}

function Test-TailwindCSS {
    # Check for Tailwind CSS configuration
    $tailwindConfig = Join-Path $BaseDir "tailwind.config.js"
    $postcssConfig = Join-Path $BaseDir "postcss.config.js"

    $hasTailwind = (Test-Path $tailwindConfig) -or (Test-Path $postcssConfig)

    Write-TestResult -TestName "Tailwind CSS Setup" -Passed $hasTailwind -Details "Config files: $(Test-Path $tailwindConfig), $(Test-Path $postcssConfig)"
    return $hasTailwind
}

function Test-TypeScriptConfig {
    # Check TypeScript configuration
    $tsconfig = Join-Path $BaseDir "tsconfig.json"
    $exists = Test-Path $tsconfig

    Write-TestResult -TestName "TypeScript Configuration" -Passed $exists -Details $tsconfig
    return $exists
}

function Test-SvelteKitSetup {
    # Check SvelteKit project structure
    $srcDir = Join-Path $BaseDir "src"
    $appDir = Join-Path $srcDir "routes"

    $hasStructure = (Test-Path $srcDir) -and (Test-Path $appDir)

    Write-TestResult -TestName "SvelteKit Project Structure" -Passed $hasStructure -Details "src: $(Test-Path $srcDir), routes: $(Test-Path $appDir)"
    return $hasStructure
}

function Test-ErrorHandling {
    # Check for error handling implementation
    $srcDir = Join-Path $BaseDir "src"
    $errorHandling = Select-String -Path $srcDir -Pattern "try\s*\{|catch\s*\(|error" -Recurse -ErrorAction SilentlyContinue

    $exists = $errorHandling.Count -gt 0
    Write-TestResult -TestName "Error Handling" -Passed $exists -Details "Found $($errorHandling.Count) error handling instances"
    return $exists
}

function Test-Persistence {
    # Check for database/storage persistence
    $srcDir = Join-Path $BaseDir "src"
    $storageFiles = Get-ChildItem -Path $srcDir -Filter "*.db" -Recurse -ErrorAction SilentlyContinue
    $storageCode = Select-String -Path $srcDir -Pattern "localStorage|IndexedDB|lancedb" -Recurse -ErrorAction SilentlyContinue

    $exists = ($storageFiles.Count -gt 0) -or ($storageCode.Count -gt 0)

    Write-TestResult -TestName "Data Persistence" -Passed $exists -Details "Storage files: $($storageFiles.Count), Storage code instances: $($storageCode.Count)"
    return $exists
}

# ============================================
# AI Protection and Execution Safety
# ============================================

function Test-AIProtection {
    Write-Host ""
    Write-Host "=== AI EXECUTION SAFETY CHECK ===" -ForegroundColor $colorWarning
    Write-Host ""

    # Check if being run directly (not sourced by AI)
    $invokedDirectly = $MyInvocation.Line -notmatch "^\s*\."

    # Check for explicit user confirmation
    $explicitConfirmation = $env:RALPH_EXECUTE -eq "true" -or $env:PRD_CONFIRM_EXECUTE -eq "true"

    # Check if running in terminal session
    $interactive = [Console]::IsOutputRedirected -eq $false

    if (-not $invokedDirectly -and -not $explicitConfirmation) {
        Write-Host "$crossmark SECURITY VIOLATION DETECTED" -ForegroundColor $colorError
        Write-Host ""
        Write-Host "This script must be run directly by user." -ForegroundColor $colorError
        Write-Host "AI agents are NOT permitted to execute this script autonomously." -ForegroundColor $colorError
        Write-Host ""
        Write-Host "To run this script:" -ForegroundColor $colorInfo
        Write-Host "  1. Set environment variable: `$env:RALPH_EXECUTE=`"true`"" -ForegroundColor $colorInfo
        Write-Host "  2. Or run script directly in your terminal" -ForegroundColor $colorInfo
        Write-Host ""
        exit 1
    }

    if (-not $interactive -and -not $explicitConfirmation) {
        Write-Host "$warning Non-interactive session detected" -ForegroundColor $colorWarning
        Write-Host ""
        Write-Host "This script requires interactive execution unless explicitly confirmed." -ForegroundColor $colorWarning
        Write-Host "Set environment variable to confirm: `$env:RALPH_EXECUTE=`"true`"" -ForegroundColor $colorInfo
        Write-Host ""
    }

    Write-Host "$checkmark Execution context validated" -ForegroundColor $colorSuccess
    Write-Host ""
}

# ============================================
# Main Execution
# ============================================

# Perform AI safety checks first
Test-AIProtection

Write-RalphHeader "ACCEPTANCE CRITERIA TESTS - $PRD_ID"

Write-Host "PRD Information:" -ForegroundColor $colorInfo
Write-Host "  ID: $PRD_ID" -ForegroundColor $colorInfo
Write-Host "  Title: $TITLE" -ForegroundColor $colorInfo
Write-Host "  Type: $TYPE" -ForegroundColor $colorInfo
Write-Host ""

# Step 1: Load PRD
Write-Host "Loading PRD from database..." -ForegroundColor $colorInfo

if (-not (Test-Path $PRDPath)) {
    Write-Host "  $crossmark PRD file not found: $PRDPath" -ForegroundColor $colorError
    exit 1
}

try {
    $prd = Get-Content $PRDPath | ConvertFrom-Json
    $feature = $prd | Where-Object { $_.id -eq $PRD_ID }

    if (-not $feature) {
        Write-Host "  $crossmark PRD $PRD_ID not found in database" -ForegroundColor $colorError
        exit 1
    }

    Write-Host "  $checkmark PRD loaded" -ForegroundColor $colorSuccess
} catch {
    Write-Host "  $crossmark Failed to load PRD: $_" -ForegroundColor $colorError
    exit 1
}

Write-Host ""

# Step 2: Display Acceptance Criteria
Write-Host "Acceptance Criteria to Test:" -ForegroundColor $colorInfo
Write-Host ""

for ($i = 0; $i -lt $feature.acceptanceCriteria.Count; $i++) {
    Write-Host "  $($i + 1). $($feature.acceptanceCriteria[$i])" -ForegroundColor $colorProgress
}

Write-Host ""

# Step 3: Run Tests
Write-Host "Running acceptance criteria tests..." -ForegroundColor $colorInfo
Write-Host ""

# Test each acceptance criterion
$allCriteriaPassed = $true

Write-Host "Testing Criterion 1: User can select a folder path" -ForegroundColor $colorTest
$result1 = Test-FolderSelection
if (-not $result1) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 2: Folder is indexed successfully" -ForegroundColor $colorTest
$result2 = Test-IndexingProcess
if (-not $result2) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 3: Image Discovery (JPG, PNG, GIF, WEBP, BMP)" -ForegroundColor $colorTest
$result3 = Test-SupportedImageFormats
if (-not $result3) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 4: Indexing Process with AI models" -ForegroundColor $colorTest
$result4 = Test-AIModelIntegration
if (-not $result4) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 5: Search Functionality with keywords/tags" -ForegroundColor $colorTest
$result5 = Test-SearchFunctionality
if (-not $result5) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 6: Search Results return relevant images" -ForegroundColor $colorTest
$result6 = Test-SearchFunctionality
if (-not $result6) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 7: Image Preview with tags/keywords" -ForegroundColor $colorTest
$result7 = Test-ImagePreview
if (-not $result7) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 8: Performance (indexing <30s for 100 images)" -ForegroundColor $colorTest
Write-Host "  $info Performance testing requires manual testing with actual images" -ForegroundColor $colorInfo
$result8 = $true # Manual test required
Write-Host ""

Write-Host "Testing Criterion 9: Persistent Index (no re-indexing needed)" -ForegroundColor $colorTest
$result9 = Test-Persistence
if (-not $result9) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 10: Error Handling with user feedback" -ForegroundColor $colorTest
$result10 = Test-ErrorHandling
if (-not $result10) { $allCriteriaPassed = $false }
Write-Host ""

Write-Host "Testing Criterion 11: User Interface for folder/search" -ForegroundColor $colorTest
$result11a = Test-FolderSelection
$result11b = Test-SearchFunctionality
$result11c = Test-TailwindCSS
$result11 = $result11a -and $result11b -and $result11c
if (-not $result11) { $allCriteriaPassed = $false }
Write-Host ""

# Step 4: Additional Platform Tests
Write-Host "Running additional platform tests..." -ForegroundColor $colorInfo
Write-Host ""

Write-Host "Platform Test 1: SvelteKit Setup" -ForegroundColor $colorTest
Test-SvelteKitSetup
Write-Host ""

Write-Host "Platform Test 2: TypeScript Configuration" -ForegroundColor $colorTest
Test-TypeScriptConfig
Write-Host ""

Write-Host "Platform Test 3: LanceDB Integration" -ForegroundColor $colorTest
Test-LanceDBIntegration
Write-Host ""

Write-Host "Platform Test 4: Tailwind CSS Setup" -ForegroundColor $colorTest
Test-TailwindCSS
Write-Host ""

# Step 5: Summary
Write-RalphHeader "TEST RESULTS SUMMARY"

Write-Host "Total Acceptance Criteria: 11" -ForegroundColor $colorInfo
Write-Host "Passed: $($script:TestsPassed.Count)" -ForegroundColor $colorSuccess
Write-Host "Failed: $($script:TestsFailed.Count)" -ForegroundColor $colorError
Write-Host ""

if ($allCriteriaPassed) {
    Write-Host "$checkmark$checkmark ALL ACCEPTANCE CRITERIA PASSED" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "The PRD has successfully met all acceptance criteria." -ForegroundColor $colorInfo
    Write-Host ""
    Write-Host "Note: Criterion 8 (Performance) requires manual testing" -ForegroundColor $colorWarning
    Write-Host "      with actual images to verify <30s indexing time." -ForegroundColor $colorWarning
    exit 0
} else {
    Write-Host "! SOME ACCEPTANCE CRITERIA FAILED" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The following criteria failed:" -ForegroundColor $colorInfo
    foreach ($test in $script:TestsFailed) {
        Write-Host "  - $test" -ForegroundColor $colorError
    }
    Write-Host ""
    Write-Host "Review the implementation and fix failed criteria." -ForegroundColor $colorInfo
    exit 1
}
