# Troubleshooting Guide - Complete Reference

## Table of Contents

1. [Common Issues](#common-issues)
2. [Errors & Solutions](#errors--solutions)
3. [Debugging Techniques](#debugging-techniques)
4. [Recovery Procedures](#recovery-procedures)
5. [Preventive Measures](#preventive-measures)

---

## Common Issues

### Issue 1: Interview Not Starting

**Symptoms:**
- RUN-ME.md doesn't trigger interview
- AI doesn't ask questions
- Nothing happens after feeding file

**Causes:**
1. OpenCode not installed or not in PATH
2. RUN-ME.md file corrupted
3. AI misunderstanding instructions
4. Network connectivity issues

**Solutions:**

**Check OpenCode Installation:**
```powershell
opencode --version
```

If not installed, download from https://opencode.ai/

**Verify File Integrity:**
```powershell
Get-Content RUN-ME.md
# Should show interview instructions
```

**Clear OpenCode Cache:**
Follow OpenCode documentation for cache location and delete cache files

---

### Issue 2: PRD Not Created

**Symptoms:**
- Interview completes but PRD file not updated
- prd.json is empty or missing PRD
- No confirmation message

**Solutions:**

**Check File Locks:**
```powershell
Get-Process | Where-Object { $_.MainWindowTitle -like "prd.json" }
```

**Verify Permissions:**
```powershell
Test-Path prd\prd.json -PathType Leaf
$acl = Get-Acl prd\prd.json
```

**Validate JSON:**
```powershell
try {
    $prd = Get-Content prd\prd.json | ConvertFrom-Json
    Write-Host "JSON is valid" -ForegroundColor Green
} catch {
    Write-Host "JSON is invalid" -ForegroundColor Red
}
```

---

### Issue 3: Scripts Not Generated

**Symptoms:**
- PRD created but run folder missing
- Folder exists but no script files
- Error during script generation

**Solutions:**

**Check Templates:**
```powershell
Get-ChildItem run\templates
# Expected: base-run-script.ps1, base-prompt.md, base-config.json, base-test.ps1
```

**Verify Placeholder Syntax:**
```powershell
Get-Content run\templates\base-run-script.ps1 | Select-String -Pattern "{{.*}}"
# Should show all placeholders
```

**Check Disk Space:**
```powershell
Get-PSDrive C | Select-Object Used, Free
```

---

### Issue 4: Script Won't Execute

**Symptoms:**
- PowerShell says "execution of scripts is disabled"
- Error loading script
- Script exits immediately

**Solutions:**

**Check Execution Policy:**
```powershell
Get-ExecutionPolicy
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**Verify Script Syntax:**
```powershell
$scriptPath = "prd\runs\PRD-20250107-123456\PRD-20250107-123456-run.ps1"
$parseErrors = $null
$null = [System.Management.Automation.PSParser]::ParseFile($scriptPath, [ref]$parseErrors, $true)

if ($parseErrors) {
    Write-Host "Syntax errors found:" -ForegroundColor Red
    $parseErrors | ForEach-Object { Write-Host $_ }
}
```

**Verify Working Directory:**
```powershell
Get-Location
# Should be in prd\runs\<prd-id>\ folder
cd prd\runs\PRD-20250107-123456
```

---

### Issue 5: OpenCode Not Found

**Symptoms:**
- Error: 'opencode' is not recognized
- Command not found error
- Script fails when calling OpenCode

**Solutions:**

**Install OpenCode:**
Download from https://opencode.ai/ and follow installation instructions

**Add to PATH:**
```powershell
$env:Path += ";C:\path\to\opencode"
```

**Verify Installation:**
```powershell
opencode --version
```

---

### Issue 6: Execution Timeout

**Symptoms:**
- Script stops after 180 seconds (default)
- "OpenCode execution timed out" error
- Incomplete implementation

**Solutions:**

**Increase Timeout:**
Edit run script and change:
```powershell
$Timeout = 600  # 10 minutes instead of 3
```

**Split PRD:**
If PRD is too large, break into multiple smaller PRDs

**Optimize Prompt:**
Reduce prompt size for faster processing

---

### Issue 7: Tests Failing

**Symptoms:**
- Acceptance criteria tests fail
- Generated code doesn't work
- Validation errors

**Solutions:**

**Review Log File:**
```powershell
Get-Content prd\logs\PRD-20250107-123456.md | Select-String -Pattern "Error|Failed|Issue" -Context 0,5
```

**Review Generated Code:**
```powershell
git status
git diff
```

**Update PRD:**
If requirements were unclear, update acceptance criteria

---

### Issue 8: PRD Status Not Updating

**Symptoms:**
- Work completes but PRD status remains IN_PROGRESS
- `passes` field not set to true
- Status changes not persisted

**Solutions:**

**Manually Update Status:**
```powershell
$prds = Get-Content prd\prd.json | ConvertFrom-Json
$prd = $prds | Where-Object { $_.id -eq "PRD-20250107-123456" }
$prd.status = "DONE"
$prd.passes = $true
$prds | ConvertTo-Json -Depth 10 | Out-File prd\prd.json -Encoding utf8
```

**Verify PRD ID:**
```powershell
Get-Content prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "PRD-20250107-123456" }
```

---

### Issue 9: Git Operations Failing

**Symptoms:**
- Git commit fails
- "Nothing to commit" error
- Git command not found
- Repository issues

**Solutions:**

**Initialize Git:**
```powershell
git init
git add .
git commit -m "Initial commit with Ralph template"
```

**Check Status:**
```powershell
git status
```

**Verify Git Installation:**
```powershell
git --version
```

---

### Issue 10: Log File Not Updating

**Symptoms:**
- Log file stays empty during execution
- No new entries being written
- Log file locked

**Solutions:**

**Check Permissions:**
```powershell
Test-Path prd\logs\PRD-20250107-123456.md -PathType Leaf
$acl = Get-Acl prd\logs\PRD-20250107-123456.md
```

**Close File Handles:**
Close any programs that might have log file open

**Verify Log Path:**
```powershell
Add-Content -Path "prd\logs\PRD-20250107-123456.md" -Value "## Test Entry - $(Get-Date)"
```

---

## Debugging Techniques

### Technique 1: Enable Verbose Logging

```powershell
$VerbosePreference = "Continue"
$DebugPreference = "Continue"

Write-Verbose "Loading PRD from database..."
Write-Debug "PRD data: $($prd | ConvertTo-Json)"
```

### Technique 2: Use PowerShell Transcript

```powershell
Start-Transcript -Path "execution-transcript.txt"
# ... script execution ...
Stop-Transcript
```

### Technique 3: Step-by-Step Execution

```powershell
Write-Host "Step 1 complete" -ForegroundColor Green
Write-Host "Step 2 complete" -ForegroundColor Green
```

### Technique 4: Test Components Separately

```powershell
# Test 1: Can we load PRD?
$prd = Get-Content prd\prd.json | ConvertFrom-Json
Write-Host "PRD loaded: $($prd -ne $null)"

# Test 2: Can we invoke OpenCode?
opencode --version
```

---

## Recovery Procedures

### Recovery 1: Corrupted PRD Database

```powershell
# 1. Identify corruption
try {
    $prds = Get-Content prd\prd.json | ConvertFrom-Json
} catch {
    Write-Host "PRD database corrupted" -ForegroundColor Red
}

# 2. Restore from backup
Copy-Item prd.json.backup prd.json

# 3. If no backup, manually reconstruct
@() | ConvertTo-Json | Out-File prd\prd.json
```

### Recovery 2: Lost Interview Transcript

```powershell
# 1. Check if PRD still exists
$prd = Get-Content prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "PRD-20250107-123456" }

# 2. Recreate interview from PRD data
$content = @"
# Interview: $($prd.interviewId)

**Date**: $($prd.createdAt)
**PRD ID**: $($prd.id)
**Type**: $($prd.type)

## Summary

Recreated from PRD database entry.
"@

$content | Out-File "interviews\$($prd.interviewId).md" -Encoding utf8
```

---

## Preventive Measures

### Prevention 1: Regular Backups

```powershell
$backupDir = "backups\$(Get-Date -Format 'yyyyMMdd')"
New-Item -ItemType Directory -Path $backupDir -Force

Copy-Item prd\prd.json "$backupDir\prd.json"
Copy-Item interviews\* "$backupDir\interviews\" -Recurse
Copy-Item prd\runs\* "$backupDir\runs\" -Recurse
Copy-Item prd\logs\* "$backupDir\logs\" -Recurse

Write-Host "Backup created: $backupDir"
```

### Prevention 2: Validate Before Execution

```powershell
function Validate-PRD {
    param([string]$prdId)
    
    $prd = Get-Content prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq $prdId }
    if (-not $prd) {
        Write-Host "ERROR: PRD not found" -ForegroundColor Red
        return $false
    }
    
    Write-Host "Validation passed" -ForegroundColor Green
    return $true
}

Validate-PRD "PRD-20250107-123456"
```

### Prevention 3: Monitor System Resources

```powershell
Get-PSDrive | Format-Table Name, Used, Free
Get-Process | Where-Object { $_.ProcessName -eq "powershell" } | Format-Table Name, WorkingSet
```

---

## When to Ask for Help

Escalate issues if:

1. **Multiple attempts fail** - Tried 3+ solutions and issue persists
2. **System is broken** - Core functionality not working
3. **Data loss risk** - Risk of losing work or data
4. **Security concerns** - Potential security vulnerabilities

**Information to Provide:**
- Error messages (exact text)
- Steps taken
- System information (PowerShell version, OS, OpenCode version)
- Context (what you were trying to do)
- Log files (relevant excerpts)

**Resources:**
- Ralph Architecture: `dev/docs/ralph-architecture.md`
- Operating Manual: `dev/docs/ralph-operating-manual.md`
- PRD Creation Guide: `dev/docs/prd-creation-guide.md`

Remember: Most issues have simple solutions. Stay calm, check logs, and try systematic troubleshooting.