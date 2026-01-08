# Ralph Operating Manual - Complete Guide

## Table of Contents

1. [Getting Started](#getting-started)
2. [Creating Your First PRD](#creating-your-first-prd)
3. [Executing PRDs](#executing-prds)
4. [Monitoring Progress](#monitoring-progress)
5. [Managing PRDs](#managing-prds)
6. [Advanced Usage](#advanced-usage)
7. [Troubleshooting](#troubleshooting)
8. [Best Practices](#best-practices)

---

## Getting Started

### Prerequisites

Before using Ralph, ensure you have:

- **PowerShell 5.1+** (included with Windows 10/11)
- **OpenCode CLI** installed and configured
- **Git** (for version control, optional but recommended)
- **Text editor** (VS Code, Notepad++, etc.)

### Installation

1. **Clone or copy the Ralph template folder** to your workspace:
   ```powershell
   # If you have the template in a different location
   xcopy /E /I "path\to\ralph-template" "your\project\dev\"
   ```

2. **Verify the structure**:
   ```powershell
   cd your\project\dev
   dir
   # You should see: RUN-ME.md, README.md, quickstart.md, prd/, docs/, run/, interviews/
   ```

3. **Test OpenCode**:
   ```powershell
   opencode --version
   # Should display version information
   ```

### First-Time Setup

1. **Initialize Git repository** (if using version control):
   ```powershell
   cd your\project
   git init
   git add .
   git commit -m "Initial commit with Ralph template"
   ```

2. **Create initial PRD database**:
   ```powershell
   cd dev
   # The prd.json will be created automatically when you create your first PRD
   # Or copy from template:
   copy prd\prd.json.template prd\prd.json
   ```

3. **Review the template system**:
   ```powershell
   dir run\templates
   dir run\prompts
   dir run\configs
   # These folders contain the templates Ralph uses to generate scripts
   ```

---

## Creating Your First PRD

### Step 1: Initiate the Interview

To create a new PRD, you need to feed the `RUN-ME.md` file to OpenCode:

```powershell
# In PowerShell, navigate to your dev folder
cd your\project\dev

# Feed RUN-ME.md to OpenCode
# This will start the interactive interview process
opencode run "RUN-ME.md"
```

Or, if using OpenCode through another interface:

```
Provide the content of RUN-ME.md to OpenCode
```

### Step 2: Complete the Interview

The AI agent will ask you a series of questions. Here's how to answer each one effectively:

#### Question 1: What type of work is this?

**Options**: New Feature, Refactor, Bugfix, Other

**How to answer**:
- Choose the most appropriate category
- If selecting "Other", provide a brief explanation

**Example**:
```
Q: What type of work is this?
A: New Feature
```

#### Question 2: What is a short, descriptive title?

**Guidelines**:
- Keep it under 10 words
- Make it descriptive and clear
- Use action verbs when appropriate

**Examples**:
```
Good: "Add user authentication system"
Good: "Refactor database connection layer"
Good: "Fix login page redirect bug"

Bad: "Auth stuff"
Bad: "Database"
Bad: "Bug in login"
```

#### Question 3: Provide a detailed description

**Guidelines**:
- Explain the problem or opportunity
- Describe the desired outcome
- Include relevant context
- Mention any constraints or requirements

**Example**:
```
Q: Provide a detailed description of what needs to be done.
A: We need to implement a user authentication system that supports username/password 
login, password reset via email, and session management. The system should use JWT 
tokens for stateless authentication, bcrypt for password hashing, and include rate 
limiting to prevent brute force attacks. Users should be able to reset their passwords 
by receiving an email with a reset link that expires after 24 hours.
```

#### Question 4: What are the acceptance criteria?

**This is the most important question!**

**Guidelines**:
- List 3-7 specific, testable conditions
- Each criterion should be independently verifiable
- Include both happy path and error cases
- Write from user perspective
- Think like a QA tester

**Example**:
```
Q: What are the acceptance criteria?
A: 
1. Navigate to /login page and verify login form exists with username and password fields
2. Enter valid credentials (test/test123) and submit, verify redirect to /dashboard
3. Verify JWT authentication token is stored in localStorage after successful login
4. Enter invalid credentials and submit, verify error message "Invalid username or password"
5. Refresh the dashboard page and verify user remains logged in (token persists)
6. Click logout button, verify user is redirected to /login page
7. Verify localStorage token is removed after logout

[Continue listing criteria... Done when ready]
```

**Quality Checklist for Acceptance Criteria**:
- ✅ Each step is testable
- ✅ Each step can be verified independently
- ✅ Includes error conditions
- ✅ Uses specific values (test/test123) not vague descriptions
- ✅ Covers happy path AND edge cases
- ✅ Written from user's perspective (not implementation details)

#### Question 5: What is the priority level?

**Scale**: 1 (Highest) to 5 (Lowest)

**Guidelines**:
- Priority 0: Setup/infrastructure (highest)
- Priority 1: Core features/MVP (high)
- Priority 2: Important features (medium-high)
- Priority 3: Nice-to-have features (medium)
- Priority 4: Future enhancements (low)
- Priority 5: Low priority/deferrable (lowest)

**Example**:
```
Q: What is the priority level?
A: 1
(Explanation: This is a core feature needed for MVP)
```

#### Question 6: Are there any dependencies?

**Guidelines**:
- List other PRDs this work depends on
- List external systems or APIs required
- Be honest - if there are dependencies, state them

**Example**:
```
Q: Are there any dependencies on other work or systems?
A: 
- Depends on PRD-20250107-100000 (User database schema setup)
- Requires email service API to be configured
- No other dependencies
```

If there are no dependencies:
```
Q: Are there any dependencies on other work or systems?
A: No
```

#### Question 7: What technologies are involved?

**Guidelines**:
- List programming languages
- List frameworks and libraries
- List APIs or external services
- Be specific about versions if important

**Example**:
```
Q: What technologies, frameworks, or tools are involved?
A: 
- JavaScript/Node.js
- Express.js framework
- JWT (jsonwebtoken library)
- bcrypt (bcryptjs library)
- Nodemailer (for password reset emails)
- MongoDB (for user data storage)
```

#### Question 8: Are there any constraints or risks?

**Guidelines**:
- Mention performance requirements
- Security considerations
- Time constraints
- Technical limitations

**Example**:
```
Q: Are there any constraints, risks, or special considerations?
A: 
- Must handle at least 1000 concurrent login requests
- Password reset tokens must expire after exactly 24 hours
- Email delivery may have delays (handle gracefully)
- Must comply with GDPR data protection requirements
```

#### Question 9: Any additional notes?

**Guidelines**:
- Provide context that doesn't fit elsewhere
- Mention preferences or approaches
- Include relevant documentation links

**Example**:
```
Q: Any additional notes or context that would be helpful?
A: 
- Follow OWASP security best practices for authentication
- Use the same error message format as other authentication endpoints
- Reference: https://owasp.org/www-project-top-ten/
- Consider adding 2FA in future iterations (but not in this PRD)
```

### Step 3: Review the Recap

After completing the interview, the AI will present a comprehensive recap. **Review it carefully!**

**What to check**:
- ✅ Title is accurate and clear
- ✅ Description captures the full scope
- ✅ All acceptance criteria are listed
- ✅ Priority is appropriate
- ✅ Dependencies are correctly identified
- ✅ Technologies are complete
- ✅ No missing information

**If something is wrong**:
- Tell the AI: "No, I need to make changes"
- Specify what needs to be modified
- The AI will redo the relevant parts

**If everything is correct**:
- Tell the AI: "Yes, approved"
- The AI will proceed to create the PRD

### Step 4: PRD Creation

Once approved, the AI will:

1. **Generate unique IDs**:
   - Interview ID: `INT-{YYYYMMDD-HHMMSS}`
   - PRD ID: `PRD-{YYYYMMDD-HHMMSS}`

2. **Save interview transcript**:
   - Location: `/interviews/<interview-id>.md`
   - Contains the complete Q&A session

3. **Update PRD database**:
   - Location: `/prd/prd.json`
   - Appends new PRD entry (never overwrites)

4. **Generate scripts**:
   - Location: `/prd/runs/<prd-id>/`
   - Creates PRD-specific execution files

5. **Create log file**:
   - Location: `/prd/logs/<prd-id>.md`
   - Initialized with metadata

### Step 5: Review Generated Files

Before executing, review the generated files:

```powershell
# Navigate to the run folder
cd prd\runs\<prd-id>\

# List files
dir
# You should see:
# - <prd-id>-run.ps1
# - <prd-id>-prompt.md
# - <prd-id>-config.json
# - <prd-id>-test.ps1

# Review each file
notepad <prd-id>-run.ps1    # Main execution script
notepad <prd-id>-prompt.md  # OpenCode prompt
notepad <prd-id>-config.json # Configuration
notepad <prd-id>-test.ps1   # Test script
```

**Customization**: You can edit these files before execution if needed.

---

## Executing PRDs

### Step 1: Navigate to Run Folder

```powershell
cd your\project\dev\prd\runs\<prd-id>
```

### Step 2: Review the Execution Script

Open the main script:
```powershell
notepad <prd-id>-run.ps1
```

**What to check**:
- ✅ PRD ID and title are correct
- ✅ Acceptance criteria are listed
- ✅ Execution parameters are appropriate
- ✅ No syntax errors

### Step 3: Execute the Script

Run the PowerShell script:
```powershell
.\prd-id-run.ps1
```

**What happens**:
1. Script loads PRD from database
2. Reads configuration
3. Invokes OpenCode with generated prompt
4. OpenCode implements the work
5. Script runs automated tests
6. Updates PRD status
7. Writes execution logs
8. Creates Git commit (if configured)

**Execution time**: Depends on PRD complexity. Typical range: 5-30 minutes.

### Step 4: Monitor Progress

While executing, monitor progress in real-time:

**Option 1: Watch the log file** (in another PowerShell window):
```powershell
Get-Content your\project\dev\prd\logs\<prd-id>.md -Wait -Tail 20
```

**Option 2: Check the PRD status**:
```powershell
Get-Content your\project\dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "<prd-id>" }
```

**What to look for**:
- Script is running (no errors in console)
- Log file is being updated
- Progress is being made
- Tests are passing

### Step 5: Review Results

After execution completes:

1. **Check the log file**:
   ```powershell
   Get-Content your\project\dev\prd\logs\<prd-id>.md
   ```

2. **Verify the PRD status**:
   ```powershell
   # Should show status: "DONE" and passes: true
   Get-Content your\project\dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "<prd-id>" }
   ```

3. **Review generated code**:
   ```powershell
   # Check files that were created/modified
   git status
   git diff
   ```

4. **Test manually** (recommended):
   - Follow the acceptance criteria
   - Verify each criterion passes
   - Check for edge cases

### Step 6: Handle Issues

If execution fails or tests don't pass:

**Check the log file** for error messages:
```powershell
Get-Content your\project\dev\prd\logs\<prd-id>.md | Select-String -Pattern "Error|Failed|Issue" -Context 0,2
```

**Common issues**:
- OpenCode timeout
- Test failures
- Compilation errors
- Missing dependencies

**Solutions**:
1. Fix issues manually
2. Update PRD if acceptance criteria were unclear
3. Rerun the execution script
4. Or: create a new PRD for fixes

---

## Monitoring Progress

### Real-Time Monitoring

**Watch log file** (recommended):
```powershell
Get-Content dev\prd\logs\<prd-id>.md -Wait -Tail 30
```

This displays new log entries as they're added.

### Check PRD Status

**All PRDs**:
```powershell
Get-Content dev\prd\prd.json | ConvertFrom-Json | Format-Table id, title, status, priority -AutoSize
```

**Specific PRD**:
```powershell
Get-Content dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "<prd-id>" }
```

**Filter by status**:
```powershell
# Incomplete PRDs
Get-Content dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.status -ne "DONE" }

# Completed PRDs
Get-Content dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.status -eq "DONE" }

# In-progress PRDs
Get-Content dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.status -eq "IN_PROGRESS" }
```

### Timeline Tracking

Each PRD log file includes a timeline section showing:

- Creation timestamp
- Execution start
- Milestone completions
- Status changes
- Finalization

Example timeline from log file:
```markdown
## Timeline

### Created
- Timestamp: 2025-01-07T12:34:56Z
- Event: PRD created from interview INT-20250107-123456
- Status: TODO

### Execution Started
- Timestamp: 2025-01-07T13:00:00Z
- Event: Execution script started
- Status: IN_PROGRESS

### Milestone: Code Generation Complete
- Timestamp: 2025-01-07T13:15:30Z
- Event: OpenCode completed code generation
- Status: IN_PROGRESS

### Milestone: Tests Passed
- Timestamp: 2025-01-07T13:18:45Z
- Event: All acceptance criteria tests passed
- Status: IN_PROGRESS

### Completed
- Timestamp: 2025-01-07T13:20:00Z
- Event: PRD marked as DONE
- Status: DONE
```

### Achievement Tracking

Review achievements in the log file:
```powershell
Get-Content dev\prd\logs\<prd-id>.md | Select-String -Pattern "## Achievements" -Context 0,10
```

### Issue Tracking

Check for any issues encountered:
```powershell
Get-Content dev\prd\logs\<prd-id>.md | Select-String -Pattern "## Issues" -Context 0,10
```

---

## Managing PRDs

### Listing All PRDs

```powershell
$prds = Get-Content dev\prd\prd.json | ConvertFrom-Json
$prds | Format-Table id, title, type, status, priority -AutoSize
```

### Updating PRD Status

Sometimes you need to manually update PRD status:

**Edit the PRD JSON directly**:
```powershell
notepad dev\prd\prd.json
```

Find the PRD and update the `status` field:
```json
{
  "id": "PRD-20250107-123456",
  "status": "DONE",  // Change from TODO/IN_PROGRESS to DONE
  "passes": true      // Change to true if acceptance criteria met
}
```

**Or use PowerShell**:
```powershell
$prds = Get-Content dev\prd\prd.json | ConvertFrom-Json
$prd = $prds | Where-Object { $_.id -eq "<prd-id>" }
$prd.status = "DONE"
$prd.passes = $true
$prds | ConvertTo-Json -Depth 10 | Out-File dev\prd\prd.json -Encoding utf8
```

### Deleting a PRD

**Important**: PRDs should generally not be deleted as they provide history. If you must delete:

```powershell
$prds = Get-Content dev\prd\prd.json | ConvertFrom-Json
$prds = $prds | Where-Object { $_.id -ne "<prd-id>" }
$prds | ConvertTo-Json -Depth 10 | Out-File dev\prd\prd.json -Encoding utf8
```

**Note**: This removes the PRD from the database but does not delete:
- Interview transcript (`/interviews/<interview-id>.md`)
- Generated scripts (`/prd/runs/<prd-id>/`)
- Log file (`/prd/logs/<prd-id>.md`)

You should delete those manually if needed.

### Creating Dependencies Between PRDs

To set up dependencies:

1. **Create PRDs in order** (dependencies first)
2. **Reference dependent PRDs** in the `dependencies` field

Example:
```json
// PRD 1: User Database Setup
{
  "id": "PRD-20250107-100000",
  "title": "Create user database schema",
  "dependencies": null
}

// PRD 2: Authentication System
{
  "id": "PRD-20250107-110000",
  "title": "Implement authentication",
  "dependencies": "PRD-20250107-100000"
}
```

### Batching PRD Creation

You can create multiple PRDs in one session:

```powershell
# Feed RUN-ME.md to OpenCode
# Complete first interview and approve
# AI will ask: "Create another PRD?"
# Answer: "Yes"
# Repeat for additional PRDs
```

### Exporting PRD Data

**Export to CSV**:
```powershell
Get-Content dev\prd\prd.json | ConvertFrom-Json | 
Select-Object id, title, type, status, priority, createdAt | 
Export-Csv -Path prds.csv -NoTypeInformation
```

**Export to Markdown report**:
```powershell
$prds = Get-Content dev\prd\prd.json | ConvertFrom-Json
$output = "# PRD Report`n`n"
foreach ($prd in $prds) {
    $output += "## $($prd.id) - $($prd.title)`n"
    $output += "- **Status**: $($prd.status)`n"
    $output += "- **Priority**: $($prd.priority)`n"
    $output += "- **Type**: $($prd.type)`n`n"
}
$output | Out-File prd-report.md -Encoding utf8
```

---

## Advanced Usage

### Customizing Templates

If you need to modify how scripts are generated:

1. **Edit templates** in `/tpl/templates/`:
   ```powershell
   notepad dev\run\templates\base-run-script.ps1
   ```

2. **Add custom placeholders**:
   ```powershell
   # In template
   $CUSTOM_FIELD = "{{CUSTOM_PLACEHOLDER}}"
   
   # When generating scripts, AI will replace this
   ```

3. **Update RUN-ME.md** if needed to collect custom data

### Adding Custom Test Logic

Modify the test script template to include custom verification:

```powershell
# In dev\run\templates\base-test.ps1

function Test-AcceptanceCriteria {
    param([string]$criterion)
    
    Write-Host "Testing: $criterion" -ForegroundColor Cyan
    
    # Add your custom test logic here
    switch -Wildcard ($criterion) {
        "*login*" {
            Test-LoginFunctionality
        }
        "*database*" {
            Test-DatabaseConnection
        }
        default {
            Test-GenericCriterion $criterion
        }
    }
}
```

### Parallel PRD Execution

To run multiple PRDs in parallel:

```powershell
# In separate PowerShell windows
# Window 1
cd dev\prd\runs\prd-001
.\prd-001-run.ps1

# Window 2
cd dev\prd\runs\prd-002
.\prd-002-run.ps1

# Window 3
cd dev\prd\runs\prd-003
.\prd-003-run.ps1
```

**Note**: Ensure PRDs don't have conflicting dependencies or modify same files.

### Integrating with CI/CD

**Jenkins Pipeline Example**:
```groovy
pipeline {
    agent any
    stages {
        stage('Run Ralph PRD') {
            steps {
                dir('dev/prd/runs/prd-123') {
                    powershell '.\prd-123-run.ps1'
                }
            }
        }
        stage('Verify Results') {
            steps {
                powershell {
                    script {
                        def prd = readJSON file: 'dev/prd/prd.json'
                        def status = prd.find { it.id == 'prd-123' }.status
                        if (status != 'DONE') {
                            error("PRD not completed: ${status}")
                        }
                    }
                }
            }
        }
    }
}
```

**GitHub Actions Example**:
```yaml
name: Ralph PRD Execution

on:
  workflow_dispatch:
    inputs:
      prd_id:
        description: 'PRD ID to execute'
        required: true

jobs:
  execute-prd:
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v2
      - name: Execute PRD
        run: |
          cd dev/prd/runs/${{ github.event.inputs.prd_id }}
          ./${{ github.event.inputs.prd_id }}-run.ps1
      - name: Verify Results
        run: |
          $prd = Get-Content dev/prd/prd.json | ConvertFrom-Json
          $status = ($prd | Where-Object { $_.id -eq "${{ github.event.inputs.prd_id }}" }).status
          if ($status -ne "DONE") {
            Write-Error "PRD not completed: $status"
            exit 1
          }
```

### Automated PRD Scheduling

Schedule PRD execution using Windows Task Scheduler:

```powershell
# Create a scheduled task
$action = New-ScheduledTaskAction `
    -Execute "PowerShell.exe" `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\path\to\prd-run.ps1"

$trigger = New-ScheduledTaskTrigger `
    -Daily -At "2am"

Register-ScheduledTask `
    -TaskName "Run Ralph PRD" `
    -Action $action `
    -Trigger $trigger `
    -Description "Execute Ralph PRD automatically"
```

### Custom Logging

To add custom logging to execution scripts:

```powershell
# In generated run script
function Write-CustomLog {
    param(
        [string]$Message,
        [string]$Type = "Info"
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ"
    $logEntry = "### $Type`n- Timestamp: $timestamp`n- Event: $Message`n"
    
    Add-Content -Path "C:\path\to\prd\logs\$prd-id.md" -Value $logEntry
}

# Use in script
Write-CustomLog "Custom milestone completed" "Milestone"
```

### Environment-Specific Configurations

Create different configs for different environments:

```powershell
# dev\run\configs\dev.config.json
{
    "environment": "development",
    "database": "localhost",
    "apiUrl": "http://localhost:3000"
}

# dev\run\configs\prod.config.json
{
    "environment": "production",
    "database": "prod-db.example.com",
    "apiUrl": "https://api.example.com"
}
```

Modify script generation to use environment-specific config based on a parameter.

---

## Troubleshooting

### Common Issues and Solutions

#### Issue: OpenCode Not Found

**Error**: `'opencode' is not recognized as an internal or external command`

**Solution**:
```powershell
# Check if OpenCode is installed
opencode --version

# If not installed, download from https://opencode.ai/
# Add to PATH if needed
$env:Path += ";C:\path\to\opencode"
```

#### Issue: Script Execution Blocked

**Error**: `cannot be loaded because running scripts is disabled on this system`

**Solution**:
```powershell
# Check execution policy
Get-ExecutionPolicy

# Change to allow scripts (choose appropriate policy)
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser

# Or bypass for specific script
powershell -ExecutionPolicy Bypass -File .\prd-id-run.ps1
```

#### Issue: PRD Not Found in Database

**Error**: `PRD with id 'prd-id' not found in database`

**Solution**:
```powershell
# Check PRD exists
Get-Content dev\prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "<prd-id>" }

# If missing, recreate PRD by running interview again
# Or manually add PRD to prd.json
```

#### Issue: Template Not Found

**Error**: `Template file not found: /tpl/templates/base-run-script.ps1`

**Solution**:
```powershell
# Verify template exists
Get-ChildItem dev\run\templates

# If missing, copy from backup or recreate template
# Ensure path is correct relative to script location
```

#### Issue: OpenCode Timeout

**Error**: `OpenCode execution timed out after 180 seconds`

**Solution**:
```powershell
# Increase timeout in generated script
# Edit the -Timeout parameter
$Timeout = 600  # 10 minutes instead of 3

# Or in the execution call:
opencode run $prompt -Timeout 600
```

#### Issue: Tests Fail

**Error**: `Acceptance criteria tests failed`

**Solution**:
```powershell
# Check log file for details
Get-Content dev\prd\logs\<prd-id>.md | Select-String -Pattern "Test.*Failed" -Context 0,5

# Review generated code
git diff

# Fix issues manually or update acceptance criteria
```

#### Issue: Git Commit Failed

**Error**: `Git commit failed: nothing to commit`

**Solution**:
```powershell
# Check git status
git status

# If no changes, PRD may have already been completed
# Or files may be in .gitignore
# Verify work was actually done
```

#### Issue: Interview Not Saved

**Error**: `Failed to save interview transcript`

**Solution**:
```powershell
# Check interviews folder exists
Test-Path dev\interviews

# Create if needed
New-Item -ItemType Directory -Path dev\interviews -Force

# Check file permissions
# Ensure write access to the folder
```

#### Issue: Log File Not Updating

**Symptom**: Log file exists but no new entries during execution

**Solution**:
```powershell
# Check if log file is locked
Get-Content dev\prd\logs\<prd-id>.md -ErrorAction SilentlyContinue

# If locked, close any programs that might have it open
# Check file permissions
# Ensure script has write access
```

#### Issue: PRD Status Not Updating

**Symptom**: Work completes but PRD status remains IN_PROGRESS

**Solution**:
```powershell
# Manually update status
$prds = Get-Content dev\prd\prd.json | ConvertFrom-Json
$prd = $prds | Where-Object { $_.id -eq "<prd-id>" }
$prd.status = "DONE"
$prd.passes = $true
$prds | ConvertTo-Json -Depth 10 | Out-File dev\prd\prd.json -Encoding utf8

# Check if script encountered error during status update
# Review log file for errors near completion
```

### Debugging Tips

**Enable verbose logging**:
```powershell
# In execution script, add:
$VerbosePreference = "Continue"
Write-Verbose "Detailed debug information..."
```

**Check script execution**:
```powershell
# Run with -Verbose flag
.\prd-id-run.ps1 -Verbose

# Or use PowerShell transcript
Start-Transcript -Path "execution-transcript.txt"
.\prd-id-run.ps1
Stop-Transcript
```

**Review OpenCode output**:
```powershell
# Capture OpenCode output
$output = opencode run $prompt
$output | Out-File opencode-output.txt

# Review for errors or warnings
```

**Check generated prompt**:
```powershell
# Review the OpenCode prompt before execution
Get-Content dev\prd\runs\<prd-id>\<prd-id>-prompt.md

# Ensure it contains correct PRD data
# Verify placeholders were replaced correctly
```

### Getting Help

If issues persist:

1. **Check all log files**:
   ```powershell
   Get-ChildItem dev\prd\logs | ForEach-Object {
       Write-Host "`n--- $($_.Name) ---"
       Get-Content $_.FullName | Select-String -Pattern "Error|Failed|Issue"
   }
   ```

2. **Review interview transcript**:
   ```powershell
   # Ensure interview was captured correctly
   Get-Content dev\interviews\<interview-id>.md
   ```

3. **Verify PRD data**:
   ```powershell
   # Ensure PRD JSON is valid
   Get-Content dev\prd\prd.json | ConvertFrom-Json
   ```

4. **Check system requirements**:
   - PowerShell version: `$PSVersionTable.PSVersion`
   - OpenCode installation: `opencode --version`
   - Disk space: `Get-PSDrive C | Select-Object Used,Free`

5. **Search documentation**:
   - Architecture doc: `dev/docs/ralph-architecture.md`
   - Troubleshooting guide: `dev/docs/troubleshooting-guide.md`

---

## Best Practices

### PRD Creation Best Practices

**Write Small, Focused PRDs**:
- ✅ Each PRD should take 30-60 minutes to implement
- ✅ One clear purpose per PRD
- ✅ Break large features into multiple PRDs
- ❌ Avoid PRDs that are too broad or complex

**Write Excellent Acceptance Criteria**:
- ✅ Make each step testable and verifiable
- ✅ Include both happy path and error cases
- ✅ Use specific values (test/test123)
- ✅ Write from user perspective
- ✅ Limit to 3-7 criteria per PRD

**Use Priorities Effectively**:
- ✅ Priority 0: Setup/infrastructure (do first)
- ✅ Priority 1: Core features/MVP
- ✅ Priority 2-3: Important features
- ✅ Priority 4-5: Future enhancements

**Be Honest About Dependencies**:
- ✅ List all dependencies accurately
- ✅ Create dependent PRDs first
- ✅ Reference PRD IDs correctly
- ✅ Update dependencies if PRDs change

### Execution Best Practices

**Before Execution**:
- ✅ Review generated scripts
- ✅ Verify PRD data is correct
- ✅ Check log file exists
- ✅ Ensure sufficient disk space
- ✅ Backup important data if needed

**During Execution**:
- ✅ Monitor progress in real-time
- ✅ Watch for errors in logs
- ✅ Don't interrupt unless necessary
- ✅ Let OpenCode complete its work
- ✅ Verify tests are running

**After Execution**:
- ✅ Review log file completely
- ✅ Verify PRD status is DONE
- ✅ Test manually against criteria
- ✅ Review generated code
- ✅ Commit changes if using Git

### Monitoring Best Practices

**Regular Checks**:
- ✅ Check PRD status daily
- ✅ Review log files for errors
- ✅ Monitor execution times
- ✅ Track completion rates
- ✅ Identify stuck PRDs

**Issue Detection**:
- ✅ Look for repeated failures
- ✅ Identify common error patterns
- ✅ Track execution timeouts
- ✅ Note test failures
- ✅ Monitor resource usage

### Maintenance Best Practices

**Clean Up Regularly**:
- Archive completed PRD logs
- Remove old generated scripts (optional)
- Update templates based on learnings
- Review and improve acceptance criteria
- Document lessons learned

**Version Control**:
- ✅ Commit prd.json regularly
- ✅ Track interview transcripts
- ✅ Version generated code
- ✅ Maintain log file history
- ✅ Use branches for experiments

### Security Best Practices

**Input Validation**:
- ✅ Sanitize user inputs during interview
- ✅ Validate PRD JSON structure
- ✅ Check file paths for traversal
- ✅ Verify template placeholders

**Execution Safety**:
- ✅ Run with minimal permissions
- ✅ Validate generated scripts
- ✅ Monitor execution time
- ✅ Limit system access
- ✅ Use restricted environments

**Data Protection**:
- ✅ Backup prd.json regularly
- ✅ Use atomic operations
- ✅ Protect interview transcripts
- ✅ Secure log files
- ✅ Encrypt sensitive data

### Team Collaboration Best Practices

**Shared PRD Database**:
- ✅ Use version control for prd.json
- ✅ Communicate PRD changes
- ✅ Resolve conflicts carefully
- ✅ Document decisions
- ✅ Review generated code together

**Interview Guidelines**:
- ✅ Be clear and specific
- ✅ Provide context
- ✅ Include relevant examples
- ✅ State constraints explicitly
- ✅ Review recaps thoroughly

**Knowledge Sharing**:
- ✅ Share successful PRDs
- ✅ Document learnings
- ✅ Create template examples
- ✅ Train new team members
- ✅ Maintain documentation

---

## Conclusion

This operating manual provides comprehensive guidance for using Ralph effectively. By following these best practices and procedures, you can:

- Create well-structured PRDs with clear acceptance criteria
- Execute PRDs reliably and monitor progress
- Troubleshoot issues effectively
- Scale development efforts across teams
- Maintain high code quality through systematic processes

**Remember**: Ralph is a tool to augment your development process, not replace it. Human oversight and review are essential for success.

For additional information, see:
- Architecture guide: `dev/docs/ralph-architecture.md`
- PRD creation guide: `dev/docs/prd-creation-guide.md`
- Troubleshooting guide: `dev/docs/troubleshooting-guide.md`

---

**Happy building with Ralph! 🚀**