# Sprint Planning Meeting Minutes – Sprint 03

**Document Code:** ACT-SP-003  
**Project:** GOFAST – Ride-hailing platform for motorbike taxis and taxis in Goma  
**Sprint:** 03  
**Planning Date:** [AUTHOR INPUT: planning date]  
**Sprint Start Date:** [AUTHOR INPUT: confirmed start date]  
**Sprint End Date:** [AUTHOR INPUT: confirmed end date]  
**Sprint Duration:** Proposed: 1 week (5 working days); confirm  
**Scrum Master:** AMANI MUSAFIRI David  
**Product Owner:** Not identified  
**Development Team:** AMANI MUSAFIRI David [AUTHOR INPUT: add other team members, if any]  
**Repository:** https://github.com/dav27-tech/go_fast  
**GitHub Project:** https://github.com/users/Dav27-tech/projects/2

> This is a proposed Sprint 03 plan, not a confirmed record of work completed.
> The repository currently has [open issue #10](https://github.com/Dav27-tech/Go_Fast/issues/10)
> and [open issue #11](https://github.com/Dav27-tech/Go_Fast/issues/11), but neither
> is confirmed as assigned to Sprint 03. Confirm dates, issue links, workload and
> assignments before treating the proposed backlog below as committed.

---

## 1. Sprint Goal

**Sprint Goal:**

Establish the technical foundation of GOFAST and deliver working account
registration, login and role-based access in the backend, so that a passenger
or a driver can create an account and authenticate.

The sprint goal is:
- Clear and understandable to all team members.
- Focused on a specific and achievable outcome.
- Aligned with the project's overall objectives (core ride-hailing workflow first).
- Realistic considering the sprint duration and team capacity.

**Proposed Expected Outcome (confirm before committing):**

At the end of the sprint the repository contains a documented technology stack
decision, a reproducible development environment (API, PostgreSQL with PostGIS,
Redis), database migrations for the identity tables, and authentication
endpoints (registration and login by OTP, token issuance, role-based access,
profile view and update) covered by automated integration tests.

## 2. Proposed Product Backlog Items

| ID | User Story / Backlog Item | GitHub Issue | Priority | SP |
|---|---|---|---|---|
| TECH-01 | Decide the backend technology stack and record it in an ADR | [AUTHOR INPUT: add or confirm issue link] | Proposed high | Proposed 1 |
| TECH-02 | Set up the repository structure and Docker Compose development environment | [AUTHOR INPUT: add or confirm issue link] | Proposed high | Proposed 3 |
| TECH-03 | Create the identity database migrations and seed the roles | [AUTHOR INPUT: add or confirm issue link] | Proposed high | Proposed 3 |
| US-01 | Registration of a passenger or driver account with OTP | [AUTHOR INPUT: add or confirm issue link] | Proposed high | Proposed 5 |
| US-02 | Login with OTP and token issuance | [AUTHOR INPUT: add or confirm issue link] | Proposed high | Proposed 3 |
| US-03 | Role-based access control and profile view and update | [AUTHOR INPUT: add or confirm issue link] | Proposed medium | Proposed 3 |
| | **Proposed total** | | | **18** |

**Story Points Summary:**

- Proposed Story Points: 18
- Proposed Backlog Items: 6
- Sprint Capacity: [AUTHOR INPUT: confirm capacity] Story Points (26 proposed working hours)

**Important Considerations:**

- The proposed items are based on the project document (chapter 12); confirm
  their current priority and scope.
- Items US-01 to US-03 are Must stories in the project document.
- [AUTHOR INPUT: confirm proposed priorities with the instructor/reviewer.]
- The mobile app screens (W-02, W-03, W-04) are not part of this sprint on
  purpose: the backend is built and tested first.
- Unfinished Sprint 02 items are not transferred automatically; confirm which
  proposed items are selected after reviewing priorities.

## 3. Task Breakdown and Assignments

| ID | Task Description | Related Issue | Assignee | Estimate |
|---|---|---|---|---|
| TASK-001 | Compare the candidate stacks against the team's skills and write the ADR | TECH-01 | AMANI MUSAFIRI David | 2 h proposed |
| TASK-002 | Create the repository structure, Dockerfile, docker-compose (API, PostgreSQL with PostGIS, Redis), `.env.example` and run instructions | TECH-02 | AMANI MUSAFIRI David | 4 h proposed |
| TASK-003 | Write migrations for roles, users and driver_profiles and seed the four roles | TECH-03 | AMANI MUSAFIRI David | 3 h proposed |
| TASK-004 | Add the migration commands to the development scripts and verify rollback | TECH-03 | AMANI MUSAFIRI David | 1 h proposed |
| TASK-005 | Implement the OTP request endpoint (generation, expiry, attempt limit, development SMS logger) | US-01 | AMANI MUSAFIRI David | 3 h proposed |
| TASK-006 | Implement OTP verification and account creation with validation, unique phone number and integration tests | US-01 | AMANI MUSAFIRI David | 3 h proposed |
| TASK-007 | Implement login (OTP request and verification) with access and refresh tokens | US-02 | AMANI MUSAFIRI David | 3 h proposed |
| TASK-008 | Write integration tests for the login error cases (unknown or inactive account, wrong or expired code, attempt limit) | US-02 | AMANI MUSAFIRI David | 2 h proposed |
| TASK-009 | Implement the authentication and role middleware with 401 and 403 responses | US-03 | AMANI MUSAFIRI David | 3 h proposed |
| TASK-010 | Implement GET and PATCH `/v1/users/me` with ownership checks and tests | US-03 | AMANI MUSAFIRI David | 2 h proposed |
| | **Total Estimated Effort** | | | **26 h** |

**Task Breakdown Guidelines:**

- Tasks contribute to completing a selected backlog item.
- Each task has a clear and actionable description.
- Dependencies: TECH-02 before TECH-03; TECH-03 before US-01; US-01 before
  US-02; US-02 before US-03.

**Note:** Story Points measure relative effort, complexity and uncertainty,
while hours estimate working time.

## 4. Acceptance Criteria

### TECH-01 – Backend technology stack decision

**Description:**

Choose the backend stack and record the decision with its reasons.

**Acceptance Criteria:**

- [ ] The ADR compares at least two candidate stacks against the team's skills and the project needs.
- [ ] The ADR states the chosen stack and the reasons.
- [ ] The decision is saved in the repository documentation.
- [ ] The project document and the components diagram are updated if the stack differs from the proposal.

**Technical Considerations:**

- The project document lists Node.js as a proposal to be confirmed against the team's skills.
- The stack must support PostgreSQL with PostGIS and Redis.

### TECH-02 – Repository structure and development environment

**Description:**

Create a reproducible development environment.

**Acceptance Criteria:**

- [ ] The repository has a documented folder structure.
- [ ] One command starts the API, PostgreSQL with PostGIS and Redis.
- [ ] `.env.example` lists every required variable and no secret is committed.
- [ ] The README explains how to run the project.
- [ ] A health endpoint responds when the environment is running.

**Technical Considerations:**

- Docker and Docker Compose.
- Environment variables for the database, Redis and token secrets.

### TECH-03 – Identity database migrations

**Description:**

Create the tables needed by authentication from the relational model.

**Acceptance Criteria:**

- [ ] Migrations create `roles`, `users` and `driver_profiles` with the keys and constraints of the relational model.
- [ ] The four roles (passenger, driver, admin, support) are seeded.
- [ ] The phone number is unique.
- [ ] Migrations can be applied on an empty database and rolled back.

**Technical Considerations:**

- UUID identifiers, TIMESTAMPTZ timestamps.
- Follow GOFAST-relational-model.

### US-01 – Registration with OTP

**Description:**

A visitor creates an account with name, phone number and language, confirmed by an SMS code.

**Acceptance Criteria:**

- [ ] The visitor can request a code with a valid phone number.
- [ ] A code expires after 5 minutes and the number of attempts is limited.
- [ ] The account is created only after a valid code.
- [ ] An already registered phone number is rejected with a clear error.
- [ ] Invalid or missing fields return a validation error.
- [ ] Integration tests cover the success and error cases.

**Technical Considerations:**

- Endpoints `POST /v1/auth/otp/request` and `POST /v1/auth/otp/verify`.
- In development the OTP code is written to the server log; no real SMS gateway in this sprint.
- Phone numbers stored in international format.

### US-02 – Login with OTP

**Description:**

A registered user logs in with a phone number and an SMS code.

**Acceptance Criteria:**

- [ ] A registered, active user receives access and refresh tokens after a valid code.
- [ ] An unknown or inactive account is refused without revealing sensitive information.
- [ ] A wrong or expired code is refused and attempts are limited.
- [ ] The access token is short-lived and the refresh token renews the session.
- [ ] Integration tests cover the success and error cases.

**Technical Considerations:**

- Reuse the OTP endpoints of US-01; add the token issuance and refresh.
- Token secrets come from environment variables.

### US-03 – Role-based access and profile

**Description:**

Protect routes by role and let a user view and update their profile.

**Acceptance Criteria:**

- [ ] Requests without a valid token receive 401.
- [ ] Requests with a role that lacks permission receive 403.
- [ ] A user can read and update only their own profile (name and language).
- [ ] The phone number cannot be changed through the profile endpoint.
- [ ] Invalid data returns a validation error.
- [ ] Integration tests cover 401, 403 and ownership.

**Technical Considerations:**

- Endpoints `GET /v1/users/me` and `PATCH /v1/users/me`.
- The role is read from the token and verified in the backend.

## 5. Definition of Done (DoD)

- [ ] All acceptance criteria have been satisfied.
- [ ] The implementation follows the agreed coding standards.
- [ ] Input validation and error handling are implemented.
- [ ] Relevant automated tests have been created.
- [ ] All relevant tests pass successfully.
- [ ] No critical or unresolved defects remain.
- [ ] Code has been committed and pushed to GitHub.
- [ ] A Pull Request has been created when applicable.
- [ ] Code review completed [AUTHOR INPUT: confirm whether another reviewer is available].
- [ ] Required documentation has been updated.
- [ ] Changes have been integrated into the target branch.
- [ ] The corresponding GitHub Issue has been moved to Done.
- [ ] The instructor/reviewer has accepted the completed functionality [AUTHOR INPUT].

**Additional Project-Specific Requirements:**

- [ ] The endpoint is documented (path, request, response, errors).
- [ ] No secret or `.env` file is committed.

## 6. Sprint Schedule and Work Plan

| Date / Period | Planned Activities | Responsible |
|---|---|---|
| Day 1 (Monday) | Sprint planning, issue creation, TECH-01 (stack decision) and start of TECH-02 | David |
| Day 2 (Tuesday) | Finish TECH-02, TECH-03 (migrations) | David |
| Day 3 (Wednesday) | US-01 (OTP request and verification), mid-sprint board check | David |
| Day 4 (Thursday) | US-02 (login and tokens) and its tests | David |
| Day 5 (Friday) | US-03 (role access and profile), documentation, sprint review and retrospective | David |

**Sprint Events:**

| Event | Planned Date | Participants |
|---|---|---|
| Sprint Planning | [AUTHOR INPUT: confirmed planning date] | Development team |
| Daily Scrum | [AUTHOR INPUT: frequency / schedule] | Developers |
| Sprint Review | [AUTHOR INPUT: confirmed review date] | Team and reviewer |
| Sprint Retrospective | [AUTHOR INPUT: confirmed retrospective date] | Development team |

**Note:** The schedule is a work plan. Adjustments may be made during the
sprint without losing focus on the Sprint Goal.

## 7. Risks and Mitigation Strategies

| ID | Risk Description | Impact | Probability | Mitigation Strategy |
|---|---|---|---|---|
| RISK-001 | The stack decision takes longer than planned and delays the rest. | High | Medium | Time-box TECH-01 to 2 hours and choose the stack the author masters best. |
| RISK-002 | No SMS gateway is available for real OTP delivery. | Medium | High | Use a development SMS logger behind an interface; real gateway is out of scope. |
| RISK-003 | Estimates are not proven and the workload is too high for one week. | High | Medium | Mid-sprint check on Day 3; move US-03 back to the backlog first if needed. |
| RISK-004 | Knowledge gaps with PostGIS or token handling. | Medium | Medium | Use the minimum needed in this sprint (PostGIS only enabled, not used yet). |

## 8. Dependencies and Constraints

**Dependencies:**

- Docker and Docker Compose installed on the development machine.
- TECH-01 before TECH-02, TECH-02 before TECH-03, TECH-03 before US-01, US-01 before US-02, US-02 before US-03.
- [AUTHOR INPUT: confirm priority approval or record that no Product Owner is assigned.]

**Constraints:**

- One working week (Monday to Friday).
- Proposed capacity of about 26 working hours [AUTHOR INPUT: confirm available capacity].
- Academic requirements: documentation and tests must accompany the code.
- The first version has no real SMS or mobile money integration.

## 9. Team Agreements and Working Rules

**Git and Version Control:**

- Follow the agreed Git branching strategy.
- Create a dedicated branch for each issue when applicable.
- Use descriptive and consistent commit messages.
- Submit Pull Requests for code integration.
- Require code review before merging when applicable.
- Avoid committing secrets, credentials, or environment files.

**GitHub Projects Management:**

- Keep all sprint-related issues updated.
- Assign a responsible team member to each issue.
- Update issue statuses as work progresses.
- Track progress using the agreed GitHub Projects views.
- Communicate blockers as soon as they are identified.

**Communication and Collaboration:**

- Communicate progress and technical blockers regularly.
- Ask for assistance when facing difficulties.
- Document important technical decisions.
- Coordinate changes that affect other team members.
- Inform the Scrum Master about significant impediments.

**Scope Management:**

- Do not introduce additional scope without discussion.
- Discuss new requirements with the Product Owner or reviewer.
- Evaluate the impact of proposed changes.
- Update the backlog when new requirements are identified.

## 10. Sprint Planning Summary

| Metric | Value |
|---|---|
| Sprint Number | 03 |
| Sprint Duration | Proposed: 1 week (5 working days); confirm |
| Proposed Backlog Items | 6 |
| GitHub Issue References | [AUTHOR INPUT: add/confirm issue links for each item] |
| Proposed Story Points | 18 |
| Proposed Working Hours | 26 |
| Team Members | [AUTHOR INPUT: confirm number] |
| Sprint Start Date | [AUTHOR INPUT: confirm date] |
| Sprint End Date | [AUTHOR INPUT: confirm date] |

**Sprint Commitment:**

Proposed commitment, subject to team confirmation: deliver the technology stack decision, a
reproducible development environment, the identity database migrations, and
registration, login and role-based access endpoints with automated tests. These
items form the technical base and the first working functionality of the GOFAST
core ride-hailing workflow.

## 11. Approval and Attendance

| Participant | Role | Approval / Confirmation | Date |
|---|---|---|---|
| AMANI MUSAFIRI David | Developer | [AUTHOR INPUT: confirmation status] | [AUTHOR INPUT: date] |
| [AUTHOR INPUT: reviewer name, if applicable] | Project Reviewer | [AUTHOR INPUT: confirmation status] | [AUTHOR INPUT: date] |

---

## Document Control

| Field | Description |
|---|---|
| Document Title | Sprint Planning Meeting Minutes |
| Document Code | ACT-SP-003 |
| Version | 1.0 (draft) |
| Project | GOFAST |
| Organization | PrimeTek Africa - Codecamp Academy |
| Program | Advanced Full-Stack Software Development |
| Prepared By | AMANI MUSAFIRI David |
| Last Updated | 2026-12-21 |

**End of Document**
