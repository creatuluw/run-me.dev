# Command: Step 5 - Generate PRD-Specific Scripts

## Prerequisite Check

Before proceeding, verify that previous steps are completed:

**Step 1:** Interview completed
**Step 2:** PRD approved
**Step 2.5 (if applicable):** PRD planning completed (check for multi-PRD scenario)
**Step 3:** Interview saved with IDs generated
**Step 4:** PRD database updated

If any prerequisite is missing:
```
❌ ERROR: Previous steps must be completed first.

Required:
- Step 1: Interview completed
- Step 2: PRD approved
- Step 2.5 (if applicable): PRD planning completed
- Step 3: Interview saved with IDs generated
- Step 4: PRD database updated with entry/entries

Missing steps need to be completed before proceeding.
```

If all prerequisites are met, proceed with instructions below.

---

## Task

Generate PRD-specific scripts and configuration files from templates.

## Instructions

### 1. Determine PRD Creation Mode

Check if Step 2.5 (PRD Planning) was executed:
- If yes: This is a multi-PRD scenario
- If no: This is a single PRD scenario

### 2. Ensure Directory Exists

**For Single PRD (no planning):**
Verify or create directory: `/prd/runs/<prd-id>/`

**For Multi-PRD (with planning):**
For each PRD in the plan, verify or create directory: `/prd/runs/<prd-id>/` (e.g., `/prd/runs/PRD-20260108-045001-001>/`)

### 3. Read Template Files

Read all template files from `/run/templates/`:
- `base-run-script.ps1` - PowerShell execution script template
- `base-run-script.sh` - Bash execution script template
- `base-prompt.md` - OpenCode prompt template
- `base-config.json` - Configuration template
- `base-test.ps1` - PowerShell test script template
- `base-test.sh` - Bash test script template

### 4. Replace Placeholders

For each template file, replace the following placeholders with actual PRD data:
- `{{PRD_ID}}` → actual PRD ID
- `{{TITLE}}` → actual title
- `{{DESCRIPTION}}` → actual description
- `{{TYPE}}` → work type
- `{{ACCEPTANCE_CRITERIA}}` → formatted list (join with newlines)
- `{{PRIORITY}}` → priority number
- `{{INTERVIEW_ID}}` → interview reference
- `{{TECHNOLOGIES}}` → tech stack
- `{{DEPENDENCIES}}` → dependencies or "None"
- `{{CONSTRAINTS}}` → constraints or "None"
- `{{NOTES}}` → additional notes or "None"

### 5. Generate Files

**For Single PRD (no planning):**
Create the following files in `/prd/runs/<prd-id>/`:

1. **`<prd-id>-run.ps1`** - PowerShell execution script
2. **`<prd-id>-run.sh`** - Bash execution script
3. **`<prd-id>-prompt.md`** - OpenCode prompt
4. **`<prd-id>-config.json`** - Configuration
5. **`<prd-id>-test.ps1`** - PowerShell test script
6. **`<prd-id>-test.sh`** - Bash test script

**For Multi-PRD (with planning):**
For each PRD in the plan, create the following files in `/prd/runs/<prd-id>/` (e.g., `/prd/runs/PRD-20260108-045001-001>/`):

1. **`<prd-id>-run.ps1`** - PowerShell execution script
2. **`<prd-id>-run.sh`** - Bash execution script
3. **`<prd-id>-prompt.md`** - OpenCode prompt
4. **`<prd-id>-config.json`** - Configuration
5. **`<prd-id>-test.ps1`** - PowerShell test script
6. **`<prd-id>-test.sh`** - Bash test script

Repeat for each PRD in the plan.

### 6. Verify File Creation

**For Single PRD (no planning):**
Confirm all files were created successfully:
```
🔧 PowerShell script: prd/runs/<prd-id>/<prd-id>-run.ps1
🔧 Bash script: prd/runs/<prd-id>/<prd-id>-run.sh
📋 Prompt: prd/runs/<prd-id>/<prd-id>-prompt.md
⚙️ Config: prd/runs/<prd-id>/<prd-id>-config.json
🧪 PowerShell test: prd/runs/<prd-id>/<prd-id>-test.ps1
🧪 Bash test: prd/runs/<prd-id>/<prd-id>-test.sh
```

**For Multi-PRD (with planning):**
Confirm all files were created successfully for all PRDs in the plan:
```
🔧 PowerShell scripts: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-run.ps1, etc.)
🔧 Bash scripts: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-run.sh, etc.)
📋 Prompts: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-prompt.md, etc.)
⚙️ Configs: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-config.json, etc.)
🧪 PowerShell tests: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-test.ps1, etc.)
🧪 Bash tests: [count] files created (e.g., prd/runs/PRD-20260108-045001-001>/<prd-id-001>-test.sh, etc.)
```

### 7. Store Generation Status in Context

```json
{
  "interview_step": 5,
  "status": "completed",
  "files_generated": [
    "<prd-id>-run.ps1",
    "<prd-id>-run.sh",
    "<prd-id>-prompt.md",
    "<prd-id>-config.json",
    "<prd-id>-test.ps1",
    "<prd-id>-test.sh"
  ],
  "timestamp": "[ISO timestamp]"
}
```

## Output Requirements

**For Single PRD (no planning):**
Provide completion message:

```
## ✅ STEP 5 COMPLETED - Scripts Generated

**PRD ID:** <prd-id>
**Title:** <title>

**Scripts Generated:**
🔧 PowerShell script: prd/runs/<prd-id>/<prd-id>-run.ps1
🔧 Bash script: prd/runs/<prd-id>/<prd-id>-run.sh
📋 Prompt: prd/runs/<prd-id>/<prd-id>-prompt.md
⚙️ Config: prd/runs/<prd-id>/<prd-id>-config.json
🧪 PowerShell test: prd/runs/<prd-id>/<prd-id>-test.ps1
🧪 Bash test: prd/runs/<prd-id>/<prd-id>-test.sh

**Next Step:** Run command 06-create-log.md to create initial PRD log file.

To proceed, provide the command file 06-create-log.md to an AI agent.
```

**For Multi-PRD (with planning):**
Provide completion message:

```
## ✅ STEP 5 COMPLETED - Scripts Generated (Multi-PRD)

**Interview ID:** <interview-id>
**PRDs Created:** [N]
**Total Files Generated:** [total count]

**Scripts Generated:**
🔧 PowerShell scripts: [count] files created
🔧 Bash scripts: [count] files created
📋 Prompts: [count] files created
⚙️ Configs: [count] files created
🧪 PowerShell tests: [count] files created
🧪 Bash tests: [count] files created

**Next Step:** Run command 06-create-log.md to create initial PRD log files.

To proceed, provide the command file 06-create-log.md to an AI agent.
```

## Error Handling

If template directory does not exist:
```
❌ ERROR: Template directory not found at /run/templates/

Ensure that template files exist before proceeding.
```

If a template file is missing:
```
❌ ERROR: Template file not found: [filename]

Ensure all template files exist in /run/templates/
```

## Notes

- Read templates from `/run/templates/` (not `/tpl/templates/` as mentioned in original doc)
- Replace all placeholders with actual values
- Use "None" for empty optional fields
- Format acceptance criteria as a bulleted list
- Ensure generated scripts are executable (especially .sh files)
- The generated files should be ready to use immediately
- Scripts should include PRD-specific logic and configurations
- For multi-PRD: Process each PRD in the plan independently with its own set of files
