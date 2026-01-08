# Command: Step 6 - Create Initial Log File(s)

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
- Step 3: Interview saved with IDs generated (for single or multiple PRDs)
- Step 4: PRD database updated with entry/entries

Missing steps need to be completed before proceeding.
```

If all prerequisites are met, proceed with instructions below.

---

## Task

Create initial PRD log file(s) to track progress and execution history.

## Instructions

### 1. Determine PRD Creation Mode

Check if Step 2.5 (PRD Planning) was executed:
- If yes: This is a multi-PRD scenario
- If no: This is a single PRD scenario

### 2. Ensure Directory Exists

**For Single PRD (no planning):**
Verify or create directory: `/prd/logs/`

**For Multi-PRD (with planning):**
For each PRD in the plan, verify or create directory: `/prd/logs/`

### 3. Create Log File(s)

**For Single PRD (no planning):**
Create file: `/prd/logs/<prd-id>.md` with the following format:

```markdown
# PRD Log: <prd-id> - <title>

## Metadata
- **Created:** <ISO timestamp>
- **Interview ID:** <interview-id>
- **Type:** <type>
- **Status:** TODO
- **Priority:** <priority>

## Timeline

### Created
- **Timestamp:** <ISO timestamp>
- **Event:** PRD created from interview
- **Action:** Scripts generated in `/prd/runs/<prd-id>/`
- **Status:** Ready to execute

## Achievements
*None yet*

## Issues
*None yet*

## Status Changes
- TODO: <timestamp> - PRD created

## Execution History
*None yet*

## Notes
- Interview completed and saved
- All scripts generated from templates
- Ready for execution
```

**For Multi-PRD (with planning):**
For each PRD in the plan, create file: `/prd/logs/<prd-id>.md` with the following format:

```markdown
# PRD Log: <prd-id> - <title>

## Metadata
- **Created:** <ISO timestamp>
- **Interview ID:** <interview-id>
- **Type:** <type>
- **Status:** TODO
- **Priority:** <priority>
- **Part of Plan:** Yes
- **Plan Total:** [N] PRDs
- **Dependencies:** [list of PRD IDs this depends on]

## Timeline

### Created
- **Timestamp:** <ISO timestamp>
- **Event:** PRD created as part of PRD plan
- **Action:** Scripts generated in `/prd/runs/<prd-id>/`
- **Status:** Ready to execute (dependencies must be completed first)

## Achievements
*None yet*

## Issues
*None yet*

## Status Changes
- TODO: <timestamp> - PRD created as part of plan

## Execution History
*None yet*

## Notes
- Part of multi-PRD plan from interview <interview-id>
- Complete dependencies before executing this PRD
- All scripts generated from templates
- Ready for execution
```

Repeat for each PRD in the plan.

### 4. Verify File Creation

**For Single PRD (no planning):**
Confirm that log file was created successfully:
```
📊 Log file created: prd/logs/<prd-id>.md
```

**For Multi-PRD (with planning):**
Confirm that all log files were created successfully:
```
📊 Log files created: [count] files (e.g., prd/logs/<prd-id-001>.md, prd/logs/<prd-id-002>.md, etc.)
```

### 5. Store Log Status in Context

**For Single PRD (no planning):**
```json
{
  "interview_step": 6,
  "status": "completed",
  "log_file": "prd/logs/<prd-id>.md",
  "timestamp": "[ISO timestamp]"
}
```

**For Multi-PRD (with planning):**
```json
{
  "interview_step": 6,
  "status": "completed",
  "log_files": [
    "prd/logs/<prd-id-001>.md",
    "prd/logs/<prd-id-002>.md",
    ...
  ],
  "timestamp": "[ISO timestamp]"
}
```

## Output Requirements

**For Single PRD (no planning):**
Provide completion message:

**For Multi-PRD (with planning):**
Provide completion message:

**NEXT COMMAND:**

Provide to command file `07-final-confirmation.md` to an AI agent to continue with Step 7.

```
## ✅ STEP 6 COMPLETED - Log File Created

**PRD ID:** <prd-id>
**Title:** <title>
**File Created:**
📊 Log file: prd/logs/<prd-id>.md

**Next Step:** Run command 07-final-confirmation.md to receive final confirmation and next steps.

To proceed, provide the command file 07-final-confirmation.md to an AI agent.
```

**For Multi-PRD (with planning):**
Provide completion message:

```
## ✅ STEP 6 COMPLETED - Log Files Created (Multi-PRD)

**Interview ID:** <interview-id>
**PRDs Created:** [N]
**Files Created:**
📊 Log files: [count] files (e.g., prd/logs/<prd-id-001>.md, prd/logs/<prd-id-002>.md, etc.)

**Next Step:** Run command 07-final-confirmation.md to receive final confirmation and next steps.

To proceed, provide the command file 07-final-confirmation.md to an AI agent.
```

## Error Handling

If logs directory does not exist:
```
❌ ERROR: Logs directory not found at /prd/logs/

Creating directory...
```

## Notes

- Ensure that logs directory exists before creating files
- Use ISO timestamp format for all timestamps
- Include all metadata from previous steps
- For multi-PRD: Each PRD gets its own log file with dependency information
- The log file will be updated as PRD progresses through execution
- Maintain markdown format for readability
- The "Execution History" section will be populated during PRD execution
- Status will change as PRD moves through different phases (TODO, IN_PROGRESS, DONE)
- For multi-PRD: Users can track progress of each PRD independently
