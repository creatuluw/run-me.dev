# Command: Step 2 - Recap & Request Approval

## Prerequisite Check

Before proceeding, verify that Step 1 (Interview) has been completed:

- Check if interview data exists in the current context/memory
- Required data: type, title, description, acceptanceCriteria, priority, dependencies, technologies, constraints, notes

If Step 1 is not complete:
```
❌ ERROR: Step 1 (Interview) must be completed first.

Please run command 01-interview.md to conduct the interview before proceeding.
```

If Step 1 is complete, proceed with the instructions below.

---

## Task

Provide a detailed recap of the interview and request user approval to create the PRD.

## Instructions

Retrieve the interview data from Step 1 and format it as follows:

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

## Big Ask Detection

Before waiting for user response, determine if this is a "big ask" that should be split into multiple PRDs:

**Big Ask Indicators** (if ANY of these are true):
- Type is "New Project"
- 10+ acceptance criteria
- Description is >500 words
- Multiple independent features mentioned in description
- High complexity noted in constraints/notes
- User explicitly asks for large system

**IF it's a big ask:**

Display the following message after the work recap:

```
## ⚠️ BIG ASK DETECTED

Based on your requirements, this is a comprehensive piece of work that should be broken down into multiple well-sized PRDs.

**Detection reasons:**
[List the indicators that triggered big ask detection]

**Next:** The system will create a PRD plan that breaks this down into multiple logically-organized PRDs. Each PRD will have 3-7 acceptance criteria and can be worked on independently with proper dependencies.

The planner will:
- Group related requirements together
- Create dependencies where needed (e.g., database schema before API)
- Ensure each PRD is independently testable
- Maintain logical execution order
- Prioritize foundational work first

Please confirm you want to proceed with PRD planning by typing "yes" below.
```

Then wait for user response.

**NEXT COMMAND:**

If user says "yes" (planning approved): Provide the command file `RUN-ME.md` with instructions to run Step 2.5 (PRD Planning) to an AI agent.

If user says "no" (no planning): Provide the command file `03-save-interview.md` to an AI agent to continue with Step 3.

If user says "no", proceed to Step 3 (create single PRD) after getting their response.

**IF it's NOT a big ask:**

Proceed with standard flow as shown below.

WAIT for user response.

## User Response Handling

If user says "no":
```
## ❌ PRD CREATION CANCELLED

The PRD creation process has been cancelled by the user.

You can restart the process at any time by running command 01-interview.md.
```
Stop here.

If user says "yes":
```
## ✅ STEP 2 COMPLETED - Approval Received

User has approved PRD creation.

**Next Step:** Run command 03-save-interview.md to generate IDs and save the interview transcript.

To proceed, provide the command file 03-save-interview.md to an AI agent.
```

Store the approval status in context:

```json
{
  "interview_step": 2,
  "status": "completed",
  "approved": true,
  "timestamp": "[ISO timestamp]"
}
```

## Notes

- Do not proceed to file operations without explicit "yes" approval
- Verify all interview data is present before displaying recap
- Ensure the recap is clear and comprehensive
