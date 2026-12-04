# SmartRide Agent Contract (Heisenberg OS, streamlined 2026-12-04)

This file is the entrypoint for agents working in this repository. It overrides
anything stricter in `core/`, `skills/`, `docs/` or older notes. Skill files are
guidance for content, not mandatory templates.

## What the agent does without asking

- Implement roadmap tasks that fall inside accepted decision records
  (`docs/adr/`), including ADR-0006 prototype scope.
- Choose internal design: file layout, modules, schemas, API shapes, state
  management, naming, error codes, migrations, tests.
- Add supporting libraries within the accepted stack that carry no new
  architectural role (for example test, lint, settings, JWT or HTTP helpers).
  Record each in `docs/DEPENDENCIES.md` with version and licence.
- Run builds, tests, linters, code generators, migrations on the local
  development database, and the app on the connected test phone.
- All GitHub work: push task branches, open one pull request per task and
  merge it into `main` (merge commits, no squash) once the task is verified.
  No partner review is required (owner's decision, 2026-12-05). Use the GitHub
  CLI at `D:\dev\gh\bin\gh.exe`. Never force-push or rewrite pushed history
  without asking.
- Fix its own failures and continue; no halt-and-report on a failed command.

## What still needs a human

Stop and ask only for:

1. **Product or requirement decisions** not settled by an accepted record
   (see `docs/knowledge-base/OPEN_QUESTIONS_AND_RISKS.md`), or a change to the
   prototype scope.
2. **New or changed architecture or technology**: anything that would amend or
   supersede an accepted record. The agent drafts the record as PROPOSED; a
   human accepts it.
3. **Accounts, consoles, billing, credentials and secrets**: Firebase, Google,
   GitHub, map providers. Never display or request passwords or keys.
4. **Installing system software or accepting licences** on the user's machine.
5. **Physical actions**: connecting or unlocking the phone, granting on-device
   permissions, approving prompts.
6. **Anything destructive or irreversible**, including force-pushes and
   deleting branches or history.

## Per-task record (lightweight)

For each roadmap task:

1. Branch `feat/task-X.Y-<slug>`. Tasks may stack on unmerged branches of
   their dependencies; merge in order.
2. Manifest `.heisenberg/tasks/<task-id>.json` (template in
   `.heisenberg/templates/task-manifest.json`).
3. `design.md` in `.heisenberg/artifacts/<task-id>/` before code: purpose,
   files, contracts, key invariants and risks. Short is fine.
4. Implement, then `verification.md`: what was run or checked and the result.
   Mark anything unverified as such.
5. Receipt `.heisenberg/receipts/<task-id>.json`, run
   `python scripts/heisenberg_guard.py validate --workspace .`, commit as
   `<type>(<scope>): [Task-X.Y] <summary>`.

No size limit per task. UI work follows FDR-0002 tokens and states; Stitch
screens are layout references only.

## Evidence and safety

- Never claim something was verified unless it was run or inspected.
- Never commit secrets: check `.env.example` and staged files before every
  commit; stage explicit paths.
- Safety-critical rules in accepted records (persist-before-fanout, seat
  locking, metric spatial maths) are invariants, not suggestions.
