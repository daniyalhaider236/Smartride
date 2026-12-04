# Task-1.1 Design

- **Task:** Task-1.1. **Skill:** codebase-design 2.1.0. **Files in scope:** three, below. Condensed form; GrapeRoot impact is `UNKNOWN`.

| Change | File | Content |
|---|---|---|
| NEW | `.gitignore` | Secrets, key files, tool caches, build output, Word lock files |
| NEW | `.env.example` | Variable names only, no values |
| NEW | `README.md` | Purpose, layout, setup, workflow pointers |
| ACTION | `git init` on `main`, then branch `feat/task-1.1-init` | No commit or push without the user's request |

- **Blast radius:** no code exists, so no callers.
- **Contracts:** none. SemVer not applicable.

## Risks
| Risk | Level | Mitigation |
|---|---|---|
| Secret committed | High | Ignore rules; check before staging |
| Personal data in documents pushed to a public remote | High | Create the remote as private |
| Large binaries inflate history | Low | No file over 10 MB found |

## Rollback
Before the first commit, deleting the new `.git` folder and the three files restores the previous state. After commits exist, use `git revert`.
