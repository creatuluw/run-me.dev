# Command: Step 3 - Generate IDs and Save Interview

## Prerequisite Check

Before proceeding, verify that Step 2 (Recap & Approval) has been completed:

- Check if approval was granted in Step 2
- Check if interview data from Step 1 is available

If Step 2 is not complete:
```
❌ ERROR: Step 2 (Recap & Approval) must be completed first.

Please run command 02-recap.md to review and approve before proceeding.
```

If Step 2 is complete, proceed with the instructions below.

---

## Task

Generate unique IDs for the interview and PRD(s), then save the interview transcript to a file.

## Instructions

### 1. Determine PRD Creation Mode

Check if Step 2.5 (PRD Planning) was executed:
- If yes: This is a multi-PRD scenario
- If no: This is a single PRD scenario

### 2. Generate Unique IDs

**For Single PRD (no planning):**
Using current timestamp (format: YYYYMMDD-HHMMSS), generate:
- **Interview ID:** `INT-{YYYYMMDD-HHMMSS}`
- **PRD ID:** `PRD-{YYYYMMDD-HHMMSS}`

**For Multi-PRD (with planning):**
Using current timestamp (format: YYYYMMDD-HHMMSS), generate:
- **Interview ID:** `INT-{YYYYMMDD-HHMMSS}`
- **PRD IDs:** `PRD-{YYYYMMDD-HHMMSS}-001`, `PRD-{YYYYMMDD-HHMMSS}-002`, etc. (one for each PRD in the plan)

Example: If current time is 2024-01-15 14:30:45
- Single PRD Interview ID: `INT-20240115-143045`
- Single PRD ID: `PRD-20240115-143045`
- Multi-PRD Interview ID: `INT-20240115-143045`
- Multi-PRD IDs: `PRD-20240115-143045-001`, `PRD-20240115-143045-002`, etc.

### 2. Create Interview File

Create file: `/interviews/<interview-id>.md` with the following format:

```markdown
# Interview: <interview-id>

**Date:** <ISO timestamp>
**PRD ID(s):** [For single: <prd-id>; For multi-PRD: <prd-id-001>, <prd-id-002>, etc.]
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

## WORK RECAP

**Type:** [Type]
**Title:** [Title]
**Priority:** [Priority]

**Description:**
[Description]

**Acceptance Criteria:**
- [Criterion 1]
- [Criterion 2]

**Dependencies:**
[Dependencies or "None"]

**Technologies:**
[Technologies]

**Constraints & Notes:**
[Info or "None"]

### For Multi-PRD (if planning was executed):
```
## PRD Plan

[Include PRD plan from Step 2.5]
```

### 3. Verify File Creation

Confirm the file was created successfully:
```
📄 Interview file created: interviews/<interview-id>.md
```

### 4. Store IDs in Context

Save the generated IDs in context for use in subsequent steps:

```json
{
  "interview_step": 3,
  "status": "completed",
  "ids": {
    "interviewId": "INT-{YYYYMMDD-HHMMSS}",
    "prdId": "PRD-{YYYYMMDD-HHMMSS}"
  },
  "timestamp": "[ISO timestamp]"
}
```

## Output Requirements

Provide completion message:

```
## ✅ STEP 3 COMPLETED - Interview Saved

**Interview ID:** INT-{YYYYMMDD-HHMMSS}
**PRD ID(s):** [For single: PRD-{YYYYMMDD-HHMMSS}; For multi-PRD: PRD-{YYYYMMDD-HHMMSS}-001, PRD-{YYYYMMDD-HHMMSS}-002, etc.]

**NEXT COMMAND:**

Provide the command file `04-update-database.md` to an AI agent to continue with Step 4.

**File Created:**
📄 interviews/<interview-id>.md

**Next Step:** Run command 04-update-database.md to append the PRD to the database.

To proceed, provide the command file 04-update-database.md to an AI agent.
```

## Notes

- Use current timestamp for ID generation to ensure uniqueness
- Ensure the interviews directory exists before creating the file
- Include the full recap from Step 2 in the interview file
- Preserve the ISO timestamp format
- Store IDs in context for use in subsequent steps
