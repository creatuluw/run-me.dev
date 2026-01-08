# Template Fix Patterns & Best Practices

This document documents the patterns discovered and fixes applied to Ralph template scripts to ensure AI protection, proper syntax, and cross-platform compatibility.

## Table of Contents

1. [Path Resolution Patterns](#path-resolution-patterns)
2. [Unicode Character Handling](#unicode-character-handling)
3. [String Interpolation Best Practices](#string-interpolation-best-practices)
4. [AI Protection Implementation](#ai-protection-implementation)
5. [Environment Variable Defaults](#environment-variable-defaults)
6. [Error Handling & Logging](#error-handling--logging)
7. [Cross-Platform Considerations](#cross-platform-considerations)
8. [Testing Checklist](#testing-checklist)

---

## Path Resolution Patterns

### The Problem
Templates assumed a fixed directory structure that didn't match actual deployment scenarios:

```powershell
# ❌ Original (hard-coded levels)
$BaseDir = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
```

### The Solution
Use relative navigation based on `PSScriptRoot`:

```powershell
# ✅ Fixed (1 level up to prd directory)
$BaseDir = Split-Path $PSScriptRoot -Parent
$PRDPath = Join-Path $BaseDir "prd.json"
$LogPath = Join-Path $BaseDir "prd\logs\$PRD_ID.md"
```

**Pattern to follow:**
- `$PSScriptRoot` = Script's directory (e.g., `E:\run-me.dev\run-me.dev\prd\runs\WEBAPP-20250107-001\`)
- `Split-Path $PSScriptRoot -Parent` = Parent directory (e.g., `E:\run-me.dev\run-me.dev\prd\runs\`)
- Add more `-Parent` calls to go up more levels
- Use `Join-Path` to construct paths safely

**Bash equivalent:**
```bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"  # One level up
PRD_PATH="${BASE_DIR}/prd.json"
```

---

## Unicode Character Handling

### The Problem
Direct Unicode characters in strings caused parsing errors and encoding issues:

```powershell
# ❌ Direct Unicode in strings
Write-Host "✓ Success" -ForegroundColor Green
Write-Host "✗ Failed" -ForegroundColor Red
Write-Host "⚠ Warning" -ForegroundColor Yellow
```

### The Solution
Define character variables at the script level:

```powershell
# ✅ Character variables
$checkmark = [char]0x2713    # ✓
$crossmark = [char]0x2717   # ✗
$warning = "!"                # ! (ASCII)
$info = "i"                  # i (ASCII)

# Use in strings
Write-Host "$checkmark Success" -ForegroundColor $colorSuccess
Write-Host "$crossmark Failed" -ForegroundColor $colorError
```

**Bash equivalent:**
```bash
# Character variables
checkmark=$'\u2713'    # ✓
crossmark=$'\u2717'   # ✗

# Use in echo
echo -e "${color_success}${checkmark} Success${color_reset}"
```

**Character Codes Reference:**
- `0x2713` = ✓ (Checkmark)
- `0x2717` = ✗ (Crossmark)
- `0x26A0` = ⚠ (Warning symbol)
- `0x2139` = ℹ (Info symbol)
- `0x23F1` = ⏱ (Timer)
- `0x1F680` = 🚀 (Rocket emoji - AVOID, can't use [char] in older PowerShell)

---

## String Interpolation Best Practices

### The Problem
Complex expressions inside string interpolation caused parser errors:

```powershell
# ❌ Ternary operator inside string
Write-Host "║$padding$Title$padding$([Math]::Ceiling((80 - $Title.Length - 2) / 2) % 2 ? " " : "║" -ForegroundColor Cyan
```

### The Solution
Calculate values separately, then use in strings:

```powershell
# ✅ Separate calculation
$totalPadding = 80 - $Title.Length - 2
$leftPadding = " " * [Math]::Floor($totalPadding / 2)
$rightPadding = " " * [Math]::Ceiling($totalPadding / 2)

# Use in string
Write-Host "║${leftPadding}${Title}${rightPadding}║" -ForegroundColor Cyan
```

**Pattern to follow:**
1. Calculate complex values in separate statements
2. Use simple variable interpolation (`$var` or `${var}`)
3. Avoid ternary operators (`? :`) inside strings
4. Keep string literals simple and readable

---

## AI Protection Implementation

### Overview
Scripts must prevent autonomous AI execution while allowing user control.

### Core Functions

#### 1. AI Safety Check Function

```powershell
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

    # Block AI execution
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
        Write-Host "This PRD work will only be handled by CLI tool defined in this script." -ForegroundColor $colorWarning
        exit 1
    }

    # Warn on non-interactive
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
```

#### 2. User Confirmation Function

```powershell
function Request-AIConfirmation {
    param([string]$ActionDescription)

    Write-Host ""
    Write-Host "=== AI EXECUTION CONFIRMATION ===" -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "The script is about to:" -ForegroundColor $colorInfo
    Write-Host "  $ActionDescription" -ForegroundColor $colorSuccess
    Write-Host ""
    Write-Host "IMPORTANT: This PRD work will ONLY be handled by CLI tool defined in this script." -ForegroundColor $colorWarning
    Write-Host "AI agents will NOT start work in the current session/client." -ForegroundColor $colorWarning
    Write-Host ""
    Write-Host "Do you want to proceed?" -ForegroundColor $colorInfo
    Write-Host "  [Y] Yes  [N] No  [C] Cancel" -ForegroundColor $colorInfo

    $response = Read-Host "Your choice"

    if ($response -ne "Y" -and $response -ne "y") {
        Write-Host ""
        Write-Host "Execution cancelled by user." -ForegroundColor $colorWarning
        exit 1
    }

    Write-Host ""
    Write-Host "$checkmark Confirmed - proceeding with execution" -ForegroundColor $colorSuccess
    Write-Host ""
}
```

### Bash Equivalent

```bash
test_ai_protection() {
    echo ""
    echo -e "${color_warning}=== AI EXECUTION SAFETY CHECK ===${color_reset}"
    echo ""

    # Check if being run directly
    local invoked_directly=true
    if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
        invoked_directly=false
    fi

    # Check for explicit confirmation
    local explicit_confirmation=false
    if [[ "${RALPH_EXECUTE:-false}" == "true" ]] || [[ "${PRD_CONFIRM_EXECUTE:-false}" == "true" ]]; then
        explicit_confirmation=true
    fi

    # Block AI execution
    if [ "$invoked_directly" == "false" ] && [ "$explicit_confirmation" == "false" ]; then
        echo -e "${color_error}${crossmark} SECURITY VIOLATION DETECTED${color_reset}"
        exit 1
    fi

    echo -e "${color_success}${checkmark} Execution context validated${color_reset}"
    echo ""
}
```

### Usage Patterns

**Normal execution (user-run):**
```powershell
# User runs interactively
.\script.ps1

# Will trigger AI protection and prompt for confirmation
```

**Automated execution (CI/CD):**
```powershell
# Allow AI to proceed
$env:RALPH_EXECUTE='true'; .\script.ps1

# Bash equivalent
RALPH_EXECUTE=true ./script.sh
```

---

## Environment Variable Defaults

### The Problem
Scripts fail if environment variables are unset:

```bash
# ❌ Errors if variable not set
if [ "$RALPH_EXECUTE" == "true" ]; then  # Error: unbound variable
    echo "Proceeding"
fi
```

### The Solution
Always provide default values:

```bash
# ✅ Default with fallback
if [ "${RALPH_EXECUTE:-false}" == "true" ]; then
    echo "Proceeding"
fi
```

**Pattern to follow:**
- Use `${VAR:-default}` syntax in bash
- Use `$env:VAR -eq "value"` checks in PowerShell (PowerShell treats unset as falsy)
- Provide sensible defaults (usually `false` for flags)

---

## Error Handling & Logging

### The Problem
Missing error handling causes scripts to fail silently or crash:

```powershell
# ❌ No error handling
$config = Get-Content $ConfigPath | ConvertFrom-Json
# Script continues even if file doesn't exist
```

### The Solution

Always wrap critical operations in try-catch blocks:

```powershell
# ✅ Comprehensive error handling
try {
    $config = Get-Content $ConfigPath | ConvertFrom-Json
    Write-Host "  $checkmark Configuration loaded" -ForegroundColor $colorSuccess
} catch {
    Write-Host "  $crossmark Failed to load configuration: $_" -ForegroundColor $colorWarning
    $config = @{}  # Fallback to default
}
```

### Logging Best Practices

```powershell
function Update-Log {
    param(
        [string]$EventType,
        [string]$Event,
        [string]$Details = ""
    )

    $timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"

    # Ensure log directory exists
    $logDir = Split-Path $LogPath -Parent
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }

    # Add to log file
    Add-Content -Path $LogPath -Value "### $Event"
    Add-Content -Path $LogPath -Value "- **Timestamp**: $timestamp"
    Add-Content -Path $LogPath -Value "- **Event**: $Details"
}
```

---

## Cross-Platform Considerations

### Path Separators

**Windows:**
```powershell
$PRDPath = Join-Path $BaseDir "prd\prd.json"
```

**Unix/Linux:**
```bash
PRD_PATH="${BASE_DIR}/prd/prd.json"
```

### Line Endings

- Ensure files use CRLF (`\r\n`) for Windows compatibility
- Git should have `core.autocrlf` set to `true`

### Character Encoding

- Save files with UTF-8 encoding:
  ```powershell
  Out-File $PRDPath -Encoding utf8
  ```

---

## Testing Checklist

Before deploying any template change, verify:

### Syntax Validation

**PowerShell:**
```powershell
[Management.Automation.PSParser]::Tokenize((Get-Content $script -Raw), [ref]$null)
```

**Bash:**
```bash
bash -n script.sh
```

### AI Protection Testing

1. **Test direct execution:** Should pass AI protection
2. **Test sourcing:** Should block execution unless env var set
3. **Test env override:** `RALPH_EXECUTE=true` should bypass protections
4. **Test non-interactive:** Should warn but continue if env set

### Character Display Testing

1. **Unicode rendering:** Verify checkmarks display correctly
2. **Color output:** Verify color codes don't cause issues
3. **Encoding:** Test with UTF-8 locale

### Path Resolution Testing

1. **Absolute paths:** Verify all paths resolve correctly
2. **Relative paths:** Test from different directories
3. **Directory existence:** Ensure log directories are created if needed

---

## Common Mistakes to Avoid

### ❌ Don't Do

1. **Don't use direct Unicode in strings**
   ```powershell
   Write-Host "✓ Done"  # Can cause encoding issues
   ```

2. **Don't use complex expressions in interpolation**
   ```powershell
   Write-Host "Result: $(if ($x) { $y } else { $z })"  # Hard to read
   ```

3. **Don't assume paths are hard-coded**
   ```powershell
   $PRDPath = "C:\project\prd.json"  # Won't work everywhere
   ```

4. **Don't skip error handling**
   ```powershell
   $prd = Get-Content $PRDPath | ConvertFrom-Json  # Fails silently
   ```

5. **Don't use undefined variables**
   ```bash
   if [ "$UNDEFINED_VAR" == "true" ]; then  # Errors
   ```

### ✅ Do Instead

1. **Define character variables**
   ```powershell
   $checkmark = [char]0x2713
   Write-Host "$checkmark Done"
   ```

2. **Calculate before using in strings**
   ```powershell
   $result = if ($x) { $y } else { $z }
   Write-Host "Result: $result"
   ```

3. **Use $PSScriptRoot for path resolution**
   ```powershell
   $BaseDir = Split-Path $PSScriptRoot -Parent
   $PRDPath = Join-Path $BaseDir "prd.json"
   ```

4. **Wrap in try-catch blocks**
   ```powershell
   try {
       $prd = Get-Content $PRDPath | ConvertFrom-Json
       Write-Host "  $checkmark Loaded" -ForegroundColor $colorSuccess
   } catch {
       Write-Host "  $crossmark Failed: $_" -ForegroundColor $colorError
   }
   ```

5. **Provide defaults for environment variables**
   ```bash
   if [ "${VAR:-default}" == "value" ]; then
       echo "Proceeding"
   fi
   ```

---

## Summary

### Key Principles

1. **Safety First:** AI protection is mandatory for all execution scripts
2. **Explicit Paths:** Always resolve paths dynamically from `$PSScriptRoot`
3. **Character Safety:** Use variables, not direct Unicode characters
4. **Clear Code:** Calculate complex values separately, then interpolate
5. **Robust Error Handling:** Wrap all critical operations in try-catch
6. **Cross-Platform:** Support both Windows and Unix-like systems
7. **Test Everything:** Validate syntax, AI protection, and paths before deployment

### Files to Update

When making changes to templates:

1. **`/tpl/templates/base-run-script.ps1`** - Main execution script
2. **`/tpl/templates/base-run-script.sh`** - Bash version
3. **`/tpl/templates/base-test.ps1`** - Test script
4. **`/tpl/templates/base-test.sh`** - Bash test script

### Files to Document

1. **`docs/template-fixes.md`** - This file (keep updated)
2. **Update RUN-ME.md** - Reference this file for developers

---

## References

- [RUN-ME.md](../RUN-ME.md) - Main workflow documentation
- [QUICKSTART.md](../QUICKSTART.md) - Quick start guide
- [Template Files](../tpl/templates/) - Template directory

---

**Last Updated:** 2025-01-07
**Version:** 1.0
