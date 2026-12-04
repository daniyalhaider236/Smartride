# Task-1.1 Understanding: Repository Foundation

- **Task:** Task-1.1. **Skill:** concept-to-code-bridge 2.1.0. **Files in scope:** `.gitignore`, `.env.example`, `README.md`.
- **Format note:** condensed for a three-file setup task. It does not contain the skill's full ten sections, live web research or GrapeRoot traces (`UNKNOWN`, not required).

## Mental model
Git is a ledger of the project. `.gitignore` is the doorkeeper deciding what may be written into it. The analogy breaks in one way: once a secret is committed and shared, striking it out of the ledger does not undo the exposure.

## Why
Feature branches, review and rollback all depend on a repository. Without it no later task can follow the workflow. Without ignore rules, keys, tool caches and Word lock files would be committed.

## Evidence
- VERIFIED: no `.git`, `.gitignore`, `.env.example` or root `README.md` existed.
- VERIFIED: `config/workflow.json` sets team mode, branch prefix `feat/task-`.
- VERIFIED: server variables are listed in `config/project-profile.json` section 8.
- INFERRED: the proposal `.docx` holds student contact details, so any remote should be private.

## Flow
```mermaid
graph LR
  F[Working folder] --> I{.gitignore}
  I -->|ignored| L[Stays local]
  I -->|allowed| S[Staged file by file] --> C[Commit on task branch] --> R[Private remote and pull request]
```

## Approval
The user asked for the listed setup blockers, including the repository, to be fixed. No separate design review took place.
