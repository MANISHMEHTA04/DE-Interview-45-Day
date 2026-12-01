# Git Session 1 — Fundamentals

**Status:** Completed (2026-12-01). Hands-on work was performed in Google Cloud Shell against this repository.

## Practical completed

- Created and switched to a feature branch: `git switch -c practice/git-fundamentals`.
- Created `notes/git-practice.md` and staged it with `git add notes/git-practice.md`.
- Committed locally with `git commit -m "docs: add Git fundamentals practice"` (local commit `d0907f0`).
- Configured Git author identity and authenticated GitHub CLI for HTTPS Git operations.
- Pushed branch: `git push -u origin practice/git-fundamentals`.
- Created and merged [Pull Request #1](https://github.com/MANISHMEHTA04/DE-Interview-45-Day/pull/1) into `main`.
- Updated local `main` via `git pull --ff-only origin main`; verified the file and clean working tree.

## Key concepts

| Operation | Meaning |
|---|---|
| `git add <file>` | Stage selected changes |
| `git commit` | Record staged changes locally |
| `git push` | Upload commits to the remote repository |
| `git switch -c <branch>` | Create and switch to a feature branch |
| Pull Request | Propose changes for review and merge |
| `git pull --ff-only origin main` | Synchronize the local current branch safely when fast-forward is possible |

**Assessment:** Initial Git concepts quiz: 2/4; corrected branch creation and pull syntax through follow-up questions; final corrective answer correct. No CI/CD deployment was configured as part of this session.

## Next session

GitLab workflow, resolving merge conflicts, branch protection and CI/CD fundamentals.
