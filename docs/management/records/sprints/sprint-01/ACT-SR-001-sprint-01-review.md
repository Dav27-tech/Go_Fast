# Sprint Review Meeting Minutes – Sprint 01

**Document Code:** ACT-SR-001  
**Project:** GOFAST – Ride-hailing platform for motorbike taxis and taxis in Goma  
**Sprint:** 01  
**Review Date:** Not recorded  
**Sprint Start Date:** Not recorded  
**Sprint End Date:** Not recorded  
**Scrum Master:** AMANI MUSAFIRI David  
**Product Owner:** Not identified  
**Repository:** https://github.com/dav27-tech/go_fast  
**GitHub Project:** https://github.com/users/Dav27-tech/projects/2

> This review record uses the actual Sprint 01 GitHub backlog. GitHub shows
> issue activity from 2026-11-19 through 2026-11-30; formal sprint boundaries
> and the review meeting date are not recorded.

---

## 1. Participants

| Name | Role | Attendance |
|---|---|---|
| AMANI MUSAFIRI David | Developer and Scrum Master | Not recorded |
| Cristian Camilo Cortes Ortiz | Project Reviewer (Instructor; written feedback) | Attendance not recorded |

**Additional Stakeholders:**

None verified.

## 2. Sprint Goal Evaluation

**Original Sprint Goal:**

Deliver the GOFAST project definition and the design artifacts tracked in
Sprint 01: use-case, robustness, wireframe, state, activity, sequence,
component and database diagrams.

**General Outcome:**

Achieved. All nine Sprint 01 issues are closed as completed. They cover the
project definition and the listed design and modelling artifacts.

**Sprint Performance Summary:**

- Planned Story Points: 9
- Completed Story Points: 9
- Incomplete Story Points: 0
- Number of Planned Backlog Items: 9
- Number of Completed Backlog Items: 9

**Sprint Goal Achievement:**

The increment of this sprint is documentation. No code is part of this sprint.

## 3. Sprint Backlog Review

| ID | Actual GitHub backlog item | GitHub status | Planned SP | Completed SP |
|---|---|---|---|---|
| [#1](https://github.com/Dav27-tech/Go_Fast/issues/1) | Project definition document | Closed (completed) | Not recorded | Not recorded |
| [#2](https://github.com/Dav27-tech/Go_Fast/issues/2) | Use cases diagrams | Closed (completed) | Not recorded | Not recorded |
| [#3](https://github.com/Dav27-tech/Go_Fast/issues/3) | Project robustness diagrams | Closed (completed) | Not recorded | Not recorded |
| [#4](https://github.com/Dav27-tech/Go_Fast/issues/4) | Project Wireframes | Closed (completed) | Not recorded | Not recorded |
| [#5](https://github.com/Dav27-tech/Go_Fast/issues/5) | State diagrams | Closed (completed) | Not recorded | Not recorded |
| [#6](https://github.com/Dav27-tech/Go_Fast/issues/6) | Activities diagrams | Closed (completed) | Not recorded | Not recorded |
| [#7](https://github.com/Dav27-tech/Go_Fast/issues/7) | Sequence diagrams | Closed (completed) | Not recorded | Not recorded |
| [#8](https://github.com/Dav27-tech/Go_Fast/issues/8) | Components diagram | Closed (completed) | Not recorded | Not recorded |
| [#9](https://github.com/Dav27-tech/Go_Fast/issues/9) | Database diagram | Closed (completed) | Not recorded | Not recorded |
| | **Total** | **9 completed** | **9** | **9** |

**Status Definitions:**

- **Done:** The item satisfies its acceptance criteria and
  the Definition of Done.
- **In Progress:** Implementation has started, but the item
  does not satisfy all completion requirements.
- **Not Started:** Implementation has not started.
- **Blocked:** Work cannot continue due to an identified
  impediment or dependency.

**Important Considerations:**

- Only completed backlog items count as completed Story Points.
- Partially implemented items are not presented as completed increments.
- Incomplete items return to the Product Backlog for prioritization.
- The status of each item must match the status of its GitHub issue.

## 4. Product Increment Demonstration

| ID | Increment / Functionality | Description | Evidence |
|---|---|---|---|
| INC-001 | Project definition document | Project definition for GOFAST. | [GO_FAST-Project-definition.pdf](../../../../project_definition/GO_FAST-Project-definition.pdf) |
| INC-002 | Use cases diagrams | Use-case diagrams. | [Use case diagrams](../../../../ressources/use-cases-diagrams/) |
| INC-003 | Project robustness diagrams | Robustness diagrams. | [Robustness diagrams](../../../../ressources/robustness-diagrams/) |
| INC-004 | Project Wireframes | Project wireframes. | [Wireframes](../../../../ressources/wireframes/) |
| INC-005 | State diagrams | State diagrams. | [State diagrams](../../../../ressources/state-diagrams/) |
| INC-006 | Activities diagrams | Activity diagrams. | [Activity diagrams](../../../../ressources/activities-diagrams/) |
| INC-007 | Sequence diagrams | Sequence diagrams. | [Sequence diagrams](../../../../ressources/sequences-diagrams/) |
| INC-008 | Components diagram | Component diagram. | [COMPONENTS-DIAGRAM-GOFAST.png](../../../../ressources/components-diagram/COMPONENTS-DIAGRAM-GOFAST.png) |
| INC-009 | Database diagram | Relational database model. | [GOFAST-relational-model.png](../../../../ressources/database-diagram/GOFAST-relational-model.png) |

**Demonstration Environment:**

- Application URL: Not applicable (documentation)
- API Documentation: Not available
- Repository: https://github.com/dav27-tech/go_fast
- Deployment Environment: Not applicable (documentation sprint)
- Demonstration Date: Not recorded

**Demonstration Notes:**

The available record documents a written review and the resulting revisions;
a meeting demonstration was not recorded.

**Technical Evidence:**

- Pull Request links: Not recorded
- Screenshots or recordings: Not recorded
- Automated test results: Not applicable
- Deployment or integration evidence: None
- Relevant technical documentation: the deliverables listed in INC-001 to INC-009

## 5. Acceptance Criteria Validation

| Backlog Item | Acceptance Criteria | Result | Observations |
|---|---|---|---|
| GitHub issues #1–#9 | See the linked live issues and the issue register | Completed | All nine are closed with the completed reason; individual point allocation is not recorded. |

**Product Owner Feedback:**

No Product Owner was identified. The reviewer feedback is recorded in section 6.

**Note:** An item that does not meet the Definition of Done cannot be
considered a completed product increment.

## 6. Product Owner and Stakeholder Feedback

Written feedback was received from Cristian Camilo Cortes Ortiz on the GOFAST
project definition.

**Positive Feedback:**

- The problem definition, business model, identification of actors, database
  entities, technical architecture and user stories were well done.
- The project reflects the real conditions of the transportation sector in Goma.
- The level of detail of the documentation was appreciated.

**Observations and Recommendations:**

- The scope of the MVP was too large (real-time GPS tracking, driver matching,
  mobile money, digital wallets, currency conversion, offline synchronisation,
  SOS alerts, driver verification).
- Priorities had to be consistent across the whole document (mobile money was
  presented as MVP and as a future release at the same time).
- Business rules for pricing, commissions, cancellations and driver matching
  had to be clarified.
- Security and operational responsibilities (authentication, authorization,
  data protection, access control) needed attention. An SOS button alone does
  not guarantee emergency assistance: who receives the alert and what happens
  afterwards must be defined.

**New Requirements and Feature Requests:**

- Focus the first version on the core ride-hailing workflow: registration of
  passengers and drivers, driver and vehicle registration with administrator
  approval, trip request with pickup and destination, basic fare estimation,
  driver availability and trip acceptance, trip status management, basic trip
  history.
- Replace real payment integrations with a simulated in-app wallet.
- Keep the map showing nearby vehicles.

**Priority Assessment:**

The first deliverable must be smaller, realistic and fully functional. The
long-term vision is kept, but the core ride-hailing workflow comes first.

## 7. Pending Items and Unfinished Work

| ID | Pending Item | Reason | Proposed Action |
|---|---|---|---|
| PEND-001 | Confirm the technology stack (marked as to be confirmed against the team's skills) | Decision still open | Technical decision (ADR) in Sprint 03 |
| PEND-002 | Confirm the assumed business-rule values (commission, radius, expiry, cancellation threshold, rounding) | Marked as assumptions | Reassess priority |
| PEND-003 | Review the pilot targets (100 drivers, 2,000 trips), which may be too high for a capstone | Identified in the risks | Reassess priority |
| PEND-004 | Define who receives an SOS alert and what happens afterwards, before the SOS button is built | Feature deferred | Keep in the backlog (Could) |

**Pending Work Guidelines:**

- Incomplete items do not automatically carry over to the next sprint.
- Relevant GitHub issues must be updated to reflect their real status.
- Dependencies and blockers must be documented.

## 8. Product Backlog Updates

No additional issue IDs for the reviewer-driven backlog changes were identified
in the retrieved project records. The nine actual Sprint 01 issues are listed
in section 3.

**Note:** Sprint Review feedback may change the Product Backlog. However, it
does not automatically authorize changes to an ongoing sprint.

## 9. Agreements and Decisions

| ID | Agreement / Decision | Responsible | Expected Date |
|---|---|---|---|
| DEC-001 | Simulate the in-app payment and the driver wallet in the MVP | AMANI MUSAFIRI David | Not recorded |
| DEC-002 | Keep the map showing nearby vehicles in the MVP | AMANI MUSAFIRI David | Not recorded |
| DEC-003 | Defer real mobile money, live tracking, SOS and offline synchronisation | AMANI MUSAFIRI David | Not recorded |

**General Agreements:**

- Pending backlog items: reassess their priority before the next sprint.
- New requirements: the MVP is limited to the core ride-hailing workflow.
- Technical improvements: confirm the technology stack before coding.
- Upcoming releases: none planned yet.
- Next sprint goal: not recorded in this review.

## 10. Release and Delivery Assessment

**Release Status:** Not applicable; this was a documentation-only sprint.

**Release Notes:**

No software release in this sprint. The increment is documentation.

**Deployment Information:**

- Deployment Environment: None
- Deployment URL: Not available
- Release Date: Not applicable
- Related Pull Requests: None recorded
- Known Issues: Not applicable

**Release Decisions:**

Formal acceptance was not recorded.

## 11. Sprint Review Summary

**Delivered Value:**

The GOFAST project definition and eight design and modelling deliverables
tracked as Sprint 01 issues.

**Main Achievements:**

1. Project definition document completed.
2. Use-case, robustness, wireframe, state, activity and sequence diagrams completed.
3. Component and database diagrams completed.

**Outstanding Items:**

1. Technology stack and assumed business-rule values still to be confirmed.
2. Pilot targets to be reviewed.

**Priority for the Next Sprint:**

Not recorded in this Sprint 01 review.

**Product Owner Final Assessment:**

No separate final assessment was recorded beyond the written feedback summarized above.

---

## 12. Approval and Attendance Confirmation

| Participant | Role | Approval / Confirmation | Date |
|---|---|---|---|
| AMANI MUSAFIRI David | Developer | Not recorded | Not recorded |
| Cristian Camilo Cortes Ortiz | Project Reviewer | Written feedback recorded; formal approval not recorded | Not recorded |

---

## Document Control

| Field | Description |
|---|---|
| Document Title | Sprint Review Meeting Minutes |
| Document Code | ACT-SR-001 |
| Version | 1.0 (draft, retroactive) |
| Project | GOFAST |
| Organization | PrimeTek Africa - Codecamp Academy |
| Program | Advanced Full-Stack Software Development |
| Prepared By | AMANI MUSAFIRI David |
| Last Updated | 2026-12-21 |

**End of Document**
