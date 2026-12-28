# Sprint 03 Backlog – GOFAST

**Milestone:** S3 — Backend foundation and authentication  
**Period:** 2026-12-21 to 2026-12-25  
**Assignee:** AMANI MUSAFIRI David (`Dav27-tech`)  
**Board status checked:** 2026-12-22

All six issues are assigned to the milestone above. Their GitHub issue pages
are the source for full descriptions and acceptance criteria.

| Issue | Backlog item | Priority | Story Points | Estimate | Dependency | Status |
|---|---|---|---:|---:|---|---|
| [#20 – S3-01](https://github.com/Dav27-tech/Go_Fast/issues/20) | Document the confirmed backend stack in an ADR | High | 1 | 2 h | None | Closed / Done |
| [#21 – S3-02](https://github.com/Dav27-tech/Go_Fast/issues/21) | Set up the backend structure and Docker Compose environment | High | 3 | 4 h | S3-01 | Open / Todo |
| [#22 – S3-03](https://github.com/Dav27-tech/Go_Fast/issues/22) | Create identity database migrations and seed roles | High | 3 | 4 h | S3-02 | Open / Todo |
| [#23 – S3-04](https://github.com/Dav27-tech/Go_Fast/issues/23) | Implement passenger and driver account registration with OTP | High | 5 | 6 h | S3-03 | Open / Todo |
| [#24 – S3-05](https://github.com/Dav27-tech/Go_Fast/issues/24) | Implement OTP login, access tokens and refresh tokens | High | 3 | 5 h | S3-04 | Open / Todo |
| [#25 – S3-06](https://github.com/Dav27-tech/Go_Fast/issues/25) | Implement role access and own-profile endpoints | Medium | 3 | 5 h | S3-05 | Open / Todo |
| | **Total** | | **18** | **26 h** | | **1 Done, 5 Todo** |

## Backlog Notes

- The selected stack is Node.js, TypeScript and PostgreSQL. S3-01 documents
  that decision; it does not reopen stack selection.
- S3-01 / #20 is closed upstream. Issues #21–#25 remain Open / Todo pending
  their review and acceptance; local implementation and integration runtime
  verification are not the same as issue acceptance.
- PostgreSQL/PostGIS and Redis are included in the planned development
  environment.
- S3-05 explicitly excludes the earlier authentication test issue #11.
- All six issues were created on 2026-12-21. The milestone period is recorded
  as 2026-12-21 through 2026-12-25.
