# Task-1.1 CS Concepts

- **Task:** Task-1.1. **Skill:** cs-domain-learning 2.1.0. **Files in scope:** `.gitignore`, `.env.example`, `README.md`. Condensed form.

| Concept | First principle | Invariant here |
|---|---|---|
| Content-addressed storage | Git names each object by a hash of its content | History cannot change silently |
| Commit graph | Commits point to parents, forming a directed acyclic graph | One task, one branch, one logical commit |
| Index | A staging snapshot between working files and history | Stage only declared files |
| Ignore matching | Patterns apply to untracked paths; later rules can re-include | `.env*` ignored, `.env.example` re-included |
| Secret hygiene | Distributed copies cannot be recalled | Secrets never enter the index; rotate if they do |

**Complexity:** status is roughly linear in tracked and unignored files, so ignoring caches and build folders keeps it fast.

**Failure scenarios:** a key committed before an ignore rule exists stays in history; an ignore rule that is too broad silently drops a needed file, so verification checks both directions.
