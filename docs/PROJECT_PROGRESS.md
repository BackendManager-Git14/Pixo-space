# PIXO Project Progress and Change Control

**Current Phase:** Foundation / architecture and database design planning.

**Last Updated:** 2026-12-29

---

## 1. Current Checkpoint

| Task    | Description                                         | Status               |
| ------- | --------------------------------------------------- | -------------------- |
| Task 01 | Workspace inspection                                | Completed            |
| Task 02 | PRD requirements extraction                         | Completed            |
| Task 03 | System context and high-level architecture proposal | Completed — proposal |
| Task 04 | Monorepo and backend module architecture design     | Completed — proposal |
| Task 05 | Monorepo initialization                             | Completed            |
| Task 06 | README, database roadmap and GitHub publication     | In progress          |
| Task 07 | Database requirements and scope freeze              | Not started          |
| Task 08 | Domain ownership and entity mapping                 | Not started          |
| Task 09 | Conceptual ER design                                | Not started          |
| Task 10 | Logical database design                             | Not started          |
| Task 11 | Physical PostgreSQL design                          | Not started          |
| Task 12 | Prisma schema design                                | Not started          |
| Task 13 | Migration strategy and initial migrations           | Not started          |
| Task 14 | Seed strategy and database tests                    | Not started          |
| Task 15 | Database readiness review                           | Not started          |

> These are project planning labels, not proof that future work has started. Tasks 07–15 map to Phases 0–8 in [`docs/database/DATABASE_DESIGN_ROADMAP.md`](database/DATABASE_DESIGN_ROADMAP.md).

---

## 2. Mandatory Change-Control Rules

The project must follow the roadmap sequentially:

- Do **not** skip a phase.
- Do **not** start a later phase before the current phase's exit gate is satisfied.
- Do **not** add new implementation tasks in the middle of a phase without approval.
- Do **not** introduce new features or entities without requirement traceability.
- Do **not** silently expand MVP scope.
- Do **not** change stack choices.
- Do **not** treat proposed architecture as approved architecture.
- Do **not** implement open product decisions by guessing.
- Record newly discovered issues in [`docs/decisions/OPEN_DECISIONS.md`](decisions/OPEN_DECISIONS.md).
- If an issue blocks progress, explain it and request a decision rather than creating an unapproved workaround.
- At the end of each phase, report completed deliverables, test/review evidence, unresolved decisions, and the proposed next phase.
- The Product Owner must approve the exit gate before moving to the next phase.

The roadmap may be revised only through an explicit review and approval. Do not repeatedly change the plan during routine implementation.
