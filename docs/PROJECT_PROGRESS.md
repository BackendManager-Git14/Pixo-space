# PIXO Project Progress and Change Control

**Current Phase:** WP4 (Architecture Alignment & Implementation Conventions) **completed and verified**. Approved API prefix (`/api/v1`, Swagger `/docs`), safe `x-request-id` middleware, query-string-redacting `HttpExceptionFilter`, and module-relative `ConfigModule` env paths are implemented and tested. **WP5 has NOT started and is NOT authorized (pending `ARC-002` security design details and `DEC-001` uppercase-username clarification).**

**Last Updated:** 2026-12-31

---

## 1. Current Checkpoint

| Work Item  | Description                                                | Status                                                   |
| ---------- | ---------------------------------------------------------- | -------------------------------------------------------- |
| Task 01    | Workspace inspection                                       | Completed                                                |
| Task 02    | PRD requirements extraction                                | Completed                                                |
| Task 03    | System context and high-level architecture proposal        | Completed — proposal                                     |
| Task 04    | Monorepo and backend module architecture design            | Completed — proposal                                     |
| Task 05    | Monorepo initialization                                    | Completed                                                |
| Task 06    | README, database roadmap and GitHub publication            | Completed                                                |
| Task 07    | Database requirements and scope freeze                     | Completed                                                |
| Task 08    | Domain ownership and entity mapping                        | Completed                                                |
| Task 09    | Conceptual ER design                                       | Completed                                                |
| Task 10    | Logical database design                                    | Completed                                                |
| Task 11    | Physical PostgreSQL design                                 | Completed                                                |
| WP1        | Prisma 7 tooling and PostgreSQL foundation                 | Completed (`7c56ff2`)                                    |
| WP2        | Prisma 7 domain schema baseline (32 models)                | Completed (superseded by WP3)                            |
| WP3        | Finalized schema (37 models), initial migration & CI       | Completed (`d3b7e2a`, `c164ccc`)                         |
| Governance | Team development workflow & roadmap publication            | Completed (`cfe149d`, `67376d4`)                         |
| WP4        | Application architecture alignment & conventions (Stage 2) | Completed (verified local + pending commit/CI)           |
| WP5        | Authentication and session management (Stage 2)            | Not started — unauthorized (pending `ARC-002`/`DEC-001`) |
| WP6        | Email verification, password recovery and MFA (Stage 2)    | Not started                                              |
| WP7        | User profiles, privacy & account security (Stage 2)        | Not started                                              |
| WP8        | Follow, follow requests and blocking (Stage 2)             | Not started                                              |

> See [`docs/development/TEAM_DEVELOPMENT_WORKFLOW.md`](development/TEAM_DEVELOPMENT_WORKFLOW.md) for the full approved application roadmap (Stages 1–7 and Final Release Readiness) and Gates A–F. Tasks 07–11 map to the completed database design phases in [`docs/database/DATABASE_DESIGN_ROADMAP.md`](database/DATABASE_DESIGN_ROADMAP.md).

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
