# PRD Creation Guide - Lite

## Quick Process

1. Feed `RUN-ME.md` to OpenCode
2. Answer 9 interview questions clearly:
   - Type (Feature/Refactor/Bugfix)
   - Title (under 10 words, descriptive)
   - Description (problem + desired outcome + context)
   - Acceptance criteria (3-7 testable, specific steps)
   - Priority (1=highest, 5=lowest)
   - Dependencies (PRD IDs or null)
   - Technologies (languages, frameworks, tools)
   - Constraints (security, performance, time limits)
   - Notes (references, preferences)
3. Approve recap when correct
4. PRD is created automatically

## Key Tips

- **Keep PRDs small**: One clear objective, 30-60 min implementation
- **Write testable criteria**: Use concrete values (test@test.com), include error cases
- **Be specific**: Define exactly what "done" means
- **Use priorities wisely**: 0=setup, 1-2=core, 3-5=nice-to-have
- **List dependencies**: Reference PRD IDs that must complete first

## Example Criteria

✅ "Navigate to /login, enter 'test@test.com'/'Pass123!', submit, verify redirect to /dashboard"
❌ "Login should work"