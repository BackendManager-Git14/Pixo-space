# PIXO Database Design Roadmap

**Status:** Planning baseline — no Prisma schema, models, or migrations exist yet.

**Database & ORM:** PostgreSQL with Prisma ORM.

**Authoritative Requirements Source:** `PIXO_MVP_PRD_Implementation_Reference_v2.pdf` (v2.0, 29 Dec 2026).

This document preserves the mandatory sequence of database design work and prevents scope drift. **Do not generate Prisma models or migrations before Phase 5 and Phase 6 gates are approved.**

---

## 1. Database Design Principles

The PRD's conceptual data model is the starting point — it is **not** a finalized schema.

The database design must prioritize:

- Referential integrity.
- Clear entity ownership.
- Normalized data.
- Explicit relationships.
- Unique constraints.
- Proper indexes.
- Transactional consistency.
- Privacy and authorization requirements.
- Safe deletion and retention behavior.
- Testable migrations.
- Practical complexity for the team (4–5 beginner/intermediate developers).

Do **not** add entities or fields merely because they are common in other social platforms. Every addition must trace to a PRD requirement, an approved technical decision, or an explicitly documented implementation necessity.

---

## 2. PRD Conceptual Entity Inventory (§9.1)

Verify each conceptual entity against the PRD and its requirements before defining final schema structures.

### Identity

- `User`
- `Session`
- `UserPrivacySettings`

### Onboarding

- `Interest`
- `UserInterest`

### Social Graph

- `Follow`
- `FollowRequest`
- `Block`

### Communities

- `Community`
- `CommunityOwner`
- `CommunityMembership`
- `CommunityBan`
- `Category`
- `CommunityTag`

### Content

- `Post`
- `PostRevision`
- `PostDraft`
- `Comment`
- `Vote`

### Media

- `Media`
- `PostMedia`
- `MessageMedia`

### Messaging

- `Conversation`
- `ConversationParticipant`
- `Message`
- `MessageRequest`

### Notifications

- `Notification`

### Moderation

- `Report`
- `ModerationAction`
- `Appeal`

### Infrastructure

- `AuditEvent`
- `OutboxEvent`

> **Important Gap Note:** Do not assume this inventory already answers every authentication-token (email verification / password reset), MFA secret/recovery, or platform-role persistence requirement. Identify those needs from the PRD during Phase 0 and record unresolved items explicitly in [`docs/decisions/OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md).

---

## 3. Mandatory Database Design Phases

Execute these phases in **exact sequential order**. Do not skip a phase or begin a later phase before the current exit gate is approved.

### Phase 0 — Requirements and Database Scope Freeze

- **Objectives:**
  - Re-read PRD §5, §6, §9, §10, §11, and §12.
  - Review the extracted requirements baseline.
  - Map all data-related functional requirements to entities and relationships.
  - Separate MVP entities from deferred features.
  - Identify unresolved requirements that affect persistence.
  - Identify contradictions or omissions.
  - Preserve open decisions.
- **Deliverables:**
  - Requirements-to-entity traceability matrix.
  - Entity inventory.
  - Open database questions register.
  - MVP database scope statement.
- **Exit Gate:** Product Owner confirms the database scope and the unresolved questions that must be decided before schema design.

### Phase 1 — Domain Boundaries and Entity Ownership

- **Objectives:**
  - Assign every entity to one domain/module.
  - Define the authoritative owner of each entity.
  - Define which modules may read or reference another module's data.
  - Define cross-module access through public service interfaces.
  - Prevent multiple modules from independently owning the same data.
- **Deliverables:**
  - Domain ownership matrix.
  - Module-to-entity mapping.
  - Cross-module relationship rules.
  - Ownership and dependency diagram.
- **Exit Gate:** No entity has ambiguous ownership. Cross-module access is documented and reviewed.

### Phase 2 — Conceptual ER Design

- **Objectives:**
  - Translate the PRD conceptual entity inventory into a complete conceptual ER model.
  - Define relationships and cardinalities.
  - Identify optional and mandatory relationships.
  - Identify associative entities.
  - Identify lifecycle and ownership relationships.
  - Highlight unresolved relationship semantics.
- **Deliverables:**
  - Conceptual ER diagram.
  - Entity relationship catalogue.
  - Relationship/cardinality table.
  - Outstanding relationship decisions.
- **Exit Gate:** Conceptual ER model reviewed and approved.

### Phase 3 — Logical Database Design

- **Objectives:**
  - Define attributes for each entity.
  - Select suitable PostgreSQL data types.
  - Define primary keys and foreign keys.
  - Define nullability.
  - Define uniqueness rules.
  - Define default values.
  - Define enum/check-constraint candidates.
  - Define timestamps and lifecycle fields where justified.
  - Define normalization and denormalization decisions.
  - Define deletion and retention behavior.
  - Define auditability requirements.
- **Deliverables:**
  - Logical data dictionary.
  - Entity attribute specification.
  - Constraint catalogue.
  - Deletion and retention policy matrix.
  - Integrity-rule catalogue.
- **Exit Gate:** Logical model and all relevant integrity/lifecycle decisions approved.

### Phase 4 — Physical PostgreSQL Design

- **Objectives:**
  - Convert the approved logical model into PostgreSQL implementation choices.
  - Define exact indexes.
  - Evaluate composite indexes against known query patterns.
  - Define unique indexes and partial indexes where justified.
  - Define foreign-key behavior.
  - Define check constraints.
  - Identify transaction boundaries.
  - Evaluate query-critical relationships and likely N+1 risks.
  - Document database naming conventions.
- **Deliverables:**
  - Physical schema design specification.
  - Index catalogue with query justification.
  - Constraint implementation plan.
  - Transaction boundary catalogue.
  - PostgreSQL-specific design decisions.
- **Exit Gate:** Physical schema reviewed, with no unresolved critical data-integrity decisions.

### Phase 5 — Prisma Schema Design

- **Objectives:**
  - Translate the approved physical design into Prisma models.
  - Define model fields, relations, enums, and mappings.
  - Map database constraints accurately.
  - Document any constraint that Prisma cannot express directly and requires SQL migration logic.
  - Validate schema consistency.
  - Do **not** add application services or endpoints.
- **Deliverables:**
  - `prisma/schema.prisma`.
  - Schema-to-ER traceability.
  - Prisma relation and constraint review.
  - Documented custom SQL requirements, if any.
- **Exit Gate:** Prisma schema passes validation and receives review.

### Phase 6 — Migration Strategy and Initial Migrations

- **Objectives:**
  - Configure Prisma migrations.
  - Generate the initial migration from the reviewed schema.
  - Inspect generated SQL.
  - Add reviewed custom SQL for required constraints or indexes not represented by Prisma.
  - Test migration on a clean development database.
  - Test migration against representative existing data if applicable.
  - Establish a recovery and rollback approach.
- **Deliverables:**
  - Checked-in migration files.
  - Migration execution instructions.
  - SQL review record.
  - Migration test results.
  - Recovery guidance.
- **Exit Gate:** Migration succeeds reliably and is reviewed.

### Phase 7 — Seed Strategy and Database Test Foundation

- **Objectives:**
  - Define development/test seed data.
  - Separate reference data from sample data.
  - Ensure production does **not** receive development seed records.
  - Establish database integration testing.
  - Test unique, foreign-key, and check constraints.
  - Test transactional behavior.
  - Test lifecycle and access-control-related data integrity.
- **Deliverables:**
  - Seed strategy.
  - Development/test seed implementation where approved.
  - Database test fixtures.
  - Constraint and transaction test suite.
- **Exit Gate:** The database can be created, seeded in development/test, and verified through repeatable tests.

### Phase 8 — Database Readiness Review

- **Objectives:**
  - Review schema against the complete requirements matrix.
  - Review entity ownership.
  - Review indexes and constraints.
  - Review sensitive data handling.
  - Review deletion and retention.
  - Review migrations and recovery.
  - Identify unresolved performance and operational risks.
- **Deliverables:**
  - Database readiness checklist.
  - Requirements coverage report.
  - Remaining risks and open decisions.
  - Final database design handover.
- **Exit Gate:** Product Owner and technical reviewer approve the database foundation for domain implementation.

---

## 4. Database Rules That Must Be Investigated

These are explicit design concerns from PRD v2.0. Their complete implementation is **not** decided here:

1. Unique normalized usernames and email addresses.
2. Unique community membership relationships.
3. Unique follow relationships.
4. Unique block relationships.
5. Voting uniqueness by user and target.
6. A vote must target exactly one supported target type (`post` or `comment`).
7. Comment parent relationships must respect the PRD's same-post and top-level requirements.
8. One-to-one conversations must maintain exactly two active participants according to the messaging requirements.
9. Feed access must respect privacy and membership rules.
10. Notifications require indexes aligned to recipient/read/creation query patterns.
11. Conversations and messages require indexes aligned to conversation/creation query patterns.
12. Moderation reports require indexes aligned to status/creation query patterns.
13. Foreign-key and cascade behavior must not leak private content or accidentally erase important records.
14. Account deletion and content lifecycle rules must be explicitly decided.
15. Transactions must protect multi-record operations where partial completion would violate business rules.

### PRD-Suggested Index Patterns (To Validate in Phase 4)

Validate each candidate against actual query patterns before finalizing the index catalogue:

- `communityId + createdAt`
- `authorId + createdAt`
- `postId + createdAt`
- `recipientId + readAt + createdAt`
- `conversationId + createdAt`
- `report status + createdAt`
