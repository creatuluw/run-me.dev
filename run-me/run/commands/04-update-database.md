# Command: Step 4 - Append to PRD Database

## Prerequisite Check

Before proceeding, verify that previous steps are completed:

**Step 1:** Interview data available
**Step 2:** User approved PRD creation
**Step 3:** Interview file created and IDs generated

If any prerequisite is missing:
```
❌ ERROR: Previous steps must be completed first.

Required:
- Step 1: Interview completed (interview data available)
- Step 2: PRD creation approved
- Step 3: Interview saved with IDs generated

Missing steps need to be completed before proceeding.
```

If all prerequisites are met, proceed with the instructions below.

---

## Task

Read the PRD database, append the new PRD entry, and save it along with an individual PRD file.

## Instructions

### 1. Read PRD Database

Read the file `/prd/prd.json` to get the current database content.

### 2. Prepare PRD Entry

Using data from previous steps, create the PRD entry:

```json
{
  "id": "<prd-id>",
  "type": "[type]",
  "title": "[title]",
  "description": "[description]",
  "acceptanceCriteria": [
    "[criterion 1]",
    "[criterion 2]"
  ],
  "priority": [priority],
  "dependencies": "[dependencies or null]",
  "technologies": "[technologies or null]",
  "constraints": "[constraints or null]",
  "notes": "[notes or null]",
  "passes": false,
  "interviewId": "<interview-id>",
  "createdAt": "<ISO timestamp>",
  "status": "TODO"
}
```

**For Multi-PRD (with planning):**
Using data from Step 2.5 PRD plan, for each PRD in the plan, create:

```json
{
  "id": "<prd-id-from-plan>",
  "type": "[type]",
  "title": "[title-from-PRD-plan]",
  "description": "[description-relevant-to-this-PRD]",
  "acceptanceCriteria": [
    "[criterion 1]",
    "[criterion 2]"
  ],
  "priority": [priority],
  "dependencies": "[PRD IDs this depends on or null]",
  "technologies": "[technologies or null]",
  "constraints": "[constraints or null]",
  "notes": "[notes or null]",
  "passes": false,
  "interviewId": "<interview-id>",
  "createdAt": "<ISO timestamp>",
  "status": "TODO",
  "parentId": null,
  "isPartOfPlan": true,
  "planTotalCount": [N]
}
  ```
 
Repeat for each PRD in the plan (multi-PRD only).

### 3. Append to Database

**For Single PRD (no planning):**
Parse the existing `/prd/prd.json`, append the new entry to the array, and save it back.

**For Multi-PRD (with planning):**
Parse the existing `/prd/prd.json`, append all PRD entries from the plan to the array, and save it back.

**Important:** Never overwrite the entire file - always append to the existing array.

### 4. Create Individual PRD File

Ensure the directory `/prd/runs/<prd-id>/` exists, then create the file:
`/prd/runs/<prd-id>/<prd-id>.json` with the same JSON content as the entry appended to the database.

### 5. Verify File Operations

Confirm all operations completed successfully:
```
📝 PRD database updated: prd/prd.json (entry appended)
📋 Individual PRD file created: prd/runs/<prd-id>/<prd-id>.json
```

### 6. Store Update Status in Context

```json
{
  "interview_step": 4,
  "status": "completed",
  "prd_file": "prd/runs/<prd-id>/<prd-id>.json",
  "timestamp": "[ISO timestamp]"
}
```

## Output Requirements

**For Single PRD (no planning):**
Provide completion message:

```
## ✅ STEP 4 COMPLETED - Database Updated

**PRD ID:** <prd-id>

**Files Updated:**
📝 prd/prd.json (entry appended)
📋 prd/runs/<prd-id>/<prd-id>.json (individual PRD file)
```

**For Multi-PRD (with planning):**
Provide completion message:

```
## ✅ STEP 4 COMPLETED - Database Updated (Multi-PRD)

**Interview ID:** <interview-id>
**PRDs Created:** [N]

**Files Updated:**
📝 prd/prd.json ([N] entries appended)
📋 Individual PRD files: prd/runs/<prd-id-001>/<prd-id-001>.json, prd/runs/<prd-id-002>/<prd-id-002>.json, etc.
```

**NEXT COMMAND:**

Provide to command file `05-generate-scripts.md` to an AI agent to continue with Step 5.

To proceed, provide the command file 05-generate-scripts.md to an AI agent.
```

## Error Handling

If `/prd/prd.json` does not exist:
```
❌ ERROR: prd/prd.json not found.

Ensure the prd directory structure exists before proceeding.
```

If `/prd/prd.json` is not valid JSON:
```
❌ ERROR: prd/prd.json is not valid JSON.

Please check the file format and try again.
```

## Notes

- Always parse and append to existing JSON - never overwrite
- Verify the JSON structure before saving
- Create the runs directory if it doesn't exist
- Use the exact same JSON content for both files
- Maintain the "TODO" status for new PRDs
- Ensure all required fields are populated
- Use null for optional fields if not provided
