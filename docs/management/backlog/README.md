# Backlog follow-up for untracked files

This inventory reflects the local checkout on `issue-29-mobile-app-setup`.
Untracked status is branch-relative: frontend files committed on their own
issue branches may still appear untracked on this branch.

## Untracked files and existing coverage

| Untracked path | Backlog coverage or disposition |
| --- | --- |
| `.vscode/launch.json` | Related to Flutter setup and run configuration in [issue #29](https://github.com/Dav27-tech/Go_Fast/issues/29). Use that issue unless editor-specific setup needs its own branch. |
| `backend/tests/app.test.ts` | The application/request coverage belongs with [issue #28](https://github.com/Dav27-tech/Go_Fast/issues/28). |
| `backend/tests/database/identity-schema.test.ts` | Database integration setup, migrations, and cleanup belong with [issue #28](https://github.com/Dav27-tech/Go_Fast/issues/28). |
| `backend/tests/integration/profile.test.ts` | Authenticated profile endpoint coverage belongs with [issue #25](https://github.com/Dav27-tech/Go_Fast/issues/25). |
| `frontend_admin/gofast_admin/dist/` | Generated Vite build output; do not track it or create a backlog for it. It is ignored by the admin app's `.gitignore` on [issue #36](https://github.com/Dav27-tech/Go_Fast/issues/36) and is untracked here only because that branch's ignore file is not present on this branch. |

## Optional new backlog draft

Create this only if `.vscode/launch.json` should be tracked separately from
the existing Flutter setup issue.

### Add a shared VS Code Flutter launch configuration

**Description:** Provide a repository-level VS Code launch configuration for
running the Flutter app in the documented development environment.

**Scope:**
- Keep the configuration compatible with the mobile app's existing
  environment-based API and map settings.
- Avoid local machine paths and secrets.
- Document any required emulator, browser, or backend prerequisites.

**Acceptance criteria:**
- A contributor can launch the Flutter app from the repository workspace using
  the documented VS Code configuration.
- The launch configuration uses development values only and contains no
  credentials.
- The documented launch target and commands match the supported Flutter setup.

## Summary

The backend test files are already covered by issues #25 and #28. The Flutter
launch file can be included in #29 or tracked separately using the draft above.
The admin `dist/` output should remain ignored, not moved into a backlog.
