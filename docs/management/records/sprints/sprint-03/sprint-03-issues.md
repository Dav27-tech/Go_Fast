# Sprint 03 Issues – GOFAST

Milestone: `[AUTHOR INPUT: confirm Sprint 03 dates and milestone]`
Assignee: `[AUTHOR INPUT: confirm assignee(s)]`
Proposed total: 6 items, 18 Story Points, 26 hours. Confirm these estimates.

Repository issue snapshot checked 2026-12-21. These are proposed issue drafts,
not confirmed GitHub issues. Add the actual
issue number/link, assignee, milestone and dates after the Sprint 03 backlog is
approved. Labels, points and hour estimates below are proposals.

## Existing repository issues to check first

The repository currently has these open issues. Neither is confirmed as part
of Sprint 03; check for overlap before creating new issues:

| Issue | Title | Created | State | Assignee | Sprint 03 assignment |
|---|---|---|---|---|---|
| [#10](https://github.com/Dav27-tech/Go_Fast/issues/10) | FIX: Correct authentication validation | 2026-12-15 | Open | None | [AUTHOR INPUT: include in Sprint 03 or leave in backlog] |
| [#11](https://github.com/Dav27-tech/Go_Fast/issues/11) | FEAT: Implement JSON Web Token (JWT) authentication | 2026-12-15 | Open | None | [AUTHOR INPUT: include in Sprint 03 or leave in backlog] |

Review these issues against US-01, US-02 and US-03 to avoid creating
duplicates or changing their scope unintentionally.

Each section below is one proposed issue body. Labels use one `priority:*`
label and one `type:*` label if those labels are created in GitHub.

---

## Issue 1

**Title:** [TECH-01] Decide the backend technology stack and record it in an ADR
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:high`, `type:technical`
**Story Points:** 1 · **Estimate:** 2 h · **Depends on:** none

### Issue body

**Description**
The project document proposes Node.js for the backend, to be confirmed against
the team's skills. Compare the candidate stacks and record the decision.

**Expected outcome**
An Architecture Decision Record (ADR) in the repository documentation that
states the chosen backend stack and the reasons.

**Acceptance criteria**
- [ ] The ADR compares at least two candidate stacks against the team's skills and the project needs.
- [ ] The ADR states the chosen stack and the reasons.
- [ ] The ADR is saved in the repository documentation.
- [ ] The project document and the components diagram are updated if the stack differs from the proposal.

**Technical considerations**
- The stack must support PostgreSQL with PostGIS and Redis.
- Time-box the decision to 2 hours.

**Priority:** High

---

## Issue 2

**Title:** [TECH-02] Set up the repository structure and Docker Compose development environment
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:high`, `type:technical`
**Story Points:** 3 · **Estimate:** 4 h · **Depends on:** TECH-01

### Issue body

**Description**
Create a reproducible development environment for the GOFAST backend with the
API, PostgreSQL with PostGIS and Redis.

**Expected outcome**
One command starts the whole development environment and a health endpoint
responds.

**Acceptance criteria**
- [ ] The repository has a documented folder structure.
- [ ] One command starts the API, PostgreSQL with PostGIS and Redis.
- [ ] `.env.example` lists every required variable and no secret is committed.
- [ ] The README explains how to run the project.
- [ ] A health endpoint responds when the environment is running.

**Technical considerations**
- Docker and Docker Compose.
- Environment variables for the database, Redis and token secrets.

**Priority:** High

---

## Issue 3

**Title:** [TECH-03] Create the identity database migrations and seed the roles
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:high`, `type:technical`
**Story Points:** 3 · **Estimate:** 4 h · **Depends on:** TECH-02

### Issue body

**Description**
Create the tables needed by authentication, following the GOFAST relational
model: `roles`, `users` and `driver_profiles`.

**Expected outcome**
Migrations that create the identity tables on an empty database and a seeded
`roles` table.

**Acceptance criteria**
- [ ] Migrations create `roles`, `users` and `driver_profiles` with the keys and constraints of the relational model.
- [ ] The four roles (passenger, driver, admin, support) are seeded.
- [ ] The phone number is unique.
- [ ] Migrations can be applied on an empty database and rolled back.

**Technical considerations**
- UUID identifiers and TIMESTAMPTZ timestamps.
- PostGIS is enabled but not used yet.

**Priority:** High

---

## Issue 4

**Title:** [US-01] Implement account registration with OTP
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:high`, `type:feature`
**Story Points:** 5 · **Estimate:** 6 h · **Depends on:** TECH-03

### Issue body

**Description**
A visitor creates a passenger or driver account with name, phone number and
language, confirmed by an SMS code (OTP).

**Expected outcome**
Working registration endpoints covered by integration tests.

**Acceptance criteria**
- [ ] The visitor can request a code with a valid phone number.
- [ ] A code expires after 5 minutes and the number of attempts is limited.
- [ ] The account is created only after a valid code.
- [ ] An already registered phone number is rejected with a clear error.
- [ ] Invalid or missing fields return a validation error.
- [ ] Integration tests cover the success and error cases.

**Technical considerations**
- Endpoints `POST /v1/auth/otp/request` and `POST /v1/auth/otp/verify`.
- In development the OTP code is written to the server log. No real SMS gateway in this sprint.
- Phone numbers are stored in international format.

**Priority:** High

---

## Issue 5

**Title:** [US-02] Implement login with OTP and token issuance
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:high`, `type:feature`
**Story Points:** 3 · **Estimate:** 5 h · **Depends on:** US-01

### Issue body

**Description**
A registered user logs in with a phone number and an SMS code and receives
access and refresh tokens.

**Expected outcome**
Working login and token refresh covered by integration tests.

**Acceptance criteria**
- [ ] A registered, active user receives access and refresh tokens after a valid code.
- [ ] An unknown or inactive account is refused without revealing sensitive information.
- [ ] A wrong or expired code is refused and the attempts are limited.
- [ ] The access token is short-lived and the refresh token renews the session.
- [ ] Integration tests cover the success and error cases.

**Technical considerations**
- Reuse the OTP endpoints of US-01 and add token issuance and refresh.
- Token secrets come from environment variables.

**Priority:** High

---

## Issue 6

**Title:** [US-03] Implement role-based access control and profile view and update
**GitHub Issue:** [AUTHOR INPUT: add link/number after creation, or link an existing issue]
**Labels:** `priority:medium`, `type:feature`
**Story Points:** 3 · **Estimate:** 5 h · **Depends on:** US-02

### Issue body

**Description**
Protect the routes according to the user's role and let a user view and update
their own profile.

**Expected outcome**
Authentication and role middleware and profile endpoints covered by integration
tests.

**Acceptance criteria**
- [ ] Requests without a valid token receive 401.
- [ ] Requests with a role that lacks permission receive 403.
- [ ] A user can read and update only their own profile (name and language).
- [ ] The phone number cannot be changed through the profile endpoint.
- [ ] Invalid data returns a validation error.
- [ ] Integration tests cover 401, 403 and ownership.

**Technical considerations**
- Endpoints `GET /v1/users/me` and `PATCH /v1/users/me`.
- The role is read from the token and verified in the backend.

**Priority:** Medium
