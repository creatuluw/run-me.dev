1. Interview (Gather Requirements)
   ↓
2. Recap & Approval (Verify Understanding)
   ↓
3. Creation (Store in Database)
   ↓
4. Script Generation (Prepare for Execution)
   ↓
5. Execution (Implement Work)
   ↓
6. Completion (Verify and Mark Done)
```

---

## Understanding PRDs

### What is a PRD?

A PRD is a structured document containing:

- **Identity**: Unique ID, title, type
- **Requirements**: Detailed description, acceptance criteria
- **Context**: Priority, dependencies, technologies
- **Metadata**: Creation timestamp, interview ID, status

### PRD Types

**New Feature**
- Adding new functionality
- Creating new components
- Implementing new capabilities
- Example: "Add user authentication system"

**Refactor**
- Improving existing code
- Restructuring for better design
- Optimizing performance
- Example: "Refactor database connection layer"

**Bugfix**
- Fixing identified issues
- Resolving defects
- Patching vulnerabilities
- Example: "Fix login redirect bug"

**Other**
- Infrastructure work
- Documentation
- Research/prototyping
- Example: "Set up CI/CD pipeline"

### PRD Structure

```json
{
  "id": "PRD-YYYYMMDD-HHMMSS",
  "type": "New Feature|Refactor|Bugfix|Other",
  "title": "Descriptive Title",
  "description": "Detailed explanation of work",
  "acceptanceCriteria": [
    "Testable criterion 1",
    "Testable criterion 2"
  ],
  "priority": 1-5,
  "dependencies": "dependent-PRD-ID or null",
  "technologies": "list of technologies",
  "constraints": "any constraints or requirements",
  "notes": "additional context",
  "passes": false,
  "interviewId": "INT-YYYYMMDD-HHMMSS",
  "createdAt": "ISO timestamp",
  "status": "TODO|IN_PROGRESS|DONE|FAILED"
}
```

---

## The Interview Process

### Overview

Ralph conducts an interactive 9-question interview to gather complete requirements. The AI asks questions one-by-one, waiting for each answer before proceeding.

### Why an Interview?

- **Structured gathering**: Ensures all necessary information is collected
- **Clarity verification**: AI can ask clarifying questions
- **Context building**: Builds complete understanding before implementation
- **Human oversight**: You review and approve before proceeding
- **Traceability**: Interview is saved for reference

### Interview Flow

```
START
  ↓
Q1: Work Type
  ↓
Q2: Title
  ↓
Q3: Description
  ↓
Q4: Acceptance Criteria (multiple)
  ↓
Q5: Priority
  ↓
Q6: Dependencies
  ↓
Q7: Technologies
  ↓
Q8: Constraints
  ↓
Q9: Additional Notes
  ↓
RECAP & APPROVAL
  ↓
PRD CREATION
```

### Before the Interview

**Prepare** by gathering:
- Clear understanding of what needs to be done
- Any requirements or constraints
- Relevant technical details
- Dependencies on other work

**Time allocation**: 5-15 minutes for a typical PRD

---

## Answering Each Question

### Question 1: What type of work is this?

**Options**: New Project, New Feature, Refactor, Bugfix, Other

**How to Choose**:

**New Project** when:
- Creating an entirely new application or system from scratch
- Building a complete new product or service
- Starting fresh with no existing codebase
- System will automatically break requirements into multiple PRDs

**New Feature** when:

**New Feature** when:
- Adding new functionality
- Creating something from scratch
- Implementing new user workflows
- Expanding system capabilities

**Refactor** when:
- Improving existing code structure
- Optimizing performance
- Making code more maintainable
- Removing technical debt

**Bugfix** when:
- Fixing identified defects
- Resolving reported issues
- Addressing security vulnerabilities
- Correcting unexpected behavior

**Other** when:
- Work doesn't fit other categories
- Infrastructure setup
- Documentation or research
- Prototyping or experimentation

**Examples**:
```
New Feature: "Add user registration form"
Refactor: "Optimize database queries"
Bugfix: "Fix memory leak in image processing"
Other: "Set up automated testing infrastructure"
```

### Question 2: What is a short, descriptive title?

**Guidelines**:
- Keep under 10 words (ideally 5-8)
- Use action verbs (Add, Fix, Create, Implement)
- Be specific and descriptive
- Avoid ambiguous terms

**Good Examples**:
```
✅ "Add user authentication system"
✅ "Fix login page redirect bug"
✅ "Refactor database connection layer"
✅ "Implement password reset via email"
✅ "Create user profile management"
```

**Bad Examples**:
```
❌ "Auth stuff" (too vague)
❌ "Database work" (unspecific)
❌ "Bug" (no context)
❌ "Feature" (no description)
❌ "Do the login" (informal)
```

**Formula**: [Action Verb] + [Specific Subject] + [Optional Qualifier]

Examples:
- "Add" + "user authentication" + "system"
- "Fix" + "login redirect" + "bug"
- "Refactor" + "database" + "connection layer"

### Question 3: Provide a detailed description

**Purpose**: Provide complete context for the AI to understand what needs to be done.

**Structure**:

**Problem/Opportunity** (1-2 sentences):
- What is the problem?
- What is the opportunity?
- Why is this work needed?

```
Users currently cannot reset their passwords when forgotten,
leading to support tickets and account lockouts.
```

**Desired Outcome** (2-3 sentences):
- What should be the result?
- How should it work?
- What user experience should be achieved?

```
We need to implement a password reset flow that allows users to request
a reset link via email, set a new password through a secure link,
and regain access to their account without support intervention.
```

**Technical Context** (2-3 sentences):
- Any technical considerations?
- What systems are involved?
- Any architectural constraints?

```
The system should use JWT tokens for reset link validation,
bcrypt for secure password hashing, and integrate with our existing
email service (SendGrid). Reset links must expire after 24 hours.
```

**Key Requirements** (bullet points):
- What must be included?
- What constraints exist?
- Any special considerations?

```
- Must send reset link to user's registered email
- Link must be valid for exactly 24 hours
- Password must meet complexity requirements (8+ chars, mixed case, numbers)
- Must log all reset requests for audit
- Should prevent multiple concurrent reset links
```

**Complete Example**:
```
Users currently cannot reset their passwords when forgotten, leading to support
tickets and account lockouts. We need to implement a password reset flow
that allows users to request a reset link via email, set a new password
through a secure link, and regain access to their account without support
intervention.

The system should use JWT tokens for reset link validation, bcrypt for secure
password hashing, and integrate with our existing email service (SendGrid).
Reset links must expire after 24 hours.

Key requirements:
- Must send reset link to user's registered email
- Link must be valid for exactly 24 hours
- Password must meet complexity requirements
- Must log all reset requests for audit
- Should prevent multiple concurrent reset links
- Must handle expired/invalid links gracefully
- Should rate limit reset requests (5 per hour per email)
```

**Tips**:
- Be specific about what exists vs what's new
- Mention existing systems to integrate with
- State security considerations
- Include performance requirements
- Note any edge cases to handle

### Question 4: What are the acceptance criteria?

**This is THE MOST IMPORTANT QUESTION.**

**Purpose**: Define exactly what "done" means. These criteria will be tested to verify the work is complete.

**Guidelines**:
- 3-7 criteria per PRD (ideal: 5)
- Each criterion must be independently testable
- Include happy path AND error cases
- Write from user's perspective
- Be specific and unambiguous
- Use concrete examples (test/test123)

**Structure Each Criterion**:
```
[Action] + [Specific Value] + [Expected Outcome]
```

**Examples**:
```
✅ Navigate to /forgot-password page
✅ Enter email address "test@example.com"
✅ Click "Send Reset Link" button
✅ Verify email is sent (check test inbox)
✅ Click reset link in email
✅ Enter new password "NewPass123!"
✅ Click "Set Password" button
✅ Verify redirect to login page
✅ Verify login succeeds with new password
✅ Verify reset link becomes invalid after use
```

**Happy Path Examples**:
```
✅ User can successfully reset password with valid link
✅ User receives email within 30 seconds of request
✅ New password works immediately after reset
✅ User is logged out of other sessions after reset
```

**Error Case Examples**:
```
✅ Invalid reset link shows "Link expired or invalid" message
✅ Non-existent email shows generic "If account exists" message
✅ Expired link shows "This link has expired" message
✅ Used link shows "This link has already been used" message
✅ Password that doesn't meet requirements shows validation error
✅ Requesting reset twice shows "Reset link already sent" message
```

**Writing Specific Criteria**:
```
❌ Vague: "Password reset should work"
✅ Specific: "Navigate to /forgot-password, enter 'test@example.com',
            click send, verify email received within 30 seconds"

❌ Ambiguous: "Handle errors appropriately"
✅ Specific: "Enter invalid email 'not-real@test.com', verify message
            'If an account exists with this email, a reset link has been sent'"

❌ Implementation-focused: "Add forgot-password endpoint"
✅ User-focused: "User can request password reset from forgot-password page"
```

**Complete Example** (Password Reset):
```
1. Navigate to /forgot-password page
2. Verify form exists with email address field
3. Enter valid email address "test@example.com"
4. Click "Send Reset Link" button
5. Verify email is received in test inbox (within 30 seconds)
6. Verify email contains reset link
7. Click reset link from email
8. Verify redirect to /reset-password page
9. Verify page shows password and confirm password fields
10. Enter new password "NewSecure123!"
11. Enter same password in confirm field
12. Click "Set New Password" button
13. Verify redirect to /login page
14. Verify success message "Password updated successfully"
15. Verify login succeeds with new password
16. Verify login fails with old password
17. Attempt to use same reset link again
18. Verify error message "This link has already been used"
19. Wait 25 hours, attempt to use reset link again
20. Verify error message "This link has expired"
```

### Question 5: What is the priority level?

**Scale**: 1 (Highest) to 5 (Lowest)

**Priority Guidelines**:

**Priority 1 (Highest)**:
- Blocking other work
- Critical bugs in production
- Security vulnerabilities
- Urgent customer requirements
- Infrastructure outages

**Priority 2 (High)**:
- Core features for MVP
- Important performance improvements
- High-value customer requests
- Key integrations

**Priority 3 (Medium)**:
- Standard feature development
- Routine bugfixes
- Moderate improvements
- Documentation updates

**Priority 4 (Low)**:
- Nice-to-have features
- Minor optimizations
- Low-impact bugs
- Nice UI/UX improvements

**Priority 5 (Lowest)**:
- Future enhancements
- Research/prototyping
- Low-priority backlog items
- Nice-to-add functionality

**Examples**:
```
Priority 1: "Fix critical security vulnerability"
Priority 2: "Implement core authentication system"
Priority 3: "Add user profile editing"
Priority 4: "Improve page load times"
Priority 5: "Add dark mode theme"
```

**Choosing Priority**:
- What happens if this doesn't get done?
- Who is waiting for this?
- What's the impact of delay?
- Are there dependencies?

### Question 6: Are there any dependencies?

**Types of Dependencies**:

**PRD Dependencies**:
- Work must complete before this PRD
- Reference by PRD ID: `PRD-20250107-123456`

**System Dependencies**:
- External systems must be available
- Infrastructure must be set up
- APIs must be configured

**Data Dependencies**:
- Database schemas must exist
- Data migrations must be complete
- Test data must be available

**How to Specify**:

**Single Dependency**:
```
Depends on PRD-20250107-100000 (User Database Schema)
```

**Multiple Dependencies**:
```
- PRD-20250107-100000 (User Database Schema)
- PRD-20250107-110000 (Email Service Integration)
```

**System Dependency**:
```
Requires: SendGrid API account configured
Requires: MongoDB database running
```

**No Dependencies**:
```
No dependencies
```

**Examples**:
```
Password Reset PRD:
Depends on:
- PRD-20250107-090000 (User Authentication System)
- PRD-20250107-080000 (Email Service Setup)
Requires: SendGrid API configured, user database table exists

Bug Fix PRD:
No dependencies (can be done independently)
```

**Important**:
- Be honest about dependencies
- Create dependent PRDs first
- If uncertain, list potential dependencies
- Update if dependencies change

### Question 7: What technologies are involved?

**Purpose**: Help AI understand the technical stack and choose appropriate implementation approaches.

**Categories to Include**:

**Languages**:
- JavaScript, TypeScript, Python, Java, C#, Go, etc.

**Frameworks**:
- React, Vue, Angular, Express, Django, Spring Boot, etc.

**Libraries/Packages**:
- JWT (jsonwebtoken), bcrypt, React Router, Mongoose, etc.

**Databases**:
- MongoDB, PostgreSQL, MySQL, Redis, etc.

**APIs/Services**:
- REST, GraphQL, SendGrid, Stripe, AWS S3, etc.

**Tools/Infrastructure**:
- Docker, Kubernetes, Nginx, PM2, etc.

**Examples**:

**Full Stack PRD**:
```
- TypeScript (frontend and backend)
- React (frontend framework)
- Express.js (backend framework)
- MongoDB (database)
- JWT (jsonwebtoken library)
- bcrypt (password hashing)
- Nodemailer (email sending)
- SendGrid API (email service)
```

**Frontend PRD**:
```
- JavaScript
- React
- React Router
- Axios (HTTP client)
- Tailwind CSS (styling)
```

**Backend PRD**:
```
- Python
- Django (web framework)
- Django REST Framework (API)
- PostgreSQL (database)
- Celery (task queue)
- Redis (cache)
```

**Infrastructure PRD**:
```
- Docker (containerization)
- Docker Compose (orchestration)
- Nginx (reverse proxy)
- PM2 (process manager)
- Ubuntu Linux (OS)
```

**Why This Matters**:
- AI can choose right implementation patterns
- Helps determine compatible libraries
- Influences code structure and architecture
- Affects testing approach

### Question 8: Are there any constraints or risks?

**Types of Constraints**:

**Performance**:
```
Must handle 1000+ concurrent users
Page load time must be under 2 seconds
API response time must be under 200ms
```

**Security**:
```
Must use bcrypt for password hashing
Must encrypt sensitive data at rest
Must validate all user inputs
Must implement rate limiting
```

**Compliance**:
```
Must comply with GDPR
Must follow OWASP security guidelines
Must meet PCI-DSS requirements
```

**Time**:
```
Must complete by Friday (deadline)
Must be deployable by end of sprint
```

**Budget**:
```
Cannot use paid services
Must use open-source libraries only
```

**Technical**:
```
Must work in IE11 (legacy support)
Must be compatible with existing API v1
Cannot change database schema
```

**Business**:
```
Must not disrupt existing users
Must maintain backward compatibility
Cannot change existing workflows
```

**Examples**:

**Password Reset PRD**:
```
Security Constraints:
- Must use bcrypt with salt rounds of 10
- Reset tokens must be cryptographically secure
- Must not reveal if email exists in system

Performance Constraints:
- Email must be sent within 30 seconds of request
- Reset link validation must complete under 100ms

Business Constraints:
- Must not expose existing emails (privacy)
- Must log all reset requests for audit
- Must prevent abuse (rate limiting)
```

**Performance Optimization PRD**:
```
Performance Constraints:
- Page load time must be under 2 seconds
- Database queries must complete under 50ms
- Must handle 10,000 concurrent users

Technical Constraints:
- Cannot change database schema
- Must maintain API compatibility
- Must work with existing cache layer
```

**Bug Fix PRD**:
```
Constraints:
- Cannot break existing functionality
- Must not introduce new issues
- Fix must be backward compatible
- Must not require database migration
```

### Question 9: Any additional notes?

**Purpose**: Provide any context that doesn't fit in other questions.

**What to Include**:

**Context**:
- Reference similar features
- Mention previous attempts
- Link to documentation
- Provide examples

**Preferences**:
- Approaches to favor
- Patterns to follow
- Style guidelines
- Architecture preferences

**Future Work**:
- Related features not in scope
- Potential enhancements
- Follow-up work needed

**Tips for AI**:
- Specific implementation hints
- Common pitfalls to avoid
- Known issues or gotchas
- Best practices

**Examples**:

**Password Reset PRD**:
```
Additional Notes:
- Follow OWASP password reset guidelines: https://owasp.org/www-project-forgot-password-cheat-sheet/
- Use same email template style as other notifications
- Reset link should be single-use only
- Consider adding 2FA in future iteration (but not in this PRD)
- Log all events for debugging and audit purposes
- Reference: See /docs/password-reset-flow.md for detailed flow diagram
```

**Refactor PRD**:
```
Additional Notes:
- Focus on improving testability
- Keep existing API signatures intact
- Add comments explaining complex logic
- Consider performance impact
- Reference: /docs/database-architecture.md for context
```

**Bug Fix PRD**:
```
Additional Notes:
- Bug occurs only in Safari browser
- Started happening after deployment on 2025-01-01
- Related issue: GITHUB-123
- Test on both production and staging environments
- See /logs/error-2025-01-05.log for details
```

**If No Additional Notes**:
```
No additional notes
```

---

## Writing Excellent Acceptance Criteria

### Why Acceptance Criteria Matter

Acceptance criteria are the definition of "done". They determine whether the work is complete and correct.

**For AI**:
- Clear test plan
- Unambiguous success criteria
- Understands what to implement
- Can verify work is done

**For Humans**:
- Can test manually
- Knows what to expect
- Can verify completion
- Has acceptance test cases

### The Three-Part Formula

Each criterion should have:

1. **Action**: What user/system does
2. **Value**: Specific input or condition
3. **Outcome**: Expected result or behavior

**Formula**:
```
[Action] + [with/using] + [Value] → [Outcome]
```

**Examples**:
```
Navigate to /login page + with valid credentials → Redirect to /dashboard
Enter invalid password + for existing user → Show "Invalid password" error
Submit reset form + with expired token → Show "Link expired" message
```

### Types of Acceptance Criteria

**Functional Criteria**:
- What the system does
- Features and capabilities
- User workflows

**Example**:
```
✅ User can login with valid credentials
✅ User can logout
✅ User can update profile
```

**Error Handling Criteria**:
- How errors are handled
- Error messages shown
- Graceful degradation

**Example**:
```
✅ Invalid credentials show "Invalid username or password"
✅ Server errors show "Something went wrong, please try again"
✅ Network errors allow retry
```

**Validation Criteria**:
- Input validation
- Data integrity
- Business rules

**Example**:
```
✅ Email must be valid format
✅ Password must be 8+ characters
✅ Username must be 3-20 characters
```

**Security Criteria**:
- Authentication
- Authorization
- Data protection

**Example**:
```
✅ Password is hashed with bcrypt
✅ Sensitive data is encrypted at rest
✅ JWT tokens expire after 1 hour
```

**Performance Criteria**:
- Response times
- Throughput
- Resource usage

**Example**:
```
✅ Login completes within 2 seconds
✅ Page loads within 3 seconds
✅ API responds within 200ms
```

**UX/UI Criteria**:
- User interface
- User experience
- Accessibility

**Example**:
```
✅ Form validation shows inline errors
✅ Loading spinner shows during submission
✅ Success message displays after completion
```

### Good vs Bad Criteria

**Bad Criteria**:
```
❌ "It should work"
❌ "Make it better"
❌ "Fix the bug"
❌ "Add a nice UI"
❌ "Handle errors"
❌ "Make it fast"
```

**Good Criteria**:
```
✅ "Navigate to /login, enter 'test@test.com' / 'password123', click submit,
    verify redirect to /dashboard"
✅ "Load page, verify load time is under 2 seconds"
✅ "Enter invalid email 'not-real@test', verify error message
    'Invalid email address'"
✅ "Submit form with missing fields, verify all required fields show
    inline validation errors"
```

### Making Criteria Testable

**Use Specific Values**:
```
❌ "Enter valid email"
✅ "Enter email 'test@example.com'"
```

**Specify Expected Behavior**:
```
❌ "Should handle errors"
✅ "Shows error message 'Connection failed' and allows retry"
```

**Include Verification Steps**:
```
❌ "User can reset password"
✅ "Click reset link, enter 'NewPass123!', click submit, verify
    redirect to /login and verify login succeeds with new password"
```

**Cover Edge Cases**:
```
❌ "Password reset works"
✅ "Password reset works with valid link (30 min old)"
✅ "Password reset shows error with expired link (25 hours old)"
✅ "Password reset shows error with already-used link"
```

### Organizing Criteria

**Happy Path First**:
```
1. User can successfully complete primary workflow
2. All standard features work as expected
3. System handles normal operations correctly
```

**Then Error Cases**:
```
4. Invalid input shows appropriate error
5. System handles missing data gracefully
6. Errors don't crash the application
```

**Then Edge Cases**:
```
7. System handles concurrent requests
8. Timeouts are handled gracefully
9. Boundary conditions work correctly
```

### Complete Example: User Login

**Happy Path**:
1. Navigate to /login page
2. Verify form exists with username and password fields
3. Enter username "testuser" and password "Password123!"
4. Click "Login" button
5. Verify redirect to /dashboard
6. Verify session cookie "auth_token" exists
7. Refresh dashboard page
8. Verify user remains logged in

**Error Cases**:
9. Navigate to /login page
10. Click "Login" button without entering credentials
11. Verify error "Username and password are required"
12. Enter username "testuser" and password "wrongpass"
13. Click "Login" button
14. Verify error "Invalid username or password"
15. Verify user is NOT redirected to /dashboard

**Edge Cases**:
16. Enter username "testuser" (case sensitive)
17. Enter password "password123" (wrong case)
18. Verify error "Invalid username or password"
19. Enter username that doesn't exist
20. Verify error "Invalid username or password"
21. Verify error message is same as invalid password (security)

**Security**:
22. Successfully login as "testuser"
23. Verify session cookie expires in 1 hour
24. Attempt to login again with same credentials
25. Verify succeeds (concurrent sessions allowed)
26. Logout
27. Verify session cookie is removed
28. Attempt to access /dashboard
29. Verify redirect to /login (session expired)

**Total**: 29 specific, testable criteria

---

## PRD Examples

### Example 1: New Feature - User Registration

```json
{
  "id": "PRD-20250107-140000",
  "type": "New Feature",
  "title": "Implement User Registration",
  "description": "Create a user registration system that allows new users to sign up
  for accounts. The system should validate email format and password strength,
  send a verification email, and create user account only after verification.
  Use JWT for session management and bcrypt for password hashing.",
  "acceptanceCriteria": [
    "Navigate to /register page, verify form exists with username, email, and password fields",
    "Enter valid data: username='newuser', email='newuser@example.com', password='SecurePass123!'",
    "Click 'Register' button",
    "Verify email is sent to 'newuser@example.com' within 30 seconds",
    "Verify email contains verification link",
    "Click verification link from email",
    "Verify redirect to /login page",
    "Verify success message 'Account verified successfully'",
    "Attempt to login with new credentials",
    "Verify login succeeds and redirect to /dashboard",
    "Navigate to /register page, enter email with invalid format 'not-an-email'",
    "Click 'Register', verify error 'Invalid email address'",
    "Navigate to /register page, enter password 'weak'",
    "Click 'Register', verify error 'Password must be at least 8 characters'",
    "Navigate to /register page, enter existing username 'testuser'",
    "Click 'Register', verify error 'Username already exists'",
    "Verify error message does not reveal if email is registered",
    "Attempt to access /dashboard before verification",
    "Verify redirect to /login with message 'Please verify your email first'"
  ],
  "priority": 2,
  "dependencies": "PRD-20250107-130000 (User Database Schema)",
  "technologies": "TypeScript, React, Express.js, MongoDB, JWT, bcrypt, Nodemailer, SendGrid",
  "constraints": "Must use bcrypt with 10 salt rounds, JWT tokens expire in 1 hour, verification links expire in 24 hours",
  "notes": "Follow OWASP registration guidelines, use same email style as other notifications",
  "passes": false,
  "interviewId": "INT-20250107-140000",
  "createdAt": "2025-01-07T14:00:00Z",
  "status": "TODO"
}
```

### Example 2: Bugfix - Login Redirect Loop

```json
{
  "id": "PRD-20250107-150000",
  "type": "Bugfix",
  "title": "Fix Login Redirect Loop in Safari",
  "description": "Users are experiencing a redirect loop when attempting to login
  in Safari browser (macOS and iOS). After entering credentials and clicking login,
  the page redirects to /dashboard, then immediately redirects back to /login.
  This issue does not occur in Chrome or Firefox. The issue started after deployment
  on 2025-01-05. Authentication tokens appear to be set but not recognized
  by Safari's cookie storage due to SameSite attribute issues.",
  "acceptanceCriteria": [
    "Open Safari browser on macOS",
    "Navigate to /login page",
    "Enter valid credentials 'testuser' / 'Password123!'",
    "Click 'Login' button",
    "Verify redirect to /dashboard",
    "Verify dashboard page loads and displays user information",
    "Refresh dashboard page",
    "Verify user remains logged in (no redirect to /login)",
    "Logout",
    "Verify session cookie is removed",
    "Verify redirect to /login page",
    "Repeat steps 2-5 in Safari on iOS",
    "Verify same successful behavior",
    "Verify fix does not break Chrome or Firefox",
    "Test in Chrome: verify login works normally",
    "Test in Firefox: verify login works normally"
  ],
  "priority": 1,
  "dependencies": null,
  "technologies": "JavaScript, React, Express.js, JWT",
  "constraints": "Must not break existing functionality in Chrome/Firefox, must maintain backward compatibility",
  "notes": "Issue only in Safari, started after 2025-01-05 deployment, likely SameSite cookie attribute issue. See /logs/safari-redirect-error-2025-01-05.log for details. Related issue: GITHUB-456",
  "passes": false,
  "interviewId": "INT-20250107-150000",
  "createdAt": "2025-01-07T15:00:00Z",
  "status": "TODO"
}
```

### Example 3: Refactor - Database Query Optimization

```json
{
  "id": "PRD-20250107-160000",
  "type": "Refactor",
  "title": "Optimize Dashboard Data Queries",
  "description": "The dashboard page currently loads slowly (6-8 seconds) due to
  multiple sequential database queries and lack of caching. We need to optimize
  by adding database indexes, implementing Redis caching, and combining queries
  where possible. Target: load time under 2 seconds. The refactoring must not
  change the API interface or response format to maintain compatibility with
  existing clients.",
  "acceptanceCriteria": [
    "Load /dashboard page and measure initial load time",
    "Verify initial load time is over 5 seconds (confirms problem)",
    "Add database indexes on commonly queried fields",
    "Verify indexes are created successfully",
    "Implement Redis caching for dashboard data",
    "Verify cache stores data correctly",
    "Load /dashboard page again",
    "Verify load time is under 2 seconds",
    "Verify dashboard displays correct data",
    "Verify no data is missing or incorrect",
    "Test cache invalidation: update user data",
    "Verify cache is invalidated on next dashboard load",
    "Verify fresh data is loaded from database",
    "Test concurrent access: load dashboard from multiple browsers simultaneously",
    "Verify all requests complete within 2 seconds",
    "Test cache expiration: wait 5 minutes, load dashboard",
    "Verify cache expires and data is refreshed from database",
    "Verify API response format is unchanged",
    "Verify existing clients continue working without modifications",
    "Run existing test suite",
    "Verify all tests pass"
  ],
  "priority": 3,
  "dependencies": null,
  "technologies": "TypeScript, Express.js, MongoDB, Redis, Mongoose",
  "constraints": "Must maintain API compatibility, cannot change database schema, cache TTL 5 minutes",
  "notes": "Focus on query performance first, then add caching. Don't prematurely optimize. Monitor query logs to identify slow queries. See /docs/performance-optimization.md for guidelines.",
  "passes": false,
  "interviewId": "INT-20250107-160000",
  "createdAt": "2025-01-07T16:00:00Z",
  "status": "TODO"
}
```

---

## Common Pitfalls

### Pitfall 1: Vague Requirements

**Problem**:
```
❌ "Make the login better"
❌ "Fix the performance issues"
❌ "Add user management"
```

**Solution**:
```
✅ "Implement password reset via email"
✅ "Optimize dashboard queries to load under 2 seconds"
✅ "Add user profile creation, editing, and deletion"
```

### Pitfall 2: Untestable Criteria

**Problem**:
```
❌ "User experience should be good"
❌ "Code should be clean"
❌ "Make it intuitive"
```

**Solution**:
```
✅ "Form shows inline validation errors"
✅ "All functions have error handling"
✅ "Navigation menu is always visible"
```

### Pitfall 3: Too Many Criteria

**Problem**: 20+ criteria in one PRD makes it hard to manage and test.

**Solution**: Split into multiple PRDs:
```
PRD 1: Basic login functionality (5 criteria)
PRD 2: Remember me feature (3 criteria)
PRD 3: Password reset (8 criteria)
```

### Pitfall 4: Missing Error Cases

**Problem**: Only happy path, no error handling.

**Solution**: Include error cases:
```
Happy Path: User logs in with valid credentials
Error Cases: Invalid credentials, missing fields, server errors
Edge Cases: Concurrent sessions, expired tokens
```

### Pitfall 5: Implementation-Focused Criteria

**Problem**: Describing HOW to implement, not WHAT to implement.

**Solution**: Focus on behavior:
```
❌ "Add JWT authentication to /api/login"
✅ "User can login with valid credentials and receive session token"
```

### Pitfall 6: Ignoring Dependencies

**Problem**: PRD cannot be completed because dependencies aren't ready.

**Solution**: Identify and list dependencies:
```
Depends on:
- PRD-20250107-130000 (User Database Schema)
- PRD-20250107-140000 (Email Service Setup)
```

### Pitfall 7: Wrong Priority

**Problem**: Critical work deprioritized, nice-to-have work prioritized.

**Solution**: Use priority guidelines:
```
Priority 1: Blocking bugs, security issues
Priority 2: Core features
Priority 3: Standard features
Priority 4-5: Nice-to-have
```

### Pitfall 8: Missing Context

**Problem**: AI doesn't have enough information to implement correctly.

**Solution**: Provide complete context in description and notes:
```
- Reference similar features
- Link to documentation
- Mention constraints
- Provide examples
```

### Pitfall 9: Too Large PRD

**Problem**: One PRD tries to do too much, becomes unmanageable.

**Solution**: The system now handles this automatically through PRD chunking:
```
Large PRD: "Implement complete authentication system"
  → PRD 1: User registration
  → PRD 2: User login
  → PRD 3: Password reset
  → PRD 4: Session management
  → PRD 5: Profile management
```

**Automatic PRD Chunking**:
Ralph automatically detects large asks and breaks them into multiple PRDs:

**Triggers**:
- Type is "New Project"
- 10+ acceptance criteria
- Description is >500 words
- Multiple independent features mentioned
- High complexity noted

**How It Works**:
1. After interview approval, Ralph analyzes the requirements
2. Creates a PRD plan grouping related criteria
3. Establishes dependencies between PRDs
4. Presents the plan for user approval
5. Generates multiple PRDs with proper sequencing

**Benefits**:
- Each PRD has 3-7 criteria (well-sized)
- Logical grouping by theme/functionality
- Proper dependencies established
- Clear execution order
- Independent testability

**Example PRD Plan Output**:
```
## PRD PLAN
This work has been split into 5 PRDs:

### PRD 1: User Database Schema (Priority: 1)
**Focus:** Create user database tables and relationships
**Acceptance Criteria:**
- Users table created with all required fields
- Proper indexes created for performance
- Relationships established correctly
**Dependencies:** None

### PRD 2: User Registration API (Priority: 2)
**Focus:** Implement user registration endpoint
**Acceptance Criteria:**
- POST /api/register accepts valid data
- Returns 201 on successful registration
- Returns 400 with proper error messages
**Dependencies:** PRD-1

[Continue for all PRDs...]
```

**Manual Chunking**:
If Ralph's automatic chunking doesn't apply (not a big ask), you can still manually create multiple PRDs:
```
Large PRD: "Implement complete authentication system"
  → PRD 1: User registration
  → PRD 2: User login
  → PRD 3: Password reset
  → PRD 4: Session management
  → PRD 5: Profile management
```

### Pitfall 10: No Security Considerations

**Problem**: Security overlooked, leads to vulnerabilities.

**Solution**: Include security constraints and criteria:
```
Constraints:
- Must use bcrypt for passwords
- Must validate all inputs
- Must implement rate limiting

Criteria:
- Verify password is hashed (not plain text)
- Verify XSS attacks are prevented
- Verify SQL injection is prevented
```

---

## Best Practices

### For Interview Process

**1. Prepare Before Starting**
- Gather requirements and constraints
- Identify dependencies
- Know the technical stack

**2. Be Specific and Clear**
- Use concrete examples
- Avoid ambiguity
- Provide context

**3. Think from User's Perspective**
- How will this be used?
- What should the experience be?
- What could go wrong?

**4. Include Error Cases**
- Invalid inputs
- Missing data
- Network failures
- System errors

**5. Review Carefully**
- Check title is accurate
- Verify all criteria are listed
- Confirm priority is appropriate
- Ensure dependencies are correct

### For Writing Acceptance Criteria

**1. Make Each Criterion Testable**
- Can it be verified independently?
- Is there a clear pass/fail?
- Can it be automated?

**2. Use Specific Values**
- Enter 'test@example.com', not 'valid email'
- Verify error 'Invalid username', not 'shows error'
- Expect redirect to /dashboard, not 'redirects correctly'

**3. Cover Happy Path and Errors**
- What happens when things go right?
- What happens when things go wrong?
- What are the edge cases?

**4. Keep Criteria Independent**
- Each criterion can be tested separately
- Failure of one doesn't block testing others
- Progress can be tracked

**5. Limit to 3-7 Criteria**
- Too few: incomplete definition
- Too many: hard to manage
- Split large PRDs if needed

### For PRD Structure

**1. Start Small**
- Begin with simple PRDs
- Learn what works
- Scale up gradually

**2. Focus on One Thing**
- Each PRD has clear purpose
- Avoid mixing concerns
- Make it atomic

**3. Use Priorities Effectively**
- Critical work first
- Dependencies before dependents
- Core before nice-to-have

**4. Be Honest About Dependencies**
- List all dependencies
- Create dependent PRDs first
- Update if things change

**5. Provide Context**
- Why is this needed?
- What problem does it solve?
- What's the desired outcome?

### For Team Collaboration

**1. Share PRDs for Review**
- Get feedback before implementation
- Ensure alignment
- Catch issues early

**2. Reference Related Work**
- Link to similar PRDs
- Reference documentation
- Provide examples

**3. Document Decisions**
- Why this approach?
- What alternatives were considered?
- What constraints exist?

**4. Maintain Consistency**
- Use similar structure
- Follow naming conventions
- Match style guidelines

---

## Reference

### PRD Field Reference

| Field | Type | Required | Description | Example |
|-------|------|----------|-------------|----------|
| `id` | string | Yes | Unique identifier | "PRD-20250107-123456" |
| `type` | enum | Yes | Work type | "New Feature" |
| `title` | string | Yes | Short description | "User Registration" |
| `description` | string | Yes | Detailed explanation | "Create user registration..." |
| `acceptanceCriteria` | array | Yes | Testable criteria | ["Criterion 1", ...] |
| `priority` | number | Yes | 1-5 scale | 2 |
| `dependencies` | string/null | No | Dependent PRDs | "PRD-123" |
| `technologies` | string/null | No | Tech stack | "React, Node.js" |
| `constraints` | string/null | No | Requirements | "Use bcrypt" |
| `notes` | string/null | No | Additional info | "See docs" |
| `passes` | boolean | Yes (default false) | Completion status | false |
| `interviewId` | string | Yes | Interview reference | "INT-123456" |
| `createdAt` | string | Yes | ISO timestamp | "2025-01-07T12:00:00Z" |
| `status` | enum | Yes (default TODO) | Current status | "TODO" |

### Priority Reference

| Priority | Description | Use Cases |
|----------|-------------|------------|
| 1 | Highest | Blocking bugs, security issues, urgent features |
| 2 | High | Core features, important fixes, critical integrations |
| 3 | Medium | Standard features, routine bugfixes, documentation |
| 4 | Low | Nice-to-have features, minor improvements |
| 5 | Lowest | Future enhancements, research, low priority |

### Type Reference

| Type | Description | Examples |
|------|-------------|------------|
| New Project | Creating entirely new system | E-commerce platform, social media app, SaaS product |
| New Feature | Adding functionality | User registration, dashboard, reports |
| Refactor | Improving existing code | Query optimization, code restructuring |
| Bugfix | Fixing defects | Login bug, memory leak, data corruption |
| Other | Infrastructure, research | CI/CD setup, prototype, documentation |

### Status Reference

| Status | Description | When to Use |
|--------|-------------|--------------|
| TODO | Not started | Initial state |
| IN_PROGRESS | Currently being worked on | Execution started |
| DONE | Complete | All criteria met |
| FAILED | Failed to complete | Cannot be completed, needs new PRD |

### Common Commands

```powershell
# Create PRD
opencode run "RUN-ME.md"

# View all PRDs
Get-Content prd\prd.json | ConvertFrom-Json

# View specific PRD
Get-Content prd\prd.json | ConvertFrom-Json | Where-Object { $_.id -eq "PRD-20250107-123456" }

# Update PRD status
$prds = Get-Content prd\prd.json | ConvertFrom-Json
$prds | Where-Object { $_.id -eq "PRD-20250107-123456" } | ForEach-Object { $_.status = "DONE" }
$prds | ConvertTo-Json -Depth 10 | Out-File prd\prd.json

# Execute PRD
cd prd\runs\PRD-20250107-123456
.\PRD-20250107-123456-run.ps1

# Monitor progress
Get-Content prd\logs\PRD-20250107-123456.md -Wait -Tail 20
```

---

## Conclusion

Creating effective PRDs is essential for Ralph's success. By following this guide, you'll ensure:

- ✅ Clear, unambiguous requirements
- ✅ Testable acceptance criteria
- ✅ Proper prioritization
- ✅ Complete context for implementation
- ✅ Successful execution

**Key Takeaways**:
1. Be specific and detailed in descriptions
2. Write excellent acceptance criteria (3-7, testable, specific)
3. Include error cases and edge cases
4. Use priorities effectively
5. Identify dependencies accurately
6. Provide complete context
7. Review carefully before approving

**Remember**: A well-written PRD is the foundation for successful implementation.

For additional information, see:
- Ralph Operating Manual: `dev/docs/ralph-operating-manual.md`
- Ralph Architecture: `dev/docs/ralph-architecture.md`
- Troubleshooting Guide: `dev/docs/troubleshooting-guide.md`

---

**Happy PRD creation! 🚀**