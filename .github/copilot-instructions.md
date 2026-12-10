## 1. Change Tracking and Development Documentation

- Review the existing Git status before making any changes.
- Never overwrite, discard, or modify unrelated user changes.
- Keep each development phase focused and isolated.
- Identify all files that will be created, modified, or deleted before implementation.
- Maintain `docs/DEVELOPMENT_LOG.md` after each completed development phase.
- Update `docs/CHANGELOG.md` whenever a meaningful feature, bug fix, or architectural change is completed.
- Update `docs/ARCHITECTURE.md` whenever the application architecture, data flow, or major design decisions change.
- Do not create duplicate documentation entries.
- Preserve existing documentation history. Never replace previous records with only the latest changes.

### Development Log Requirements

For every completed development phase, record:

- Phase number and development date.
- Development objectives.
- Summary of implemented changes.
- Files created, modified, or deleted.
- Important technical decisions.
- Tests and validation commands executed.
- Actual test and analyzer results.
- Known issues and unfinished work.
- Git commit hash, if a commit was actually created.

Do not invent test results, commit hashes, or completed work.

## 2. Git Safety

- Never run destructive Git commands without explicit approval.
- Never discard, reset, or overwrite existing changes.
- Do not automatically create commits.
- Ask for approval before committing changes.
- Keep changes small enough to review and revert independently.
- Never amend, rebase, or force-push without explicit approval.

## 3. Implementation Workflow

For each development phase:

1. Inspect existing code, dependencies, and Git status.
2. Propose the exact files to create, modify, or delete.
3. Explain the planned implementation.
4. Wait for approval before implementation.
5. Implement only the approved scope.
6. Run formatting, relevant tests, and analyzer checks.
7. Review the Git diff and check for unintended changes.
8. Update the relevant development documentation.
9. Summarize completed changes, test results, and remaining issues.
10. Wait for approval before starting the next phase.

A phase is not considered complete until its implementation, validation, review, and required documentation updates are finished.

## 4. Code Quality

- Do not globally disable analyzer rules.
- Do not introduce unnecessary dependencies.
- Preserve existing business logic unless explicitly approved.
- Prefer incremental refactoring over large-scale rewrites.
- Follow existing project conventions and architecture.
- Avoid unrelated modifications.

## Communication Language

- Use Traditional Chinese (繁體中文) for all explanations, analysis reports, progress updates, and responses to the user.
- Write code, variable names, class names, function names, and technical identifiers in English.
- Write prompts, technical specifications, and code-related instructions in English when appropriate.
- Keep original English error messages, API names, and technical terms when they are useful for debugging.
- Use English for Git commit messages.
- Do not switch to English for explanations unless the user explicitly requests it.