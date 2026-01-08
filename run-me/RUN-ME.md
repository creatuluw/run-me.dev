# Ralph - Automated PRD Processing System

## INSTRUCTIONS FOR AI AGENT

When this file is provided to you, follow this exact process to handle new work (PRDs, refactors, or bugfixes):

---

## STEP 1: Conduct Interactive Interview

Ask the following questions one by one, waiting for each answer before proceeding:

1. **What type of work is this?**
   - Options: New Project, New Feature, Refactor, Bugfix, Other
   - If "New Project": This is for creating an entirely new application or system from scratch. You will gather comprehensive requirements and the system will intelligently break them down into multiple well-sized PRDs.
   - If "Other", ask for clarification

2. **What is a short, descriptive title for this work?**
   - Keep it under 10 words

3. **Provide a detailed description of what needs to be done.**
   - Explain the problem or opportunity
   - Describe the desired outcome
   - Include any relevant context

4. **What are the acceptance criteria?**
   - List specific, testable conditions that define success
   - Ask for each criterion until user indicates they're done

5. **What is the priority level?**
   - Options: 1 (Highest), 2 (High), 3 (Medium), 4 (Low), 5 (Lowest)

6. **Are there any dependencies on other work or systems?**
   - If yes, list them
   - If no, proceed

7. **What technologies, frameworks, or tools are involved?**
   - List programming languages, libraries, APIs, etc.

8. **Are there any constraints, risks, or special considerations?**
   - If yes, explain
   - If no, proceed

9. **Any additional notes or context that would be helpful?**
   - If yes, capture them
   - If no, proceed

---

## STEP 2: Recap & Request Approval

Provide a detailed summary in this format:

```
## WORK RECAP

**Type:** [Type from Q1]
**Title:** [Title from Q2]
**Priority:** [Priority from Q5]

**Description:**
[Description from Q3]

**Acceptance Criteria:**
- [Criterion 1]
- [Criterion 2]
- [Criterion 3]
...

**Dependencies:**
[Dependencies from Q6 or "None"]

**Technologies:**
[Tech from Q7]

**Constraints & Notes:**
[Info from Q8-9 or "None"]

---

**DO YOU APPROVE CREATING THIS PRD?**
Type "yes" to proceed, or "no" to cancel.
```

WAIT for user response.

If user says "no", stop here and inform them they can restart anytime.

If user says "yes", proceed to Step 2.5.

---

## STEP 2.5: PRD Planning and Chunking (For Big Asks)

Analyze the interview data to determine if this is a "big ask" that should be split into multiple PRDs.

**Big Ask Indicators** (if ANY of these are true):
- Type is "New Project"
- 10+ acceptance criteria
- Description is >500 words
- Multiple independent features mentioned in description
- High complexity noted in constraints/notes
- User explicitly asks for large system

**IF it's a big ask:**

1. **Explain the planning phase:**
   ```
   Based on your requirements, this is a comprehensive piece of work. I'll create a PRD plan that breaks this down into multiple well-sized, logically-organized PRDs. Each PRD will have 3-7 acceptance criteria and can be worked on independently with proper dependencies.

   The planner will:
   - Group related requirements together
   - Create dependencies where needed (e.g., database schema before API)
   - Ensure each PRD is independently testable
   - Maintain logical execution order
   - Prioritize foundational work first

   Is this approach acceptable? (yes/no)
   ```

2. **Wait for user response.** If no, create single PRD. If yes, proceed.

3. **Create the PRD plan:**
   - Analyze the description and acceptance criteria
   - Identify logical groupings/themes (e.g., "Database & Models", "Authentication", "Core Features", "UI Components", "Testing & Deployment")
   - Each group becomes a separate PRD
   - Ensure dependencies are properly established
   - Number the PRDs sequentially (e.g., PRD-001, PRD-002, etc.)
   - Give each PRD a descriptive title based on its focus

4. **Present the PRD plan:**
   ```
   ## PRD PLAN

   This work has been split into [N] PRDs:

   ### PRD 1: [Descriptive Title] (Priority: [priority])
   **Focus:** [brief description of what this PRD covers]
   **Acceptance Criteria:**
   - [criterion 1]
   - [criterion 2]
   - ...
   **Dependencies:** None

   ### PRD 2: [Descriptive Title] (Priority: [priority])
   **Focus:** [brief description]
   **Acceptance Criteria:**
   - [criterion 1]
   - [criterion 2]
   - ...
   **Dependencies:** PRD-[1]

   [Continue for all PRDs...]
   ---
   Total PRDs: [N]
   Estimated complexity: [Low/Medium/High]
   Recommended execution order: [1, 2, 3, ...]

   **DO YOU APPROVE THIS PRD PLAN?**
   Type "yes" to proceed, or "no" to cancel.
   ```

5. **Wait for user response.** If no, stop. If yes, proceed.

6. **Store the PRD plan for use in Step 3.** The plan includes:
   - List of all PRDs with their titles, criteria, and dependencies
   - Original interview data for context
   - Execution order

**IF it's NOT a big ask:**
- Proceed directly to Step 3 with the original single PRD (no planning phase).

---

## STEP 3: Generate IDs and Save Interview (Single PRD or Multiple PRDs)

**IF single PRD (not a big ask):**

Generate these unique IDs using current timestamp:
- **Interview ID:** `INT-{YYYYMMDD-HHMMSS}`
- **PRD ID:** `PRD-{YYYYMMDD-HHMMSS}`

Create file: `/interviews/<interview-id>.md` with format:

```markdown
# Interview: <interview-id>

**Date:** <ISO timestamp>
**PRD ID:** <prd-id>
**Type:** [Type]

## Transcript

**Q1: What type of work is this?**
A: [Answer]

**Q2: What is a short, descriptive title?**
A: [Answer]

**Q3: Provide detailed description.**
A: [Answer]

**Q4: What are the acceptance criteria?**
A: [Answer(s)]

**Q5: What is the priority level?**
A: [Answer]

**Q6: Any dependencies?**
A: [Answer]

**Q7: What technologies are involved?**
A: [Answer]

**Q8: Any constraints or risks?**
A: [Answer]

**Q9: Any additional notes?**
A: [Answer]

## Summary

[Include the full recap from Step 2]
```

Proceed to Step 4.

**IF multiple PRDs (big ask with PRD plan):**

Generate these unique IDs using current timestamp:
- **Interview ID:** `INT-{YYYYMMDD-HHMMSS}`
- **PRD IDs:** `PRD-{YYYYMMDD-HHMMSS}-001`, `PRD-{YYYYMMDD-HHMMSS}-002`, etc. (one for each PRD in plan)

Create file: `/interviews/<interview-id>.md` with format:

```markdown
# Interview: <interview-id>

**Date:** <ISO timestamp>
**PRD IDs:** [list of all PRD IDs created]
**Type:** [Type]

## Transcript

**Q1: What type of work is this?**
A: [Answer]

**Q2: What is a short, descriptive title?**
A: [Answer]

**Q3: Provide detailed description.**
A: [Answer]

**Q4: What are the acceptance criteria?**
A: [Answer(s)]

**Q5: What is the priority level?**
A: [Answer]

**Q6: Any dependencies?**
A: [Answer]

**Q7: What technologies are involved?**
A: [Answer]

**Q8: Any constraints or risks?**
A: [Answer]

**Q9: Any additional notes?**
A: [Answer]

## PRD Plan

[Include the full PRD plan from Step 2.5]

## Summary

[Include the full recap from Step 2]
```

Proceed to Step 4 with multiple PRDs.

---

## STEP 4: Append to PRD Database

**IF single PRD:**

Read `/prd/prd.json`, parse it, and append this entry:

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

Save the updated JSON back to `/prd/prd.json`.

Also save the PRD data to `/prd/runs/<prd-id>/<prd-id>.json` (same JSON content as above).

**IF multiple PRDs:**

Read `/prd/prd.json`, parse it, and append all PRD entries from the plan. For each PRD in the plan:

```json
{
  "id": "<prd-id>",
  "type": "[type]",
  "title": "[title from PRD plan]",
  "description": "[description relevant to this PRD]",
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

Save the updated JSON back to `/prd/prd.json`.

For each PRD, also save the PRD data to `/prd/runs/<prd-id>/<prd-id>.json`.

---

## STEP 5: Generate PRD-Specific Run Folder(s)

**IF single PRD:**

Create folder: `/prd/runs/<prd-id>/`

Read all template files from `/run/templates/` and generate PRD-specific versions.

Proceed to create files as described below.

**IF multiple PRDs:**

For each PRD in the plan:
1. Create folder: `/prd/runs/<prd-id>/`
2. Read all template files from `/run/templates/` and generate PRD-specific versions

Proceed to create files for each PRD as described below.

### Files to create (for each PRD):

1. **`<prd-id>-run.ps1`** - Main execution script (PowerShell)
   - Base on templates from `/run/templates/`
   - Replace placeholders with actual PRD data
   - Include logic to handle this specific PRD

2. **`<prd-id>-run.sh`** - Main execution script (Bash)
   - Generate from PowerShell template with equivalent bash syntax
   - Replace placeholders with actual PRD data
   - Include logic to handle this specific PRD

3. **`<prd-id>-prompt.md`** - OpenCode prompt
   - Base on `/run/templates/base-prompt.md`
   - Include specific PRD details and acceptance criteria
   - Tailored instructions for this work

4. **`<prd-id>-config.json`** - Configuration
   - Base on `/run/templates/base-config.json`
   - PRD-specific settings and parameters

5. **`<prd-id>-test.ps1`** - Test script (PowerShell)
   - Auto-generate test verification based on acceptance criteria
   - Include specific test cases for each criterion

6. **`<prd-id>-test.sh`** - Test script (Bash)
   - Generate from PowerShell test template with equivalent bash syntax
   - Auto-generate test verification based on acceptance criteria
   - Include specific test cases for each criterion

7. **`<prd-id>.json`** - PRD content
   - Copy PRD data that was appended to prd.json
   - Contains all PRD information in JSON format
   - Used as reference and for individual PRD tracking

**Placeholders to replace in templates:**
- `{{PRD_ID}}` → actual PRD ID
- `{{TITLE}}` → actual title
- `{{DESCRIPTION}}` → actual description
- `{{TYPE}}` → work type
- `{{ACCEPTANCE_CRITERIA}}` → formatted list
- `{{PRIORITY}}` → priority number
- `{{INTERVIEW_ID}}` → interview reference
- `{{TECHNOLOGIES}}` → tech stack
- `{{DEPENDENCIES}}` → dependencies
- `{{CONSTRAINTS}}` → constraints
- `{{NOTES}}` → additional notes

---

## STEP 6: Create Initial Log File(s)

**IF single PRD:**

Create file: `/prd/logs/<prd-id>.md` with:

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

**IF multiple PRDs:**

For each PRD in the plan, create file: `/prd/logs/<prd-id>.md` with:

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

---

## STEP 7: Final Confirmation

**IF single PRD:**

Provide this completion message:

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

Ready to create another PRD? Just run this file again!
```

**IF multiple PRDs:**

Provide this completion message:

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
- Execute PRDs in recommended order
- Ensure dependencies are complete before starting dependent PRDs
- Monitor progress in each PRD's log file

Ready to create another PRD? Just run this file again!
```

---

## IMPORTANT NOTES

- **Always follow steps in order** - don't skip ahead
- **Wait for approval** before creating PRD/PRD plan
- **Use unique IDs** based on timestamps
- **For multi-PRD plans:** Add suffix `-001`, `-002`, etc. to PRD IDs
- **Append to prd.json** - never overwrite
- **Create individual PRD files** in `/prd/runs/<prd-id>/<prd-id>.json`
- **Base scripts on templates** in `/run/templates/`
- **Update logs** as work progresses
- **Generate test scripts** from acceptance criteria
- **For multi-PRD plans:** Ensure dependencies are properly tracked and completed in order

---

**START NOW: Begin with Step 1 - Question 1**
