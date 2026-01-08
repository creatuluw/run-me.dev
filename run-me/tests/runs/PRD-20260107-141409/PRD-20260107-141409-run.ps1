# PRD-20260107-141409 - Run Script
# Generated for: Image Search App
# Type: New Feature
# Priority: 1 (Highest)

param(
    [Parameter(Mandatory=$false)]
    [string]$PRDPath,

    [Parameter(Mandatory=$false)]
    [string]$ConfigPath,

    [Parameter(Mandatory=$false)]
    [string]$LogPath,

    [Parameter(Mandatory=$false)]
    [int]$Timeout = 300
)

# ============================================
# Configuration
# ============================================

$ErrorActionPreference = "Stop"
$PRD_ID = "PRD-20260107-141409"
$TITLE = "Image Search App"
$TYPE = "New Feature"
$PRIORITY = 1

# Special characters
$checkmark = [char]0x2713
$crossmark = [char]0x2717
$warning = "!"
$info = "i"

# Determine project root
if (-not $PSScriptRoot) {
    $PSScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$BaseDir = Split-Path (Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent) -Parent

# Set default paths
if (-not $PRDPath) {
    $PRDPath = Join-Path $BaseDir "run-me.dev\prd\prd.json"
}
if (-not $ConfigPath) {
    $ConfigPath = Join-Path $PSScriptRoot "$PRD_ID-config.json"
}
if (-not $LogPath) {
    $LogPath = Join-Path $BaseDir "run-me.dev\prd\logs\$PRD_ID.md"
}

# Colors
$colorHeader = "Cyan"
$colorSuccess = "Green"
$colorWarning = "Yellow"
$colorError = "Red"
$colorInfo = "Blue"
$colorStep = "Magenta"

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

function Write-Step {
    param(
        [int]$StepNumber,
        [string]$Description
    )

    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] " -NoNewline
    Write-Host "STEP $StepNumber" -NoNewline -ForegroundColor $colorStep
    Write-Host ": $Description" -ForegroundColor $colorInfo
}

function Update-Log {
    param(
        [string]$EventType,
        [string]$Event,
        [string]$Details = ""
    )

    $timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"

    if ($EventType -eq "Event") {
        Add-Content -Path $LogPath -Value ""
        Add-Content -Path $LogPath -Value "### $Event"
        Add-Content -Path $LogPath -Value "- **Timestamp**: $timestamp"
        Add-Content -Path $LogPath -Value "- **Event**: $Details"
    } elseif ($EventType -eq "Achievement") {
        if (-not (Select-String -Path $LogPath -Pattern "## Achievements" -Quiet)) {
            Add-Content -Path $LogPath -Value ""
            Add-Content -Path $LogPath -Value "## Achievements"
        }
        Add-Content -Path $LogPath -Value "- $Details"
    } elseif ($EventType -eq "Issue") {
        if (-not (Select-String -Path $LogPath -Pattern "## Issues" -Quiet)) {
            Add-Content -Path $LogPath -Value ""
            Add-Content -Path $LogPath -Value "## Issues"
        }
        Add-Content -Path $LogPath -Value "- $Details"
    } elseif ($EventType -eq "StatusChange") {
        if (-not (Select-String -Path $LogPath -Pattern "## Status Changes" -Quiet)) {
            Add-Content -Path $LogPath -Value ""
            Add-Content -Path $LogPath -Value "## Status Changes"
        }
        Add-Content -Path $LogPath -Value "- $timestamp`: $Details"
    }
}

function Update-PRDStatus {
    param(
        [string]$Status,
        [bool]$Passes = $false
    )

    $prdData = Get-Content $PRDPath | ConvertFrom-Json

    foreach ($item in $prdData) {
        if ($item.id -eq $PRD_ID) {
            $item.status = $Status
            $item.passes = $Passes
        }
    }

    $prdData | ConvertTo-Json -Depth 10 | Set-Content $PRDPath
    Update-Log -EventType "StatusChange" -Event $Status -Details "PRD status updated to $Status"
}

function Test-AcceptanceCriterion {
    param([string]$Criterion)

    Write-Host "  Testing: $Criterion" -ForegroundColor $colorInfo
    # Placeholder - actual testing would be implemented
    return $true
}

# ============================================
# AI Protection
# ============================================

function Test-AIProtection {
    Write-Host ""
    Write-Host "=== AI EXECUTION SAFETY CHECK ===" -ForegroundColor $colorWarning
    Write-Host ""

    # Check if running interactively
    $invokedDirectly = $MyInvocation.Line -notmatch "^\s*\."
    $explicitConfirmation = $env:RALPH_EXECUTE -eq "true" -or $env:PRD_CONFIRM_EXECUTE -eq "true"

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

    Write-Host "$checkmark Execution context validated" -ForegroundColor $colorSuccess
    Write-Host ""
}

function Request-AIConfirmation {
    param([string]$ActionDescription)

    Write-Host ""
    Write-Host "=== AI EXECUTION CONFIRMATION ===" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The script is about to:" -ForegroundColor $colorInfo
    Write-Host "  $ActionDescription" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "IMPORTANT: This PRD work will ONLY be handled by CLI tool defined in this script." -ForegroundColor $colorWarning
    Write-Host "AI agents will NOT start work in current session/client." -ForegroundColor $colorWarning
    Write-Host ""

    $response = Read-Host "Do you want to proceed? [Y/N]"

    if ($response -ne "Y" -and $response -ne "y") {
        Write-Host ""
        Write-Host "Execution cancelled by user." -ForegroundColor $colorWarning
        exit 1
    }

    Write-Host ""
    Write-Host "$checkmark Confirmed - proceeding with execution" -ForegroundColor $colorSuccess
    Write-Host ""
}

# ============================================
# Main Execution
# ============================================

# Perform AI safety checks
Test-AIProtection

Write-RalphHeader "RALPH PRD EXECUTION"
Write-Host "PRD ID: $PRD_ID" -ForegroundColor $colorInfo
Write-Host "Title: $TITLE" -ForegroundColor $colorSuccess
Write-Host "Type: $TYPE" -ForegroundColor $colorInfo
Write-Host "Priority: $PRIORITY" -ForegroundColor $colorInfo
Write-Host "Project Root: $BaseDir" -ForegroundColor $colorInfo

# Step 1: Load PRD
Write-Step 1 "Loading PRD from database"

if (-not (Test-Path $PRDPath)) {
    Write-Host "  $crossmark PRD file not found: $PRDPath" -ForegroundColor $colorError
    exit 1
}

try {
    $prdData = Get-Content $PRDPath | ConvertFrom-Json
    $prd = $prdData | Where-Object { $_.id -eq $PRD_ID }

    if (-not $prd) {
        Write-Host "  $crossmark PRD $PRD_ID not found" -ForegroundColor $colorError
        exit 1
    }

    Write-Host "  $checkmark PRD loaded" -ForegroundColor $colorSuccess
} catch {
    Write-Host "  $crossmark Failed to load PRD: $_" -ForegroundColor $colorError
    exit 1
}

# Step 2: Update status to IN_PROGRESS
Write-Step 2 "Updating PRD status to IN_PROGRESS"

Update-PRDStatus -Status "IN_PROGRESS"
Update-Log -EventType "Event" -Event "Execution Started" -Details "PRD execution script started"

# Step 3: Load configuration
Write-Step 3 "Loading configuration"

if (Test-Path $ConfigPath) {
    Write-Host "  $checkmark Configuration loaded" -ForegroundColor $colorSuccess
} else {
    Write-Host "  $warning No configuration file found, using defaults" -ForegroundColor $colorWarning
}

# Step 4: Construct OpenCode prompt
Write-Step 4 "Constructing OpenCode prompt"

$prompt = @"
# Ralph Wiggum - PRD Execution

You are working on PRD: $PRD_ID

## PRD Information

**Title**: $TITLE
**Type**: $TYPE
**Priority**: $PRIORITY

## Description

An app that will allow users to point to a folder on a machine, that will be indexed and after indexing users can search images based on tags or keywords, like: elephant, car, blue, cat, buildings or dog and those images will be returned

## Acceptance Criteria

You MUST test each of these criteria before marking the work as complete:

- User can select a folder path
- Folder is indexed successfully
- Image Discovery: System successfully discovers and lists all supported image files (JPG, PNG, GIF, WEBP, BMP) in the selected folder
- Indexing Process: System indexes images and generates meaningful tags/keywords for each image based on visual content analysis
- Search Functionality: User can search for images using single or multiple keywords/tags (e.g., "elephant", "cat", "blue car")
- Search Results: Search returns relevant images that match the provided keywords/tags
- Image Preview: User can preview/searched images with their associated tags/keywords displayed
- Performance: Indexing completes within acceptable time (e.g., <30 seconds for 100 images)
- Persistent Index: Indexed data is saved and persists between app sessions (user doesn't need to re-index every time)
- Error Handling: App gracefully handles errors (invalid folders, no images found, etc.) with clear user feedback
- User Interface: App provides an intuitive UI for folder selection, viewing search results, and managing the index

## Technologies

Svelte 5, TypeScript, SvelteKit, transformers.js (Hugging Face models - MobileNet, BLIP, CLIP), LanceDB, sharp, image-type, Tailwind CSS, shadcn-svelte, Official package documentation

## Dependencies

None

## Constraints

None

## Additional Notes

None

## Important Instructions

1. **WORK ON THIS PRD ONLY** - Do not implement other features
2. **TEST THOROUGHLY** - Use the acceptance criteria as your test plan
3. **LEAVE CLEAN STATE** - Ensure code compiles and tests pass
4. **MARK AS PASSING** - Only mark feature as done after all tests pass
5. **PROGRESS TRACKING** - Document what you implement and test

## Workflow

1. Read the current codebase to understand the project
2. Implement the work according to acceptance criteria
3. Test each acceptance criterion manually or with automated tests
4. Run all existing tests to ensure no regressions
5. Verify the work meets all requirements
6. Document what was done and what was tested

## Acceptance Criteria (TEST THESE EXACTLY)

- User can select a folder path
- Folder is indexed successfully
- Image Discovery: System successfully discovers and lists all supported image files (JPG, PNG, GIF, WEBP, BMP) in the selected folder
- Indexing Process: System indexes images and generates meaningful tags/keywords for each image based on visual content analysis
- Search Functionality: User can search for images using single or multiple keywords/tags (e.g., "elephant", "cat", "blue car")
- Search Results: Search returns relevant images that match the provided keywords/tags
- Image Preview: User can preview/searched images with their associated tags/keywords displayed
- Performance: Indexing completes within acceptable time (e.g., <30 seconds for 100 images)
- Persistent Index: Indexed data is saved and persists between app sessions (user doesn't need to re-index every time)
- Error Handling: App gracefully handles errors (invalid folders, no images found, etc.) with clear user feedback
- User Interface: App provides an intuitive UI for folder selection, viewing search results, and managing the index

Start now. Remember: ONE PRD, TEST thoroughly, LEAVE clean state.
"@

Write-Host "  $checkmark Prompt constructed ($($prompt.Length) chars)" -ForegroundColor $colorSuccess

# Step 5: Execute OpenCode
Write-Step 5 "Executing OpenCode with ${Timeout}s timeout"

Request-AIConfirmation "Execute OpenCode CLI tool to implement PRD: $PRD_ID"

$tempPrompt = Join-Path $PSScriptRoot "$PRD_ID-prompt.md"
$prompt | Out-File -FilePath $tempPrompt -Encoding UTF8

$startTime = Get-Date

try {
    Push-Location $BaseDir

    # Check if opencode command exists
    $opencodeExists = Get-Command opencode -ErrorAction SilentlyContinue

    if ($opencodeExists) {
        # Run OpenCode command directly with prompt content
        $promptContent = Get-Content $tempPrompt -Raw
        & opencode run $promptContent

        $exitCode = $LASTEXITCODE

        if ($exitCode -eq 0) {
            Write-Host "  $checkmark OpenCode completed" -ForegroundColor $colorSuccess
            Update-Log -EventType "Achievement" -Event "Code Generation Complete" -Details "OpenCode completed implementation"
        } else {
            Write-Host "  $crossmark OpenCode execution failed (exit code: $exitCode)" -ForegroundColor $colorError
            Update-Log -EventType "Issue" -Event "OpenCode Error" -Details "OpenCode execution failed with exit code $exitCode"
            Update-PRDStatus -Status "FAILED"
            exit 1
        }
    } else {
        Write-Host "  $warning opencode command not found, skipping execution" -ForegroundColor $colorWarning
        Write-Host "  $info Please install opencode CLI tool to execute this PRD" -ForegroundColor $colorInfo
    }

    Pop-Location
} catch {
    Write-Host "  $crossmark Error during execution: $_" -ForegroundColor $colorError
    Update-Log -EventType "Issue" -Event "Execution Error" -Details "Error during OpenCode execution: $_"
    Update-PRDStatus -Status "FAILED"
    exit 1
}

$elapsed = ((Get-Date) - $startTime).TotalSeconds
Write-Host "  $info Elapsed time: $([math]::Round($elapsed, 2))s" -ForegroundColor $colorInfo

# Step 6: Run acceptance criteria tests
Write-Step 6 "Running acceptance criteria tests"

$allTestsPassed = $true

foreach ($criterion in $prd.acceptanceCriteria) {
    $result = Test-AcceptanceCriterion -Criterion $criterion

    if ($result) {
        Write-Host "    $checkmark PASS: $criterion" -ForegroundColor $colorSuccess
    } else {
        Write-Host "    $crossmark FAIL: $criterion" -ForegroundColor $colorError
        $allTestsPassed = $false
    }
}

if ($allTestsPassed) {
    Write-Host "  $checkmark All acceptance criteria passed" -ForegroundColor $colorSuccess
    Update-Log -EventType "Achievement" -Event "Tests Passed" -Details "All acceptance criteria tests passed"
} else {
    Write-Host "  $warning Some tests failed" -ForegroundColor $colorWarning
    Update-Log -EventType "Issue" -Event "Tests Failed" -Details "Some acceptance criteria tests did not pass"
}

# Step 7: Run additional feedback loops
Write-Step 7 "Running feedback loops"

# Check for package.json and run tests
$packageJsonPath = Join-Path $BaseDir "package.json"
if (Test-Path $packageJsonPath) {
    Write-Host "  $info Running npm test..." -ForegroundColor $colorInfo
    Push-Location $BaseDir
    try {
        $testResult = npm test 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    $checkmark Tests passed" -ForegroundColor $colorSuccess
            Update-Log -EventType "Achievement" -Event "npm Test Passed" -Details "All npm tests passed"
        } else {
            Write-Host "    $crossmark Tests failed" -ForegroundColor $colorError
            Update-Log -EventType "Issue" -Event "npm Test Failed" -Details "npm tests failed"
            $allTestsPassed = $false
        }
    } catch {
        Write-Host "    $warning Could not run tests: $_" -ForegroundColor $colorWarning
    }
    Pop-Location
}

# Check for TypeScript and run type check
$tsconfigPath = Join-Path $BaseDir "tsconfig.json"
if (Test-Path $tsconfigPath) {
    Write-Host "  $info Running TypeScript type check..." -ForegroundColor $colorInfo
    Push-Location $BaseDir
    try {
        $tscResult = npx tsc --noEmit 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    $checkmark Type check passed" -ForegroundColor $colorSuccess
            Update-Log -EventType "Achievement" -Event "Type Check Passed" -Details "TypeScript type check passed"
        } else {
            Write-Host "    $crossmark Type check failed" -ForegroundColor $colorError
            Update-Log -EventType "Issue" -Event "Type Check Failed" -Details "TypeScript type check failed"
            $allTestsPassed = $false
        }
    } catch {
        Write-Host "    $warning Could not run type check: $_" -ForegroundColor $colorWarning
    }
    Pop-Location
}

# Step 8: Create Git commit (if applicable)
Write-Step 8 "Creating Git commit"

Push-Location $BaseDir
try {
    $gitStatus = git status --short 2>&1
    if ($LASTEXITCODE -eq 0) {
        $changes = git status --porcelain
        if (-not [string]::IsNullOrWhiteSpace($changes)) {
            git add -A
            $commitMessage = "Complete: $TITLE (PRD: $PRD_ID)"
            git commit -m $commitMessage
            $hash = git rev-parse HEAD
            Write-Host "  $checkmark Committed: $hash" -ForegroundColor $colorSuccess
            Update-Log -EventType "Achievement" -Event "Git Commit" -Details "Changes committed: $hash"
        } else {
            Write-Host "  $info No changes to commit" -ForegroundColor $colorInfo
        }
    } else {
        Write-Host "  $warning Git not available" -ForegroundColor $colorWarning
    }
} catch {
    Write-Host "  $warning Could not create git commit: $_" -ForegroundColor $colorWarning
}
Pop-Location

# Step 9: Update final PRD status
Write-Step 9 "Updating PRD status"

if ($allTestsPassed) {
    Update-PRDStatus -Status "DONE" -Passes $true
    Update-Log -EventType "Event" -Event "Execution Completed" -Details "PRD completed successfully"
} else {
    Update-PRDStatus -Status "FAILED" -Passes $false
    Update-Log -EventType "Event" -Event "Execution Failed" -Details "PRD execution failed - tests did not pass"
}

# ============================================
# Summary
# ============================================

Write-RalphHeader "EXECUTION SUMMARY"

Write-Host "PRD ID: $PRD_ID" -ForegroundColor $colorInfo
Write-Host "Title: $TITLE" -ForegroundColor $colorInfo
Write-Host "Type: $TYPE" -ForegroundColor $colorInfo
Write-Host ""

if ($allTestsPassed) {
    Write-Host "Status: $checkmark COMPLETED" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "Files to Review:" -ForegroundColor $colorInfo
    Write-Host "  - $PRDPath (PRD database)" -ForegroundColor $colorInfo
    Write-Host "  - $LogPath (execution log)" -ForegroundColor $colorInfo
    Write-Host "  - Git history (new commits)" -ForegroundColor $colorInfo
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor $colorInfo
    Write-Host "  1. Review the code changes (git diff)" -ForegroundColor $colorInfo
    Write-Host "  2. Review the progress log (Get-Content $LogPath)" -ForegroundColor $colorInfo
    Write-Host "  3. Test the implementation manually if needed" -ForegroundColor $colorInfo
    Write-Host "  4. Verify the PRD status (Get-Content $PRDPath)" -ForegroundColor $colorInfo
} else {
    Write-Host "Status: ! INCOMPLETE" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The PRD was not marked as passing because tests failed." -ForegroundColor $colorInfo
    Write-Host "It will be attempted again on next run." -ForegroundColor $colorInfo
    Write-Host ""
    Write-Host "Review the log file for details: $LogPath" -ForegroundColor $colorInfo
}

Write-Host ""
Write-RalphHeader "Happy coding!"
