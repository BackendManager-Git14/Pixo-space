# PIXO Database Schema Reference (WP3 Finalized Baseline)

**Schema Path:** `apps/api/prisma/schema.prisma`

**Initial Migration:** `apps/api/prisma/migrations/20261231072000_init/migration.sql`

**Prisma Version:** `7.10.1` (`prisma-client` ESM generator, `@prisma/adapter-pg`, PostgreSQL `18`)

**Status:** Reconciled with all approved WP3 database decisions (`37` models, `8` approved enums). Initial migration deployed and integration suite verified (`14/14` passing) against live local PostgreSQL `18.6` (`pixo_test` during initial verification, subsequently renamed in-place to `pixo_test_krishna`).

See [`MIGRATION_WORKFLOW.md`](MIGRATION_WORKFLOW.md) for developer setup, safe testing guards, migration collaboration rules, and CI details.

---

## 1. Model Inventory & Domain Ownership (37 Models)

| Domain / Owner            | Model                     | Table (`@@map`)             | Origin | Purpose                                                                             |
| ------------------------- | ------------------------- | --------------------------- | ------ | ----------------------------------------------------------------------------------- |
| **UsersModule**           | `User`                    | `users`                     | WP2+   | Account identity, credentials (nullable only when erased), profile, 30-day deletion |
| **UsersModule**           | `PlatformRoleAssignment`  | `platform_role_assignments` | WP3    | Platform roles (`PIXO_OWNER`, `PIXO_ADMIN`, `PLATFORM_MODERATOR`) with history      |
| **AuthModule**            | `Session`                 | `sessions`                  | WP2+   | Opaque hashed sessions (`7d` idle / `30d` absolute), rotation link, revocation      |
| **AuthModule**            | `EmailVerificationToken`  | `email_verification_tokens` | WP3    | Single-use SHA-256 hashed email verification token (`24h` expiry in app)            |
| **AuthModule**            | `PasswordResetToken`      | `password_reset_tokens`     | WP3    | Single-use SHA-256 hashed password reset token (`30m` expiry in app)                |
| **AuthModule**            | `MfaFactor`               | `mfa_factors`               | WP3    | TOTP authenticator factor (encrypted secret + key version; never plaintext/hash)    |
| **AuthModule**            | `MfaRecoveryCode`         | `mfa_recovery_codes`        | WP3    | Single-use hashed MFA recovery codes linked via composite `(factor, user)` FK       |
| **UsersModule**           | `UserPrivacySettings`     | `user_privacy_settings`     | WP2    | 1:1 profile/message/online privacy preferences                                      |
| **UsersModule**           | `Interest`                | `interests`                 | WP2    | Platform interest taxonomy                                                          |
| **UsersModule**           | `UserInterest`            | `user_interests`            | WP2    | User ↔ Interest association                                                         |
| **SocialGraphModule**     | `Follow`                  | `follows`                   | WP2    | Directional follower → followed relationship (no self-follow)                       |
| **SocialGraphModule**     | `FollowRequest`           | `follow_requests`           | WP2    | Pending/historical private-account follow requests (no self-request)                |
| **SocialGraphModule**     | `Block`                   | `blocks`                    | WP2    | Directional blocker → blocked restriction (no self-block)                           |
| **CommunitiesModule**     | `Category`                | `categories`                | WP2    | Platform-managed global community categories                                        |
| **CommunitiesModule**     | `Community`               | `communities`               | WP2    | Public/private community metadata with one required primary category                |
| **CommunitiesModule**     | `CommunityOwner`          | `community_owners`          | WP2    | Community owner / co-owner assignments (separate from membership)                   |
| **CommunitiesModule**     | `CommunityMembership`     | `community_memberships`     | WP2+   | Membership lifecycle (`PENDING`/`ACTIVE`/`REJECTED`/`LEFT`/`REMOVED`) & history     |
| **CommunitiesModule**     | `CommunityBan`            | `community_bans`            | WP2    | Community-scoped bans & optional reversal metadata                                  |
| **CommunitiesModule**     | `CommunityTag`            | `community_tags`            | WP2    | Owner-managed community tags                                                        |
| **PostsModule**           | `Post`                    | `posts`                     | WP2    | Personal (`communityId = NULL`) or community post (`GAP-02`)                        |
| **PostsModule**           | `PostRevision`            | `post_revisions`            | WP2    | Private prior post snapshots for authorized platform review                         |
| **PostsModule**           | `PostDraft`               | `post_drafts`               | WP2    | Private author auto-saved drafts                                                    |
| **CommentsModule**        | `Comment`                 | `comments`                  | WP2    | Top-level comments & direct 1-level replies (same-post composite FK + trigger)      |
| **VotesModule**           | `Vote`                    | `votes`                     | WP2    | Upvote/downvote on exactly one Post XOR Comment (no counter columns on content)     |
| **MediaModule**           | `Media`                   | `media`                     | WP2    | Image asset metadata & processing state (no binary blobs in Postgres)               |
| **PostsModule**           | `PostMedia`               | `post_media`                | WP2    | Post ↔ Media ordered attachment link                                                |
| **MessagingModule**       | `MessageMedia`            | `message_media`             | WP2    | Message ↔ Media ordered attachment link                                             |
| **MessagingModule**       | `Conversation`            | `conversations`             | WP2+   | Canonical 1:1 conversation (`participantLowId < participantHighId`)                 |
| **MessagingModule**       | `ConversationParticipant` | `conversation_participants` | WP2    | Exact two participants matching the canonical conversation pair                     |
| **MessagingModule**       | `Message`                 | `messages`                  | WP2    | 1:1 chat message content, delivery/read/edit/delete timestamps                      |
| **MessagingModule**       | `MessageRequest`          | `message_requests`          | WP2    | Non-follower contact requests (no self-request)                                     |
| **NotificationsModule**   | `Notification`            | `notifications`             | WP2    | Recipient-scoped in-app notifications                                               |
| **ModerationModule**      | `Report`                  | `reports`                   | WP2    | Reports against polymorphic targets (validated by owning app service)               |
| **ModerationModule**      | `ModerationAction`        | `moderation_actions`        | WP2    | Review decisions & policy references                                                |
| **ModerationModule**      | `Appeal`                  | `appeals`                   | WP2    | Appeals for community bans or platform enforcement                                  |
| **Shared `AuditService`** | `AuditEvent`              | `audit_events`              | WP2    | Append-only immutable audit records (no `updatedAt`, UPDATE/DELETE trigger)         |
| **Shared Outbox Infra**   | `OutboxEvent`             | `outbox_events`             | WP2    | Durable post-commit domain events written transactionally                           |

`FeedModule`, `SearchModule`, `AdminModule`, and `LifecycleModule` own no core entities. No `MembershipsModule` exists.

---

## 2. Enums Policy

### Implemented Prisma Enums (8 Approved Enums)

- `PlatformRole` (`platform_role`): `PIXO_OWNER`, `PIXO_ADMIN`, `PLATFORM_MODERATOR` (`GAP-01`)
- `MfaFactorType` (`mfa_factor_type`): `TOTP` (`DEC-003` / `ARC-002`)
- `ProfileVisibility` (`profile_visibility`): `PUBLIC`, `PRIVATE` (PRD §5.2)
- `MessagePermission` (`message_permission`): `EVERYONE`, `FOLLOWERS_ONLY`, `NOBODY` (PRD §5.8)
- `CommunityVisibility` (`community_visibility`): `PUBLIC`, `PRIVATE` (PRD §5.3)
- `CommunityMembershipStatus` (`community_membership_status`): `PENDING`, `ACTIVE`, `REJECTED`, `LEFT`, `REMOVED` (`DEC-007`)
- `VoteType` (`vote_type`): `UPVOTE`, `DOWNVOTE` (PRD §5.5)
- `MediaProcessingStatus` (`media_processing_status`): `PENDING`, `PROCESSING`, `READY`, `FAILED`, `QUARANTINED` (PRD §13.2)

### Intentionally Neutral `String` Fields (Unresolved Taxonomies)

`User.status`, `FollowRequest.status`, `Community.status`, `Community.publishingMode`, `Post.status`, `Comment.status`, `Media.mimeType`, `Message.status`, `MessageRequest.status`, `Notification.eventType`, `Notification.targetType`, `Report.status`, `Report.targetType`, `ModerationAction.actionType`, `ModerationAction.targetType`, `Appeal.status`, `OutboxEvent.status`, and `Session.revokedReason`.

---

## 3. Custom PostgreSQL 18 Integrity Constraints & Triggers (Implemented in Initial Migration)

All items below are **implemented** in `apps/api/prisma/migrations/20261231072000_init/migration.sql`:

| Domain                                                                             | Mechanism                                                                                                                                      | Guarantee                                                                                                                                                                     |
| ---------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `users`                                                                            | `users_username_normalized_lower_check`, `users_email_normalized_lower_check`                                                                  | Lowercase normalized uniqueness without `citext`                                                                                                                              |
| `users`                                                                            | `users_erasure_lifecycle_check`, `users_deletion_schedule_check`                                                                               | Active accounts must have credentials/username/email; erased accounts must clear all PII & credentials (`DEC-004`)                                                            |
| `platform_role_assignments`                                                        | Partial unique index `platform_role_assignments_active_user_role_key` + `revoked_at_check`                                                     | One active assignment per `(user_id, role)`; revoked history retained (`GAP-01`)                                                                                              |
| `sessions`                                                                         | `sessions_expiry_bounds_check`, `sessions_last_used_at_check`                                                                                  | `expires_at <= absolute_expires_at` (`7d` idle within `30d` absolute lifetime)                                                                                                |
| `email_verification_tokens`, `password_reset_tokens`                               | Partial unique active index per user + expiry/terminal `CHECK`s + `prevent_token_reuse_or_reset()` trigger                                     | At most one active unused token per user/purpose; consumed/invalidated tokens immutable                                                                                       |
| `mfa_factors`                                                                      | Partial unique active factor index + `mfa_factors_activation_check`                                                                            | At most one active non-disabled TOTP factor per user; requires `confirmed_at` before activation                                                                               |
| `mfa_recovery_codes`                                                               | Composite FK `mfa_recovery_codes_factor_user_fkey` + `prevent_recovery_code_reuse()` trigger                                                   | Same-user ownership guarantee; consumed recovery codes cannot be reset or reused                                                                                              |
| `follows`, `follow_requests`, `blocks`, `message_requests`                         | Self-reference `CHECK` constraints                                                                                                             | Prevents self-follow, self-follow-request, self-block, and self-message-request                                                                                               |
| `community_memberships`                                                            | Partial unique `ACTIVE` & `PENDING` indexes + expiry/reapply `CHECK`s + `enforce_no_active_ban_on_membership()` trigger                        | One active and one pending row per community/user; history preserved; active ban blocks `PENDING`/`ACTIVE`                                                                    |
| `community_bans`                                                                   | Partial unique `community_bans_one_active_key` + `reversed_at_check`                                                                           | One active ban per community/user; reversed history retained                                                                                                                  |
| `community_tags`                                                                   | `community_tags_normalized_lower_check`                                                                                                        | Lowercase normalized tag per community                                                                                                                                        |
| `votes`                                                                            | `votes_single_target_xor_check` (`num_nonnulls(post_id, comment_id) = 1`)                                                                      | Exclusive Post XOR Comment target. Existing Prisma uniques (`votes_user_id_post_id_key`, `votes_user_id_comment_id_key`) prevent duplicates without redundant partial indexes |
| `comments`                                                                         | Composite FK `comments_parent_same_post_fkey` + `enforce_comment_one_level_reply()` trigger                                                    | Same-post replies only, direct 1-level depth only, no self-parent, no nesting parents with replies                                                                            |
| `posts`, `post_revisions`, `media`, `post_media`, `message_media`, `outbox_events` | Numeric bound `CHECK` constraints                                                                                                              | `size_bytes > 0`, positive dimensions, `revision_number >= 1`, `pinned_order >= 1`, non-negative `sort_order` / `attempt_count`                                               |
| `conversations`, `conversation_participants`                                       | `conversations_canonical_pair_check` + `UNIQUE(participant_low_id, participant_high_id)` + immediate pair guard + deferred constraint triggers | Canonical `low < high`, no self-conversations, no duplicates, and **exactly two** participant rows matching the canonical pair at `COMMIT`                                    |
| `messages`                                                                         | Composite FK `messages_conversation_sender_fkey`                                                                                               | Sender must exist in `conversation_participants` for that conversation                                                                                                        |
| `audit_events`                                                                     | `prevent_audit_event_mutation()` `BEFORE UPDATE OR DELETE` trigger                                                                             | Append-only immutability (supplement with `REVOKE UPDATE, DELETE, TRUNCATE` on runtime DB role)                                                                               |

---

## 4. Constraints Enforced in Application Code (Not Database-Only)

- **Role-granting authority (`GAP-01`):** Database prevents duplicate active roles, but application guards must enforce who can grant/revoke `PIXO_OWNER`, `PIXO_ADMIN`, and `PLATFORM_MODERATOR`.
- **MFA secret encryption (`DEC-003` / `ARC-002`):** Encrypt TOTP secrets in the application layer using an application-managed key (`MFA_ENCRYPTION_KEY` + `MFA_ENCRYPTION_KEY_VERSION`). Never store plaintext secrets, one-way hashes of TOTP secrets, or encryption keys in PostgreSQL or Git.
- **Token TTL & replacement (`DEC-002`):** Enforce 24-hour email-verification expiry, 30-minute password-reset expiry, SHA-256 hashing, and invalidating any prior unused token inside the same transaction when issuing a replacement.
- **Session rotation (`ARC-002`):** Rotate session token hashes on login and privilege changes; enforce 7-day idle and 30-day absolute lifetimes.
- **Account deletion orchestration (`DEC-004`):** Require re-authentication, deactivate immediately, allow cancellation within 30 days, transfer owned communities (or archive when no eligible owner exists), then perform permanent erasure clearing PII and deleting dependent auth/privacy rows (`sessions`, tokens, MFA, `user_privacy_settings`). Backups expire on their own retention schedule.
- **Membership transitions (`DEC-007`):** Enforce public→`ACTIVE`, private→`PENDING`, 30-day pending expiry, cancellation, 7-day rejection cooldown (`reapplyEligibleAt`), and leaving/rejoining via new historical rows.
- **Polymorphic `Report` & `ModerationAction` targets (`GAP-06`):** Generic `(target_type, target_id)` columns cannot have conventional foreign keys; owning application services must validate target existence and type.
- **Outbox atomicity:** Always insert `OutboxEvent` inside the same `prisma.$transaction(...)` as the triggering domain write.

---

## 5. Referential-Action Summary

Conservative policy — **zero blanket `Cascade`**:

- **`Cascade` (ephemeral credentials, preferences, links without standalone history):** `Session.user`, `EmailVerificationToken.user`, `PasswordResetToken.user`, `MfaFactor.user`, `MfaRecoveryCode.user`/`mfaFactor` (composite FK), `UserPrivacySettings.user`, `UserInterest.user`/`interest`, `CommunityTag.community`, `PostMedia.post` (link only), `MessageMedia.message` (link only).
- **`SetNull` (optional reference fields preserving history):** `User.avatarMedia`, `PlatformRoleAssignment.grantedBy`, `Session.rotatedFrom`, `Community.iconMedia`, `Media.uploadedBy`, `CommunityMembership.reviewedBy`, `CommunityBan.reversedBy`, `PostDraft.community`, `Notification.actor`, `Report.reviewer`, `ModerationAction.report`, `Appeal.reviewer`, `AuditEvent.actor`.
- **`Restrict` (all core content, social, community, messaging, media-asset, role-subject, and moderation references):** Guarantees user deletion/erasure cannot cascade-delete authored posts, comments, messages, or audit records.

---

## 6. Remaining Open Decisions (Not Decided by WP3)

Preserved `OPEN` in [`docs/decisions/OPEN_DECISIONS.md`](../decisions/OPEN_DECISIONS.md): `DEC-001` (username character/reserved-word policy), `DEC-002` (email provider/templates/resend/bounce only), `DEC-005` (co-owner governance), `DEC-006` (owner-restricted publishing mode), `DEC-008` (message requests), `DEC-009` (message edit/delete/unsend/image limits), `DEC-010` (vote visibility), `DEC-011` (comment deletion/child visibility), `DEC-012` (feed ranking), `DEC-013` (notification semantics), `DEC-014`–`DEC-019`, `ARC-001`, `ARC-002` (CSRF/cookie/password policy only), `ARC-003`–`ARC-007`.
