# Sprint Planning Meeting Minutes – Sprint 03

**Document Code:** ACT-SP-003  
**Project:** GOFAST – Ride-hailing platform for motorbike taxis and taxis in Goma  
**Sprint:** 03  
**Planning Date:** [AUTHOR INPUT: planning date]  
**Sprint Start Date:** 2026-12-21  
**Sprint End Date:** 2026-12-25  
**Sprint Duration:** 1 week (5 working days)  
**Scrum Master:** AMANI MUSAFIRI David  
**Product Owner:** Not identified  
**Development Team:** AMANI MUSAFIRI David [AUTHOR INPUT: add other team members, if any]  
**Repository:** https://github.com/dav27-tech/go_fast  
**GitHub Project:** https://github.com/users/Dav27-tech/projects/2

> Sprint 03 runs 2026-12-21 through 2026-12-25. The six issues below are assigned
> to AMANI MUSAFIRI David in milestone **S3 — Backend foundation and
> authentication** and are currently Open / Todo. The planning meeting date,
> available capacity and approvals still require author confirmation.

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

**Expected Outcome:**

At the end of the sprint the repository contains a documented technology stack
decision, a reproducible development environment (API, PostgreSQL with PostGIS,
Redis), database migrations for the identity tables, and authentication
endpoints (registration and login by OTP, token issuance, role-based access,
profile view and update) covered by automated integration tests.

## 2. Selected Product Backlog Items

| ID | Actual GitHub backlog item | GitHub issue | Priority | SP | Estimate | Status |
|---|---|---|---|---|---|---|
| S3-01 | Document the confirmed backend technology stack in an ADR | [#20](https://github.com/Dav27-tech/Go_Fast/issues/20) | High | 1 | 2 h | Open / Todo |
| S3-02 | Set up the backend repository structure and Docker Compose environment | [#21](https://github.com/Dav27-tech/Go_Fast/issues/21) | High | 3 | 4 h | Open / Todo |
| S3-03 | Create identity database migrations and seed the roles | [#22](https://github.com/Dav27-tech/Go_Fast/issues/22) | High | 3 | 4 h | Open / Todo |
| S3-04 | Implement passenger and driver account registration with OTP | [#23](https://github.com/Dav27-tech/Go_Fast/issues/23) | High | 5 | 6 h | Open / Todo |
| S3-05 | Implement OTP login, access tokens and refresh tokens | [#24](https://github.com/Dav27-tech/Go_Fast/issues/24) | High | 3 | 5 h | Open / Todo |
| S3-06 | Implement role-based access control and own-profile endpoints | [#25](https://github.com/Dav27-tech/Go_Fast/issues/25) | Medium | 3 | 5 h | Open / Todo |
| | **Total** | | | **18** | **26 h** | **6 Todo** |

**Story Points Summary:**

- Story Points: 18
- Selected Backlog Items: 6
- Estimated effort: 26 hours
- Sprint Capacity: [AUTHOR INPUT: confirm available capacity]

**Important Considerations:**

- The selected items, priorities, estimates and milestone match GitHub issues
  #20–#25.
- Issue #20 records Node.js, TypeScript and PostgreSQL as the confirmed stack;
  this sprint documents that decision rather than reopening it.
- The mobile app screens (W-02, W-03, W-04) are not part of this sprint on
  purpose: the backend is built and tested first.
- Sprint 02 issues #17–#19 remain Todo; they are not included in the S3
  milestone. Confirm separately whether they should carry forward.

## 3. Task Breakdown and Assignments

| ID | Task Description | Related Issue | Assignee | Estimate |
|---|---|---|---|---|
| TASK-001 | Record Node.js, TypeScript and PostgreSQL as the selected stack in the ADR | S3-01 | AMANI MUSAFIRI David | 2 h |
| TASK-002 | Create the repository structure, Dockerfile, Compose environment (API, PostgreSQL/PostGIS, Redis), `.env.example` and run instructions | S3-02 | AMANI MUSAFIRI David | 4 h |
| TASK-003 | Write migrations for roles, users and driver_profiles and seed the four roles | S3-03 | AMANI MUSAFIRI David | 3 h |
| TASK-004 | Add migration commands to development scripts and verify rollback | S3-03 | AMANI MUSAFIRI David | 1 h |
| TASK-005 | Implement the OTP request endpoint (generation, expiry, attempt limit, development SMS logger) | S3-04 | AMANI MUSAFIRI David | 3 h |
| TASK-006 | Implement OTP verification and account creation with validation, unique phone number and integration tests | S3-04 | AMANI MUSAFIRI David | 3 h |
| TASK-007 | Implement login (OTP request and verification) with access and refresh tokens | S3-05 | AMANI MUSAFIRI David | 3 h |
| TASK-008 | Write integration tests for login error cases (unknown/inactive account, wrong/expired code, attempt limit) | S3-05 | AMANI MUSAFIRI David | 2 h |
| TASK-009 | Implement authentication and role middleware with 401 and 403 responses | S3-06 | AMANI MUSAFIRI David | 3 h |
| TASK-010 | Implement GET and PATCH `/v1/users/me` with ownership checks and tests | S3-06 | AMANI MUSAFIRI David | 2 h |
| | **Total Estimated Effort** | | | **26 h** |

**Task Breakdown Guidelines:**

- Tasks contribute to completing a selected backlog item.
- Each task has a clear and actionable description.
- Dependencies: S3-01 before S3-02; S3-02 before S3-03; S3-03 before S3-04;
  S3-04 before S3-05; S3-05 before S3-06.

**Note:** Story Points measure relative effort, complexity and uncertainty,
while hours estimate working time.

## 4. Acceptance Criteria

### S3-01 – Confirmed backend technology stack ADR

**Description:**

Document the already confirmed backend stack and the reasons for the decision.

**Acceptance Criteria:**

- [ ] The ADR identifies Node.js, TypeScript and PostgreSQL as the selected technologies.
- [ ] The reasons for selecting the stack are documented.
- [ ] The decision is saved in the repository documentation.
- [ ] Relevant architecture documentation is updated where necessary.

**Technical Considerations:**

- PostgreSQL uses UUID identifiers.
- PostGIS is enabled in the Docker-based database environment.
- Redis is included in the environment plan.

### S3-02 – Repository structure and development environment

**Description:**

Create a reproducible development environment.

**Acceptance Criteria:**

- [ ] The repository has a documented folder structure.
- [ ] One command starts the API, PostgreSQL with PostGIS and Redis.
- [ ] Redis is included in the Compose environment as specified by the architecture.
- [ ] `.env.example` lists every required variable and no secret is committed.
- [ ] The README explains how to run the project.
- [ ] A health endpoint responds when the environment is running.

**Technical Considerations:**

- Docker and Docker Compose.
- Environment variables for the database, Redis and token secrets.

### S3-03 – Identity database migrations

**Description:**

Create the tables needed by authentication from the relational model.

**Acceptance Criteria:**

- [ ] Migrations create `roles`, `users` and `driver_profiles` with the keys and constraints of the relational model.
- [ ] The four roles (passenger, driver, admin, support) are seeded.
- [ ] UUID identifiers are used.
- [ ] The phone number is unique.
- [ ] Migrations can be applied on an empty database and rolled back.

**Technical Considerations:**

- UUID identifiers and TIMESTAMPTZ timestamps.
- Follow GOFAST-relational-model.

### S3-04 – Registration with OTP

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

### S3-05 – Login with OTP

**Description:**

A registered user logs in with a phone number and an SMS code.

**Acceptance Criteria:**

- [ ] A registered, active user receives access and refresh tokens after a valid code.
- [ ] An unknown or inactive account is refused without revealing sensitive information.
- [ ] A wrong or expired code is refused and attempts are limited.
- [ ] The access token is short-lived and the refresh token renews the session.
- [ ] Integration tests cover the success and error cases.

**Technical Considerations:**

- Reuse the OTP endpoints of S3-04; add the token issuance and refresh.
- Token secrets come from environment variables.
- The issue body explicitly excludes the earlier authentication test issue #11.

### S3-06 – Role-based access and profile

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
| 2026-12-21 (Monday) | Sprint planning, S3-01 and start of S3-02 | AMANI MUSAFIRI David |
| 2026-12-22 (Tuesday) | Finish S3-02, start S3-03 migrations | AMANI MUSAFIRI David |
| 2026-12-23 (Wednesday) | Finish S3-03, start S3-04 registration | AMANI MUSAFIRI David |
| 2026-12-24 (Thursday) | S3-04, S3-05 login and integration tests | AMANI MUSAFIRI David |
| 2026-12-25 (Friday) | S3-06 role access/profile, documentation and sprint close | AMANI MUSAFIRI David |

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
| RISK-001 | The ADR for the confirmed stack is delayed and blocks environment setup. | High | Medium | Complete S3-01 before starting S3-02. |
| RISK-002 | No SMS gateway is available for real OTP delivery. | Medium | High | Use a development SMS logger behind an interface; real gateway is out of scope. |
| RISK-003 | The 26-hour estimate exceeds the available capacity. | High | Medium | Confirm capacity before the sprint; reassess S3-06 first if overloaded. |
| RISK-004 | Knowledge gaps with PostGIS or token handling. | Medium | Medium | Use the minimum needed in this sprint (PostGIS only enabled, not used yet). |

## 8. Dependencies and Constraints

**Dependencies:**

- Docker and Docker Compose installed on the development machine.
- S3-01 before S3-02, S3-02 before S3-03, S3-03 before S3-04, S3-04 before S3-05, and S3-05 before S3-06.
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
| Sprint Duration | 1 week (5 working days) |
| Selected Backlog Items | 6 |
| GitHub Issues | #20–#25 |
| Total Story Points | 18 |
| Estimated Working Hours | 26 |
| Team Members | 1 assignee recorded |
| Sprint Start Date | 2026-12-21 |
| Sprint End Date | 2026-12-25 |

**Sprint Commitment:**

The sprint commitment is to document the confirmed technology stack, deliver a
reproducible development environment, create the identity database migrations, and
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
