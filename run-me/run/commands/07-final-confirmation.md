# Command: Step 7 - Final Confirmation

## Prerequisite Check

Before proceeding, verify that previous steps are completed:

**Step 1:** Interview completed
**Step 2:** PRD approved
**Step 2.5 (if applicable):** PRD planning completed (check for multi-PRD scenario)
**Step 3:** Interview saved with IDs generated
**Step 4:** PRD database updated
**Step 5:** Scripts generated
**Step 6:** Log file(s) created

If any prerequisite is missing:
```
❌ ERROR: Previous steps must be completed first.

Required:
- Step 1: Interview completed
- Step 2: PRD approved
- Step 2.5 (if applicable): PRD planning completed
- Step 3: Interview saved with IDs generated (for single or multiple PRDs)
- Step 4: PRD database updated with entry/entries
- Step 5: PRD-specific scripts generated
- Step 6: Initial log file(s) created

Missing steps need to be completed before proceeding.
```

If all prerequisites are met, proceed with instructions below.

---

## Task

Display final confirmation message and provide next steps for executing the PRD(s).

## Instructions

### 1. Determine PRD Creation Mode

Check if Step 2.5 (PRD Planning) was executed:
- If yes: This is a multi-PRD scenario
- If no: This is a single PRD scenario

### 2. Compile Completion Information

Gather all information from previous steps:

**For Single PRD (no planning):**
- PRD ID
- Title
- Type
- Priority
- All file paths created
- Execution instructions

**For Multi-PRD (with planning):**
- Interview ID
- PRD IDs (list of all created)
- Original title
- Type
- Priority
- All file paths created (for all PRDs)
- Execution instructions
- Recommended execution order

### 3. Display Completion Message

**For Single PRD (no planning):**
Provide the following completion message:

```
## ✅ PRD CREATED SUCCESSFULLY

**PRD ID:** <prd-id>
**Title:** <title>
**Type:** <type>
**Priority:** <priority>

**Files Created:**
📄 Interview: run-me.dev/interviews/<interview-id>.md
📝 PRD Updated: run-me.dev/prd/prd.json (appended)
📋 PRD Data: run-me.dev/prd/runs/<prd-id>/<prd-id>.json
🔧 Scripts: run-me.dev/prd/runs/<prd-id>/
📊 Log: run-me.dev/prd/logs/<prd-id>.md

**To Execute This PRD:**

**PowerShell:**
```powershell
cd run-me.dev/prd/runs/<prd-id>
.\<prd-id>-run.ps1
```

**Bash:**
```bash
cd run-me.dev/prd/runs/<prd-id>
./<prd-id>-run.sh
```

**To Check Progress:**
```powershell
Get-Content run-me.dev/prd/logs/<prd-id>.md
```

**Next Steps:**
- Review generated scripts in run-me.dev/prd/runs/<prd-id>/
- Customize if needed before execution
- Run script when ready
- Monitor progress in run-me.dev/prd/logs/<prd-id>.md

Ready to create another PRD? Just run command 01-interview.md!
```

**For Multi-PRD (with planning):**
Provide the following completion message:

```
## ✅ PRD PLAN CREATED SUCCESSFULLY

**Interview ID:** <interview-id>
**Original Title:** <title>
**Type:** <type>
**Priority:** <priority>

**PRDs Created:** [N]
[For each PRD, show: PRD ID | Title | Dependencies]

**Files Created:**
📄 Interview: run-me.dev/interviews/<interview-id>.md
📝 PRDs Updated: run-me.dev/prd/prd.json ([N] entries appended)
📋 PRD Data: run-me.dev/prd/runs/<prd-id-001>/<prd-id-001>.json (and so on for each)
🔧 Scripts: run-me.dev/prd/runs/<prd-id-001>/
📊 Logs: run-me.dev/prd/logs/<prd-id-001>.md (and so on for each)

**Recommended Execution Order:**
1. PRD-[001] (no dependencies)
2. PRD-[002] (depends on PRD-[001])
[continue...]
```

**To Execute PRDs:**

Execute each PRD in the recommended order. Start with PRD-[001]:

**PowerShell:**
```powershell
cd run-me.dev/prd/runs/<prd-id-001>
.\PRD-<YYYYMMDD-HHMMSS>-001-run.ps1
```

**Bash:**
```bash
cd run-me.dev/prd/runs/<prd-id-001>
./PRD-<YYYYMMDD-HHMMSS>-001-run.sh
```

**To Check Progress:**
```powershell
Get-Content run-me.dev/prd/logs/<prd-id-001>.md
```

**Next Steps:**
- Review PRD plan in run-me.dev/interviews/<interview-id>.md
- Execute PRDs in the recommended order
- Ensure dependencies are complete before starting dependent PRDs
- Monitor progress in each PRD's log file

Ready to create another PRD? Just run command 01-interview.md!
```

### 3. Store Final Status in Context

**For Single PRD (no planning):**
```json
{
  "interview_step": 7,
  "status": "completed",
  "prd_created": true,
  "prd_id": "<prd-id>",
  "title": "<title>",
  "type": "<type>",
  "priority": <priority>,
  "all_files": [
    "interviews/<interview-id>.md",
    "prd/prd.json",
    "prd/runs/<prd-id>/<prd-id>.json",
    "prd/runs/<prd-id>/<prd-id>-run.ps1",
    "prd/runs/<prd-id>/<prd-id>-run.sh",
    "prd/runs/<prd-id>/<prd-id>-prompt.md",
    "prd/runs/<prd-id>/<prd-id>-config.json",
    "prd/runs/<prd-id>/<prd-id>-test.ps1",
    "prd/runs/<prd-id>/<prd-id>-test.sh",
    "prd/logs/<prd-id>.md"
  ],
  "timestamp": "[ISO timestamp]"
}
```

**For Multi-PRD (with planning):**
```json
{
  "interview_step": 7,
  "status": "completed",
  "prd_plan_created": true,
  "interview_id": "<interview-id>",
  "prd_ids": ["<prd-id-001>", "<prd-id-002>", ...],
  "original_title": "<title>",
  "type": "<type>",
  "priority": <priority>,
  "all_files": [
    "interviews/<interview-id>.md",
    "prd/prd.json",
    "prd/runs/<prd-id-001>/<prd-id-001>.json",
    "prd/runs/<prd-id-001>/<prd-id-001>-run.ps1",
    "prd/runs/<prd-id-001>/<prd-id-001>-run.sh",
    "prd/runs/<prd-id-001>/<prd-id-001>-prompt.md",
    "prd/runs/<prd-id-001>/<prd-id-001>-config.json",
    "prd/runs/<prd-id-001>/<prd-id-001>-test.ps1",
    "prd/runs/<prd-id-001>/<prd-id-001>-test.sh",
    "prd/logs/<prd-id-001>.md",
    ...
  ],
  "timestamp": "[ISO timestamp]"
}
```

### 4. Summary of All Steps

**For Single PRD (no planning):**
Provide a brief summary of all completed steps:

```
## Summary of Completed Steps

✅ Step 1: Interactive Interview Conducted
✅ Step 2: Recap & User Approval Received
✅ Step 3: IDs Generated & Interview Saved
✅ Step 4: PRD Database Updated
✅ Step 5: PRD-Specific Scripts Generated
✅ Step 6: Initial Log File Created
✅ Step 7: Final Confirmation Completed

**Total Steps Completed:** 7/7
**Status:** PRD READY FOR EXECUTION
```

**NEXT COMMAND:**

Process complete! All steps have been executed successfully.

- This is the final step of the PRD creation process
- All files are now in place for execution
- The user can customize scripts before running them if desired
- The log file(s) will track all execution progress
- For multi-PRD: Users can track progress of each PRD independently
- To create another PRD, start over with command 01-interview.md
- Each PRD has its own unique ID and folder structure
- The PRD status is currently "TODO" and will change during execution
