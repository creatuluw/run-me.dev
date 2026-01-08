# Command: Step 1 - Conduct Interactive Interview

## Task

Conduct an interactive interview to gather requirements for a new PRD (Product Requirement Document), refactor, or bugfix.

## Instructions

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

## Output Requirements

As you complete the interview, store the following information:

```json
{
  "interview_step": 1,
  "status": "completed",
  "data": {
    "type": "[work type]",
    "title": "[title]",
    "description": "[detailed description]",
    "acceptanceCriteria": [
      "[criterion 1]",
      "[criterion 2]"
    ],
    "priority": [1-5],
    "dependencies": "[dependencies or null]",
    "technologies": "[technologies or null]",
    "constraints": "[constraints or null]",
    "notes": "[notes or null]"
  },
  "timestamp": "[ISO timestamp]"
  }
```

Provide a summary message when complete:

```
## ✅ STEP 1 COMPLETED - Interview Conducted

All questions have been asked and answers captured.

**NEXT COMMAND:**

Provide the command file `02-recap.md` to an AI agent to continue with Step 2.

```
## ✅ STEP 1 COMPLETED - Interview Conducted

All questions have been asked and answers captured.

**Next Step:** Run command 02-recap.md to review the interview and request approval.

To proceed, provide the command file 02-recap.md to an AI agent.
```

## Notes

- This is the first step - no previous step checking required
- Ensure all answers are captured accurately
- Acceptance criteria should be specific and testable
- Wait for each answer before proceeding to the next question
