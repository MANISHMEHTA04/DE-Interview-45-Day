# Git Session 2 — Merge conflicts

**Status:** Completed (2026-12-01). Practice performed locally in Google Cloud Shell; practice branches were not pushed or merged into `main`.

## Hands-on scenario

- Created shared starting branch `practice/merge-conflict-base`, containing `notes/merge-conflict-practice.txt` with `vehicle_status = ORDERED`.
- Created `practice/developer-a` and changed the same line to `MANUFACTURED`.
- Created `practice/developer-b` from the common base and changed the line to `DELIVERED`.
- On developer B's branch, ran `git merge practice/developer-a`, producing an intentional content conflict.
- Inspected conflict markers (`<<<<<<< HEAD`, `=======`, `>>>>>>>`).
- Resolved the example according to the stipulated business rule: `vehicle_status = DELIVERED`.
- Staged the resolution with `git add` and committed it: `9fa524d merge: resolve vehicle status conflict`.
- Verified `git status`: clean working tree and merge history showing both parents.

## Lessons

1. Git reports conflicting edits but cannot decide which business rule is correct.
2. Resolving a conflict may mean choosing either edit or combining them; remove conflict markers before staging.
3. `git add` marks the resolved file; `git commit` completes the merge locally.
4. A successful merge is **not** proof of valid SQL or correct business logic; validate and test separately.
5. This was a local-only exercise; `main` was not altered by these practice merges.

**Assessment:** 3/3, all answers correct.

**Next:** GitLab merge requests, branch protections, CI/CD and Dataform deployment workflows.
