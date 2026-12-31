-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "platform_role" AS ENUM ('PIXO_OWNER', 'PIXO_ADMIN', 'PLATFORM_MODERATOR');

-- CreateEnum
CREATE TYPE "mfa_factor_type" AS ENUM ('TOTP');

-- CreateEnum
CREATE TYPE "profile_visibility" AS ENUM ('PUBLIC', 'PRIVATE');

-- CreateEnum
CREATE TYPE "message_permission" AS ENUM ('EVERYONE', 'FOLLOWERS_ONLY', 'NOBODY');

-- CreateEnum
CREATE TYPE "community_visibility" AS ENUM ('PUBLIC', 'PRIVATE');

-- CreateEnum
CREATE TYPE "community_membership_status" AS ENUM ('PENDING', 'ACTIVE', 'REJECTED', 'LEFT', 'REMOVED');

-- CreateEnum
CREATE TYPE "vote_type" AS ENUM ('UPVOTE', 'DOWNVOTE');

-- CreateEnum
CREATE TYPE "media_processing_status" AS ENUM ('PENDING', 'PROCESSING', 'READY', 'FAILED', 'QUARANTINED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "username" TEXT,
    "username_normalized" TEXT,
    "email" TEXT,
    "email_normalized" TEXT,
    "password_hash" TEXT,
    "email_verified_at" TIMESTAMPTZ(6),
    "status" TEXT NOT NULL,
    "display_name" TEXT,
    "bio" TEXT,
    "avatar_media_id" UUID,
    "onboarding_completed_at" TIMESTAMPTZ(6),
    "onboarding_skipped_at" TIMESTAMPTZ(6),
    "deletion_requested_at" TIMESTAMPTZ(6),
    "deactivated_at" TIMESTAMPTZ(6),
    "deletion_scheduled_for" TIMESTAMPTZ(6),
    "deletion_cancelled_at" TIMESTAMPTZ(6),
    "erased_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "platform_role_assignments" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "role" "platform_role" NOT NULL,
    "granted_by_user_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revoked_at" TIMESTAMPTZ(6),

    CONSTRAINT "platform_role_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "sessions" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "session_hash" TEXT NOT NULL,
    "rotated_from_session_id" UUID,
    "user_agent" TEXT,
    "ip_address" TEXT,
    "device_label" TEXT,
    "last_used_at" TIMESTAMPTZ(6) NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "absolute_expires_at" TIMESTAMPTZ(6) NOT NULL,
    "revoked_at" TIMESTAMPTZ(6),
    "revoked_reason" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "email_verification_tokens" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "used_at" TIMESTAMPTZ(6),
    "invalidated_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "email_verification_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "password_reset_tokens" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "token_hash" TEXT NOT NULL,
    "expires_at" TIMESTAMPTZ(6) NOT NULL,
    "used_at" TIMESTAMPTZ(6),
    "invalidated_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "password_reset_tokens_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mfa_factors" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "type" "mfa_factor_type" NOT NULL DEFAULT 'TOTP',
    "secret_ciphertext" TEXT NOT NULL,
    "encryption_key_version" TEXT NOT NULL,
    "is_active" BOOLEAN NOT NULL DEFAULT false,
    "confirmed_at" TIMESTAMPTZ(6),
    "last_used_at" TIMESTAMPTZ(6),
    "disabled_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "mfa_factors_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "mfa_recovery_codes" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "mfa_factor_id" UUID NOT NULL,
    "code_hash" TEXT NOT NULL,
    "used_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "mfa_recovery_codes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_privacy_settings" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "profile_visibility" "profile_visibility" NOT NULL DEFAULT 'PUBLIC',
    "message_permission" "message_permission" NOT NULL DEFAULT 'EVERYONE',
    "show_online_status" BOOLEAN NOT NULL DEFAULT true,
    "field_visibility" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "user_privacy_settings_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "interests" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "interests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "user_interests" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "interest_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "user_interests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "follows" (
    "id" UUID NOT NULL,
    "follower_id" UUID NOT NULL,
    "followed_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "follows_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "follow_requests" (
    "id" UUID NOT NULL,
    "requester_id" UUID NOT NULL,
    "target_id" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "responded_at" TIMESTAMPTZ(6),

    CONSTRAINT "follow_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "blocks" (
    "id" UUID NOT NULL,
    "blocker_id" UUID NOT NULL,
    "blocked_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "blocks_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "categories" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "categories_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "communities" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "icon_media_id" UUID,
    "visibility" "community_visibility" NOT NULL,
    "primary_category_id" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "publishing_mode" TEXT NOT NULL,
    "comments_enabled" BOOLEAN NOT NULL DEFAULT true,
    "votes_enabled" BOOLEAN NOT NULL DEFAULT true,
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "communities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "community_owners" (
    "id" UUID NOT NULL,
    "community_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "community_owners_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "community_memberships" (
    "id" UUID NOT NULL,
    "community_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "status" "community_membership_status" NOT NULL,
    "reviewed_by_id" UUID,
    "requested_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(6),
    "reviewed_at" TIMESTAMPTZ(6),
    "joined_at" TIMESTAMPTZ(6),
    "cancelled_at" TIMESTAMPTZ(6),
    "rejected_at" TIMESTAMPTZ(6),
    "reapply_eligible_at" TIMESTAMPTZ(6),
    "left_at" TIMESTAMPTZ(6),
    "removed_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "community_memberships_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "community_bans" (
    "id" UUID NOT NULL,
    "community_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "banned_by_id" UUID NOT NULL,
    "reason" TEXT NOT NULL,
    "reversed_at" TIMESTAMPTZ(6),
    "reversed_by_id" UUID,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "community_bans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "community_tags" (
    "id" UUID NOT NULL,
    "community_id" UUID NOT NULL,
    "tag" TEXT NOT NULL,
    "normalized_tag" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "community_tags_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "posts" (
    "id" UUID NOT NULL,
    "community_id" UUID,
    "author_id" UUID NOT NULL,
    "title" TEXT,
    "content" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "is_pinned" BOOLEAN NOT NULL DEFAULT false,
    "pinned_order" INTEGER,
    "pinned_at" TIMESTAMPTZ(6),
    "edited_at" TIMESTAMPTZ(6),
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "posts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "post_revisions" (
    "id" UUID NOT NULL,
    "post_id" UUID NOT NULL,
    "edited_by_id" UUID NOT NULL,
    "revision_number" INTEGER NOT NULL,
    "previous_title" TEXT,
    "previous_content" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "post_revisions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "post_drafts" (
    "id" UUID NOT NULL,
    "author_id" UUID NOT NULL,
    "community_id" UUID,
    "title" TEXT,
    "content" TEXT NOT NULL,
    "last_saved_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "post_drafts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "comments" (
    "id" UUID NOT NULL,
    "post_id" UUID NOT NULL,
    "author_id" UUID NOT NULL,
    "parent_comment_id" UUID,
    "content" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "edited_at" TIMESTAMPTZ(6),
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "comments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "votes" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "post_id" UUID,
    "comment_id" UUID,
    "vote_type" "vote_type" NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "votes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "media" (
    "id" UUID NOT NULL,
    "uploaded_by_id" UUID,
    "storage_key" TEXT NOT NULL,
    "original_filename" TEXT,
    "mime_type" TEXT NOT NULL,
    "size_bytes" INTEGER NOT NULL,
    "width" INTEGER,
    "height" INTEGER,
    "checksum" TEXT NOT NULL,
    "processing_status" "media_processing_status" NOT NULL,
    "variants" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "media_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "post_media" (
    "id" UUID NOT NULL,
    "post_id" UUID NOT NULL,
    "media_id" UUID NOT NULL,
    "sort_order" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "post_media_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "message_media" (
    "id" UUID NOT NULL,
    "message_id" UUID NOT NULL,
    "media_id" UUID NOT NULL,
    "sort_order" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "message_media_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "conversations" (
    "id" UUID NOT NULL,
    "participant_low_id" UUID NOT NULL,
    "participant_high_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "conversations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "conversation_participants" (
    "id" UUID NOT NULL,
    "conversation_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "joined_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "left_at" TIMESTAMPTZ(6),
    "last_read_at" TIMESTAMPTZ(6),

    CONSTRAINT "conversation_participants_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "messages" (
    "id" UUID NOT NULL,
    "conversation_id" UUID NOT NULL,
    "sender_id" UUID NOT NULL,
    "content" TEXT,
    "status" TEXT NOT NULL,
    "delivered_at" TIMESTAMPTZ(6),
    "read_at" TIMESTAMPTZ(6),
    "edited_at" TIMESTAMPTZ(6),
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "messages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "message_requests" (
    "id" UUID NOT NULL,
    "sender_id" UUID NOT NULL,
    "recipient_id" UUID NOT NULL,
    "status" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "responded_at" TIMESTAMPTZ(6),
    "expires_at" TIMESTAMPTZ(6),

    CONSTRAINT "message_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "notifications" (
    "id" UUID NOT NULL,
    "recipient_id" UUID NOT NULL,
    "actor_id" UUID,
    "event_type" TEXT NOT NULL,
    "target_type" TEXT,
    "target_id" UUID,
    "payload" JSONB,
    "read_at" TIMESTAMPTZ(6),
    "deleted_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reports" (
    "id" UUID NOT NULL,
    "reporter_id" UUID NOT NULL,
    "reviewer_id" UUID,
    "target_type" TEXT NOT NULL,
    "target_id" UUID NOT NULL,
    "reason" TEXT NOT NULL,
    "details" TEXT,
    "status" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "resolved_at" TIMESTAMPTZ(6),

    CONSTRAINT "reports_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "moderation_actions" (
    "id" UUID NOT NULL,
    "report_id" UUID,
    "actor_id" UUID NOT NULL,
    "action_type" TEXT NOT NULL,
    "target_type" TEXT NOT NULL,
    "target_id" UUID NOT NULL,
    "reason" TEXT,
    "policy_reference" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "moderation_actions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "appeals" (
    "id" UUID NOT NULL,
    "appellant_id" UUID NOT NULL,
    "reviewer_id" UUID,
    "community_ban_id" UUID,
    "report_id" UUID,
    "reason" TEXT NOT NULL,
    "status" TEXT NOT NULL,
    "decision_note" TEXT,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(6) NOT NULL,
    "decided_at" TIMESTAMPTZ(6),

    CONSTRAINT "appeals_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_events" (
    "id" UUID NOT NULL,
    "actor_id" UUID,
    "action" TEXT NOT NULL,
    "target_type" TEXT NOT NULL,
    "target_id" TEXT,
    "reason" TEXT,
    "correlation_id" TEXT,
    "policy_reference" TEXT,
    "metadata" JSONB,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "outbox_events" (
    "id" UUID NOT NULL,
    "event_type" TEXT NOT NULL,
    "aggregate_type" TEXT NOT NULL,
    "aggregate_id" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "status" TEXT NOT NULL,
    "attempt_count" INTEGER NOT NULL DEFAULT 0,
    "last_error" TEXT,
    "available_at" TIMESTAMPTZ(6),
    "processed_at" TIMESTAMPTZ(6),
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "outbox_events_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_username_normalized_key" ON "users"("username_normalized");

-- CreateIndex
CREATE UNIQUE INDEX "users_email_normalized_key" ON "users"("email_normalized");

-- CreateIndex
CREATE UNIQUE INDEX "users_avatar_media_id_key" ON "users"("avatar_media_id");

-- CreateIndex
CREATE INDEX "users_status_idx" ON "users"("status");

-- CreateIndex
CREATE INDEX "users_created_at_idx" ON "users"("created_at");

-- CreateIndex
CREATE INDEX "users_deletion_scheduled_for_idx" ON "users"("deletion_scheduled_for");

-- CreateIndex
CREATE INDEX "platform_role_assignments_user_id_revoked_at_idx" ON "platform_role_assignments"("user_id", "revoked_at");

-- CreateIndex
CREATE INDEX "platform_role_assignments_role_revoked_at_idx" ON "platform_role_assignments"("role", "revoked_at");

-- CreateIndex
CREATE INDEX "platform_role_assignments_granted_by_user_id_idx" ON "platform_role_assignments"("granted_by_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "sessions_session_hash_key" ON "sessions"("session_hash");

-- CreateIndex
CREATE INDEX "sessions_user_id_revoked_at_expires_at_idx" ON "sessions"("user_id", "revoked_at", "expires_at");

-- CreateIndex
CREATE INDEX "sessions_user_id_revoked_at_absolute_expires_at_idx" ON "sessions"("user_id", "revoked_at", "absolute_expires_at");

-- CreateIndex
CREATE INDEX "sessions_rotated_from_session_id_idx" ON "sessions"("rotated_from_session_id");

-- CreateIndex
CREATE UNIQUE INDEX "email_verification_tokens_token_hash_key" ON "email_verification_tokens"("token_hash");

-- CreateIndex
CREATE INDEX "email_verification_tokens_user_id_used_at_invalidated_at_ex_idx" ON "email_verification_tokens"("user_id", "used_at", "invalidated_at", "expires_at");

-- CreateIndex
CREATE UNIQUE INDEX "password_reset_tokens_token_hash_key" ON "password_reset_tokens"("token_hash");

-- CreateIndex
CREATE INDEX "password_reset_tokens_user_id_used_at_invalidated_at_expire_idx" ON "password_reset_tokens"("user_id", "used_at", "invalidated_at", "expires_at");

-- CreateIndex
CREATE INDEX "mfa_factors_user_id_is_active_disabled_at_idx" ON "mfa_factors"("user_id", "is_active", "disabled_at");

-- CreateIndex
CREATE UNIQUE INDEX "mfa_factors_id_user_id_key" ON "mfa_factors"("id", "user_id");

-- CreateIndex
CREATE INDEX "mfa_recovery_codes_user_id_used_at_idx" ON "mfa_recovery_codes"("user_id", "used_at");

-- CreateIndex
CREATE UNIQUE INDEX "mfa_recovery_codes_mfa_factor_id_code_hash_key" ON "mfa_recovery_codes"("mfa_factor_id", "code_hash");

-- CreateIndex
CREATE UNIQUE INDEX "mfa_recovery_codes_user_id_code_hash_key" ON "mfa_recovery_codes"("user_id", "code_hash");

-- CreateIndex
CREATE UNIQUE INDEX "user_privacy_settings_user_id_key" ON "user_privacy_settings"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "interests_slug_key" ON "interests"("slug");

-- CreateIndex
CREATE INDEX "user_interests_interest_id_idx" ON "user_interests"("interest_id");

-- CreateIndex
CREATE UNIQUE INDEX "user_interests_user_id_interest_id_key" ON "user_interests"("user_id", "interest_id");

-- CreateIndex
CREATE INDEX "follows_followed_id_created_at_idx" ON "follows"("followed_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "follows_follower_id_followed_id_key" ON "follows"("follower_id", "followed_id");

-- CreateIndex
CREATE INDEX "follow_requests_requester_id_target_id_status_idx" ON "follow_requests"("requester_id", "target_id", "status");

-- CreateIndex
CREATE INDEX "follow_requests_target_id_status_created_at_idx" ON "follow_requests"("target_id", "status", "created_at");

-- CreateIndex
CREATE INDEX "blocks_blocked_id_idx" ON "blocks"("blocked_id");

-- CreateIndex
CREATE UNIQUE INDEX "blocks_blocker_id_blocked_id_key" ON "blocks"("blocker_id", "blocked_id");

-- CreateIndex
CREATE UNIQUE INDEX "categories_slug_key" ON "categories"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "communities_slug_key" ON "communities"("slug");

-- CreateIndex
CREATE UNIQUE INDEX "communities_icon_media_id_key" ON "communities"("icon_media_id");

-- CreateIndex
CREATE INDEX "communities_primary_category_id_idx" ON "communities"("primary_category_id");

-- CreateIndex
CREATE INDEX "communities_visibility_status_created_at_idx" ON "communities"("visibility", "status", "created_at");

-- CreateIndex
CREATE INDEX "community_owners_user_id_idx" ON "community_owners"("user_id");

-- CreateIndex
CREATE UNIQUE INDEX "community_owners_community_id_user_id_key" ON "community_owners"("community_id", "user_id");

-- CreateIndex
CREATE INDEX "community_memberships_community_id_user_id_status_idx" ON "community_memberships"("community_id", "user_id", "status");

-- CreateIndex
CREATE INDEX "community_memberships_community_id_status_requested_at_idx" ON "community_memberships"("community_id", "status", "requested_at");

-- CreateIndex
CREATE INDEX "community_memberships_user_id_status_idx" ON "community_memberships"("user_id", "status");

-- CreateIndex
CREATE INDEX "community_memberships_status_expires_at_idx" ON "community_memberships"("status", "expires_at");

-- CreateIndex
CREATE INDEX "community_bans_community_id_user_id_reversed_at_idx" ON "community_bans"("community_id", "user_id", "reversed_at");

-- CreateIndex
CREATE INDEX "community_bans_user_id_idx" ON "community_bans"("user_id");

-- CreateIndex
CREATE INDEX "community_tags_normalized_tag_idx" ON "community_tags"("normalized_tag");

-- CreateIndex
CREATE UNIQUE INDEX "community_tags_community_id_normalized_tag_key" ON "community_tags"("community_id", "normalized_tag");

-- CreateIndex
CREATE INDEX "posts_community_id_created_at_idx" ON "posts"("community_id", "created_at");

-- CreateIndex
CREATE INDEX "posts_community_id_is_pinned_pinned_order_idx" ON "posts"("community_id", "is_pinned", "pinned_order");

-- CreateIndex
CREATE INDEX "posts_author_id_created_at_idx" ON "posts"("author_id", "created_at");

-- CreateIndex
CREATE INDEX "posts_status_deleted_at_created_at_idx" ON "posts"("status", "deleted_at", "created_at");

-- CreateIndex
CREATE INDEX "post_revisions_edited_by_id_idx" ON "post_revisions"("edited_by_id");

-- CreateIndex
CREATE UNIQUE INDEX "post_revisions_post_id_revision_number_key" ON "post_revisions"("post_id", "revision_number");

-- CreateIndex
CREATE INDEX "post_drafts_author_id_updated_at_idx" ON "post_drafts"("author_id", "updated_at");

-- CreateIndex
CREATE INDEX "post_drafts_community_id_idx" ON "post_drafts"("community_id");

-- CreateIndex
CREATE INDEX "comments_post_id_created_at_idx" ON "comments"("post_id", "created_at");

-- CreateIndex
CREATE INDEX "comments_parent_comment_id_created_at_idx" ON "comments"("parent_comment_id", "created_at");

-- CreateIndex
CREATE INDEX "comments_author_id_created_at_idx" ON "comments"("author_id", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "comments_id_post_id_key" ON "comments"("id", "post_id");

-- CreateIndex
CREATE INDEX "votes_post_id_idx" ON "votes"("post_id");

-- CreateIndex
CREATE INDEX "votes_comment_id_idx" ON "votes"("comment_id");

-- CreateIndex
CREATE UNIQUE INDEX "votes_user_id_post_id_key" ON "votes"("user_id", "post_id");

-- CreateIndex
CREATE UNIQUE INDEX "votes_user_id_comment_id_key" ON "votes"("user_id", "comment_id");

-- CreateIndex
CREATE UNIQUE INDEX "media_storage_key_key" ON "media"("storage_key");

-- CreateIndex
CREATE INDEX "media_uploaded_by_id_idx" ON "media"("uploaded_by_id");

-- CreateIndex
CREATE INDEX "media_processing_status_created_at_idx" ON "media"("processing_status", "created_at");

-- CreateIndex
CREATE INDEX "post_media_media_id_idx" ON "post_media"("media_id");

-- CreateIndex
CREATE UNIQUE INDEX "post_media_post_id_media_id_key" ON "post_media"("post_id", "media_id");

-- CreateIndex
CREATE UNIQUE INDEX "post_media_post_id_sort_order_key" ON "post_media"("post_id", "sort_order");

-- CreateIndex
CREATE INDEX "message_media_media_id_idx" ON "message_media"("media_id");

-- CreateIndex
CREATE UNIQUE INDEX "message_media_message_id_media_id_key" ON "message_media"("message_id", "media_id");

-- CreateIndex
CREATE UNIQUE INDEX "message_media_message_id_sort_order_key" ON "message_media"("message_id", "sort_order");

-- CreateIndex
CREATE INDEX "conversations_participant_high_id_idx" ON "conversations"("participant_high_id");

-- CreateIndex
CREATE UNIQUE INDEX "conversations_participant_low_id_participant_high_id_key" ON "conversations"("participant_low_id", "participant_high_id");

-- CreateIndex
CREATE INDEX "conversation_participants_user_id_left_at_idx" ON "conversation_participants"("user_id", "left_at");

-- CreateIndex
CREATE UNIQUE INDEX "conversation_participants_conversation_id_user_id_key" ON "conversation_participants"("conversation_id", "user_id");

-- CreateIndex
CREATE INDEX "messages_conversation_id_created_at_idx" ON "messages"("conversation_id", "created_at");

-- CreateIndex
CREATE INDEX "messages_sender_id_idx" ON "messages"("sender_id");

-- CreateIndex
CREATE INDEX "message_requests_recipient_id_status_created_at_idx" ON "message_requests"("recipient_id", "status", "created_at");

-- CreateIndex
CREATE INDEX "message_requests_sender_id_recipient_id_status_idx" ON "message_requests"("sender_id", "recipient_id", "status");

-- CreateIndex
CREATE INDEX "notifications_recipient_id_read_at_created_at_idx" ON "notifications"("recipient_id", "read_at", "created_at");

-- CreateIndex
CREATE INDEX "notifications_actor_id_idx" ON "notifications"("actor_id");

-- CreateIndex
CREATE INDEX "reports_status_created_at_idx" ON "reports"("status", "created_at");

-- CreateIndex
CREATE INDEX "reports_target_type_target_id_idx" ON "reports"("target_type", "target_id");

-- CreateIndex
CREATE INDEX "reports_reporter_id_idx" ON "reports"("reporter_id");

-- CreateIndex
CREATE INDEX "reports_reviewer_id_idx" ON "reports"("reviewer_id");

-- CreateIndex
CREATE INDEX "moderation_actions_report_id_idx" ON "moderation_actions"("report_id");

-- CreateIndex
CREATE INDEX "moderation_actions_actor_id_idx" ON "moderation_actions"("actor_id");

-- CreateIndex
CREATE INDEX "moderation_actions_target_type_target_id_idx" ON "moderation_actions"("target_type", "target_id");

-- CreateIndex
CREATE INDEX "appeals_status_created_at_idx" ON "appeals"("status", "created_at");

-- CreateIndex
CREATE INDEX "appeals_appellant_id_idx" ON "appeals"("appellant_id");

-- CreateIndex
CREATE INDEX "appeals_reviewer_id_idx" ON "appeals"("reviewer_id");

-- CreateIndex
CREATE INDEX "appeals_community_ban_id_idx" ON "appeals"("community_ban_id");

-- CreateIndex
CREATE INDEX "appeals_report_id_idx" ON "appeals"("report_id");

-- CreateIndex
CREATE INDEX "audit_events_actor_id_created_at_idx" ON "audit_events"("actor_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_events_target_type_target_id_idx" ON "audit_events"("target_type", "target_id");

-- CreateIndex
CREATE INDEX "audit_events_correlation_id_idx" ON "audit_events"("correlation_id");

-- CreateIndex
CREATE INDEX "outbox_events_status_available_at_created_at_idx" ON "outbox_events"("status", "available_at", "created_at");

-- CreateIndex
CREATE INDEX "outbox_events_aggregate_type_aggregate_id_idx" ON "outbox_events"("aggregate_type", "aggregate_id");

-- AddForeignKey
ALTER TABLE "users" ADD CONSTRAINT "users_avatar_media_id_fkey" FOREIGN KEY ("avatar_media_id") REFERENCES "media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_role_assignments" ADD CONSTRAINT "platform_role_assignments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "platform_role_assignments" ADD CONSTRAINT "platform_role_assignments_granted_by_user_id_fkey" FOREIGN KEY ("granted_by_user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "sessions" ADD CONSTRAINT "sessions_rotated_from_session_id_fkey" FOREIGN KEY ("rotated_from_session_id") REFERENCES "sessions"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "email_verification_tokens" ADD CONSTRAINT "email_verification_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "password_reset_tokens" ADD CONSTRAINT "password_reset_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mfa_factors" ADD CONSTRAINT "mfa_factors_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mfa_recovery_codes" ADD CONSTRAINT "mfa_recovery_codes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "mfa_recovery_codes" ADD CONSTRAINT "mfa_recovery_codes_mfa_factor_id_fkey" FOREIGN KEY ("mfa_factor_id") REFERENCES "mfa_factors"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_privacy_settings" ADD CONSTRAINT "user_privacy_settings_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_interests" ADD CONSTRAINT "user_interests_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_interests" ADD CONSTRAINT "user_interests_interest_id_fkey" FOREIGN KEY ("interest_id") REFERENCES "interests"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "follows" ADD CONSTRAINT "follows_follower_id_fkey" FOREIGN KEY ("follower_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "follows" ADD CONSTRAINT "follows_followed_id_fkey" FOREIGN KEY ("followed_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "follow_requests" ADD CONSTRAINT "follow_requests_requester_id_fkey" FOREIGN KEY ("requester_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "follow_requests" ADD CONSTRAINT "follow_requests_target_id_fkey" FOREIGN KEY ("target_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "blocks" ADD CONSTRAINT "blocks_blocker_id_fkey" FOREIGN KEY ("blocker_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "blocks" ADD CONSTRAINT "blocks_blocked_id_fkey" FOREIGN KEY ("blocked_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "communities" ADD CONSTRAINT "communities_icon_media_id_fkey" FOREIGN KEY ("icon_media_id") REFERENCES "media"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "communities" ADD CONSTRAINT "communities_primary_category_id_fkey" FOREIGN KEY ("primary_category_id") REFERENCES "categories"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_owners" ADD CONSTRAINT "community_owners_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_owners" ADD CONSTRAINT "community_owners_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_memberships" ADD CONSTRAINT "community_memberships_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_memberships" ADD CONSTRAINT "community_memberships_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_memberships" ADD CONSTRAINT "community_memberships_reviewed_by_id_fkey" FOREIGN KEY ("reviewed_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_bans" ADD CONSTRAINT "community_bans_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_bans" ADD CONSTRAINT "community_bans_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_bans" ADD CONSTRAINT "community_bans_banned_by_id_fkey" FOREIGN KEY ("banned_by_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_bans" ADD CONSTRAINT "community_bans_reversed_by_id_fkey" FOREIGN KEY ("reversed_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "community_tags" ADD CONSTRAINT "community_tags_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "posts" ADD CONSTRAINT "posts_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "posts" ADD CONSTRAINT "posts_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_revisions" ADD CONSTRAINT "post_revisions_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "posts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_revisions" ADD CONSTRAINT "post_revisions_edited_by_id_fkey" FOREIGN KEY ("edited_by_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_drafts" ADD CONSTRAINT "post_drafts_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_drafts" ADD CONSTRAINT "post_drafts_community_id_fkey" FOREIGN KEY ("community_id") REFERENCES "communities"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "posts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_author_id_fkey" FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "comments" ADD CONSTRAINT "comments_parent_comment_id_fkey" FOREIGN KEY ("parent_comment_id") REFERENCES "comments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "votes" ADD CONSTRAINT "votes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "votes" ADD CONSTRAINT "votes_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "posts"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "votes" ADD CONSTRAINT "votes_comment_id_fkey" FOREIGN KEY ("comment_id") REFERENCES "comments"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "media" ADD CONSTRAINT "media_uploaded_by_id_fkey" FOREIGN KEY ("uploaded_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_media" ADD CONSTRAINT "post_media_post_id_fkey" FOREIGN KEY ("post_id") REFERENCES "posts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "post_media" ADD CONSTRAINT "post_media_media_id_fkey" FOREIGN KEY ("media_id") REFERENCES "media"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "message_media" ADD CONSTRAINT "message_media_message_id_fkey" FOREIGN KEY ("message_id") REFERENCES "messages"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "message_media" ADD CONSTRAINT "message_media_media_id_fkey" FOREIGN KEY ("media_id") REFERENCES "media"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversations" ADD CONSTRAINT "conversations_participant_low_id_fkey" FOREIGN KEY ("participant_low_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversations" ADD CONSTRAINT "conversations_participant_high_id_fkey" FOREIGN KEY ("participant_high_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversation_participants" ADD CONSTRAINT "conversation_participants_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "conversations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "conversation_participants" ADD CONSTRAINT "conversation_participants_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "messages" ADD CONSTRAINT "messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "conversations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "messages" ADD CONSTRAINT "messages_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "message_requests" ADD CONSTRAINT "message_requests_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "message_requests" ADD CONSTRAINT "message_requests_recipient_id_fkey" FOREIGN KEY ("recipient_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_recipient_id_fkey" FOREIGN KEY ("recipient_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_reporter_id_fkey" FOREIGN KEY ("reporter_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "reports" ADD CONSTRAINT "reports_reviewer_id_fkey" FOREIGN KEY ("reviewer_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "moderation_actions" ADD CONSTRAINT "moderation_actions_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES "reports"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "moderation_actions" ADD CONSTRAINT "moderation_actions_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appeals" ADD CONSTRAINT "appeals_appellant_id_fkey" FOREIGN KEY ("appellant_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appeals" ADD CONSTRAINT "appeals_reviewer_id_fkey" FOREIGN KEY ("reviewer_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appeals" ADD CONSTRAINT "appeals_community_ban_id_fkey" FOREIGN KEY ("community_ban_id") REFERENCES "community_bans"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appeals" ADD CONSTRAINT "appeals_report_id_fkey" FOREIGN KEY ("report_id") REFERENCES "reports"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_events" ADD CONSTRAINT "audit_events_actor_id_fkey" FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- =============================================================================
-- PIXO WP3 — Custom PostgreSQL 18 Integrity Constraints, Partial Indexes & Triggers
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. User normalization & 30-day account-deletion erasure completeness (DEC-004)
-- -----------------------------------------------------------------------------
-- Normalized identity columns must remain lowercase (no citext extension used).
ALTER TABLE "users"
  ADD CONSTRAINT "users_username_normalized_lower_check"
  CHECK ("username_normalized" IS NULL OR "username_normalized" = lower("username_normalized"));

ALTER TABLE "users"
  ADD CONSTRAINT "users_email_normalized_lower_check"
  CHECK ("email_normalized" IS NULL OR "email_normalized" = lower("email_normalized"));

-- Active (non-erased) accounts must retain credentials, username, and email.
-- Permanently erased accounts (erased_at IS NOT NULL) must clear all personal
-- credentials and profile fields so no PII remains on the row.
ALTER TABLE "users"
  ADD CONSTRAINT "users_erasure_lifecycle_check"
  CHECK (
    (
      "erased_at" IS NULL
      AND "username" IS NOT NULL
      AND "username_normalized" IS NOT NULL
      AND "email" IS NOT NULL
      AND "email_normalized" IS NOT NULL
      AND "password_hash" IS NOT NULL
    )
    OR
    (
      "erased_at" IS NOT NULL
      AND "deletion_requested_at" IS NOT NULL
      AND "deactivated_at" IS NOT NULL
      AND "username" IS NULL
      AND "username_normalized" IS NULL
      AND "email" IS NULL
      AND "email_normalized" IS NULL
      AND "password_hash" IS NULL
      AND "display_name" IS NULL
      AND "bio" IS NULL
      AND "avatar_media_id" IS NULL
    )
  );

-- A scheduled deletion timestamp requires a recorded deletion request.
ALTER TABLE "users"
  ADD CONSTRAINT "users_deletion_schedule_check"
  CHECK ("deletion_scheduled_for" IS NULL OR "deletion_requested_at" IS NOT NULL);

-- -----------------------------------------------------------------------------
-- 2. Platform role assignments (GAP-01)
-- -----------------------------------------------------------------------------
-- Prevent duplicate active assignments for the same (user_id, role) while
-- preserving revoked assignment history.
CREATE UNIQUE INDEX "platform_role_assignments_active_user_role_key"
  ON "platform_role_assignments" ("user_id", "role")
  WHERE "revoked_at" IS NULL;

ALTER TABLE "platform_role_assignments"
  ADD CONSTRAINT "platform_role_assignments_revoked_at_check"
  CHECK ("revoked_at" IS NULL OR "revoked_at" >= "created_at");

-- -----------------------------------------------------------------------------
-- 3. Sessions (ARC-002)
-- -----------------------------------------------------------------------------
-- Idle expiry (7 days) must never exceed absolute lifetime (30 days).
ALTER TABLE "sessions"
  ADD CONSTRAINT "sessions_expiry_bounds_check"
  CHECK ("expires_at" > "created_at" AND "absolute_expires_at" >= "expires_at");

ALTER TABLE "sessions"
  ADD CONSTRAINT "sessions_last_used_at_check"
  CHECK ("last_used_at" >= "created_at");

-- -----------------------------------------------------------------------------
-- 4. Single-use auth tokens (DEC-002)
-- -----------------------------------------------------------------------------
-- Allow at most one active (unused and non-invalidated) verification token per user.
CREATE UNIQUE INDEX "email_verification_tokens_one_active_per_user_key"
  ON "email_verification_tokens" ("user_id")
  WHERE "used_at" IS NULL AND "invalidated_at" IS NULL;

ALTER TABLE "email_verification_tokens"
  ADD CONSTRAINT "email_verification_tokens_expiry_check"
  CHECK ("expires_at" > "created_at");

ALTER TABLE "email_verification_tokens"
  ADD CONSTRAINT "email_verification_tokens_terminal_state_check"
  CHECK ("used_at" IS NULL OR "invalidated_at" IS NULL);

-- Allow at most one active (unused and non-invalidated) password reset token per user.
CREATE UNIQUE INDEX "password_reset_tokens_one_active_per_user_key"
  ON "password_reset_tokens" ("user_id")
  WHERE "used_at" IS NULL AND "invalidated_at" IS NULL;

ALTER TABLE "password_reset_tokens"
  ADD CONSTRAINT "password_reset_tokens_expiry_check"
  CHECK ("expires_at" > "created_at");

ALTER TABLE "password_reset_tokens"
  ADD CONSTRAINT "password_reset_tokens_terminal_state_check"
  CHECK ("used_at" IS NULL OR "invalidated_at" IS NULL);

-- Enforce single-use immutability once a token is consumed or invalidated.
CREATE OR REPLACE FUNCTION "prevent_token_reuse_or_reset"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD."used_at" IS NOT NULL THEN
    RAISE EXCEPTION 'Consumed authentication token (%) cannot be modified or reused.', OLD."id";
  END IF;

  IF OLD."invalidated_at" IS NOT NULL THEN
    RAISE EXCEPTION 'Invalidated authentication token (%) cannot be modified or reused.', OLD."id";
  END IF;

  IF NEW."user_id" <> OLD."user_id" OR NEW."token_hash" <> OLD."token_hash" THEN
    RAISE EXCEPTION 'Authentication token identity fields cannot be modified.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER "trg_email_verification_tokens_single_use"
  BEFORE UPDATE ON "email_verification_tokens"
  FOR EACH ROW
  EXECUTE FUNCTION "prevent_token_reuse_or_reset"();

CREATE TRIGGER "trg_password_reset_tokens_single_use"
  BEFORE UPDATE ON "password_reset_tokens"
  FOR EACH ROW
  EXECUTE FUNCTION "prevent_token_reuse_or_reset"();

-- -----------------------------------------------------------------------------
-- 5. MFA factors & one-time recovery codes (DEC-003, ARC-002)
-- -----------------------------------------------------------------------------
-- Allow at most one active, non-disabled TOTP factor per user.
CREATE UNIQUE INDEX "mfa_factors_one_active_per_user_type_key"
  ON "mfa_factors" ("user_id", "type")
  WHERE "is_active" = true AND "disabled_at" IS NULL;

-- Factor cannot become active before TOTP confirmation or while disabled.
ALTER TABLE "mfa_factors"
  ADD CONSTRAINT "mfa_factors_activation_check"
  CHECK (
    ("is_active" = false OR "confirmed_at" IS NOT NULL)
    AND ("is_active" = false OR "disabled_at" IS NULL)
  );

-- Composite FK guarantees every recovery code belongs to the same user as its factor.
ALTER TABLE "mfa_recovery_codes"
  ADD CONSTRAINT "mfa_recovery_codes_factor_user_fkey"
  FOREIGN KEY ("mfa_factor_id", "user_id")
  REFERENCES "mfa_factors" ("id", "user_id")
  ON DELETE CASCADE ON UPDATE CASCADE;

-- Enforce single-use immutability once a recovery code has been consumed.
CREATE OR REPLACE FUNCTION "prevent_recovery_code_reuse"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF OLD."used_at" IS NOT NULL THEN
    RAISE EXCEPTION 'Consumed MFA recovery code (%) cannot be modified or reused.', OLD."id";
  END IF;

  IF NEW."user_id" <> OLD."user_id"
     OR NEW."mfa_factor_id" <> OLD."mfa_factor_id"
     OR NEW."code_hash" <> OLD."code_hash" THEN
    RAISE EXCEPTION 'MFA recovery code identity fields cannot be modified.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER "trg_mfa_recovery_codes_single_use"
  BEFORE UPDATE ON "mfa_recovery_codes"
  FOR EACH ROW
  EXECUTE FUNCTION "prevent_recovery_code_reuse"();

-- -----------------------------------------------------------------------------
-- 6. Social graph self-reference prevention
-- -----------------------------------------------------------------------------
ALTER TABLE "follows"
  ADD CONSTRAINT "follows_no_self_follow_check"
  CHECK ("follower_id" <> "followed_id");

ALTER TABLE "follow_requests"
  ADD CONSTRAINT "follow_requests_no_self_request_check"
  CHECK ("requester_id" <> "target_id");

ALTER TABLE "blocks"
  ADD CONSTRAINT "blocks_no_self_block_check"
  CHECK ("blocker_id" <> "blocked_id");

ALTER TABLE "message_requests"
  ADD CONSTRAINT "message_requests_no_self_request_check"
  CHECK ("sender_id" <> "recipient_id");

-- -----------------------------------------------------------------------------
-- 7. Communities, memberships & active bans (DEC-007)
-- -----------------------------------------------------------------------------
-- Preserve full membership history while allowing at most one ACTIVE and one
-- PENDING membership row per (community_id, user_id).
CREATE UNIQUE INDEX "community_memberships_one_active_key"
  ON "community_memberships" ("community_id", "user_id")
  WHERE "status" = 'ACTIVE';

CREATE UNIQUE INDEX "community_memberships_one_pending_key"
  ON "community_memberships" ("community_id", "user_id")
  WHERE "status" = 'PENDING';

ALTER TABLE "community_memberships"
  ADD CONSTRAINT "community_memberships_expiry_check"
  CHECK ("expires_at" IS NULL OR "expires_at" > "requested_at");

ALTER TABLE "community_memberships"
  ADD CONSTRAINT "community_memberships_reapply_check"
  CHECK ("reapply_eligible_at" IS NULL OR "rejected_at" IS NULL OR "reapply_eligible_at" >= "rejected_at");

-- One active ban per (community_id, user_id) while preserving reversed bans.
CREATE UNIQUE INDEX "community_bans_one_active_key"
  ON "community_bans" ("community_id", "user_id")
  WHERE "reversed_at" IS NULL;

ALTER TABLE "community_bans"
  ADD CONSTRAINT "community_bans_reversed_at_check"
  CHECK ("reversed_at" IS NULL OR "reversed_at" >= "created_at");

-- Block joining or requesting membership while an active ban exists.
CREATE OR REPLACE FUNCTION "enforce_no_active_ban_on_membership"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW."status" IN ('PENDING', 'ACTIVE') THEN
    IF EXISTS (
      SELECT 1
      FROM "community_bans" b
      WHERE b."community_id" = NEW."community_id"
        AND b."user_id" = NEW."user_id"
        AND b."reversed_at" IS NULL
    ) THEN
      RAISE EXCEPTION 'User (%) is actively banned from community (%) and cannot hold a % membership.',
        NEW."user_id", NEW."community_id", NEW."status";
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER "trg_community_memberships_block_banned"
  BEFORE INSERT OR UPDATE OF "status", "community_id", "user_id"
  ON "community_memberships"
  FOR EACH ROW
  EXECUTE FUNCTION "enforce_no_active_ban_on_membership"();

ALTER TABLE "community_tags"
  ADD CONSTRAINT "community_tags_normalized_lower_check"
  CHECK ("normalized_tag" = lower("normalized_tag"));

-- -----------------------------------------------------------------------------
-- 8. Content integrity: votes XOR, same-post 1-level comments, bounded numbers
-- -----------------------------------------------------------------------------
-- Exactly one of post_id or comment_id must be non-null.
-- Prisma's unique indexes (votes_user_id_post_id_key and
-- votes_user_id_comment_id_key) then enforce one vote per user per target
-- without redundant partial unique indexes.
ALTER TABLE "votes"
  ADD CONSTRAINT "votes_single_target_xor_check"
  CHECK (num_nonnulls("post_id", "comment_id") = 1);

-- Composite FK ensures a reply comment belongs to the same post as its parent.
ALTER TABLE "comments"
  ADD CONSTRAINT "comments_parent_same_post_fkey"
  FOREIGN KEY ("parent_comment_id", "post_id")
  REFERENCES "comments" ("id", "post_id")
  ON DELETE RESTRICT ON UPDATE CASCADE;

-- Enforce direct one-level replies only (no self-parent, no nested replies,
-- and a comment with existing replies cannot become a reply itself).
CREATE OR REPLACE FUNCTION "enforce_comment_one_level_reply"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_parent_post_id UUID;
  v_parent_parent_id UUID;
BEGIN
  IF NEW."parent_comment_id" IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW."parent_comment_id" = NEW."id" THEN
    RAISE EXCEPTION 'Comment (%) cannot be its own parent.', NEW."id";
  END IF;

  SELECT c."post_id", c."parent_comment_id"
    INTO v_parent_post_id, v_parent_parent_id
  FROM "comments" c
  WHERE c."id" = NEW."parent_comment_id";

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Parent comment (%) does not exist.', NEW."parent_comment_id";
  END IF;

  IF v_parent_post_id <> NEW."post_id" THEN
    RAISE EXCEPTION 'Reply comment must belong to the same post as its parent comment.';
  END IF;

  IF v_parent_parent_id IS NOT NULL THEN
    RAISE EXCEPTION 'Replies are limited to one level; parent comment (%) is already a reply.', NEW."parent_comment_id";
  END IF;

  IF TG_OP = 'UPDATE' AND EXISTS (
    SELECT 1 FROM "comments" child WHERE child."parent_comment_id" = NEW."id"
  ) THEN
    RAISE EXCEPTION 'Comment (%) already has replies and cannot be nested under another comment.', NEW."id";
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER "trg_comments_one_level_reply"
  BEFORE INSERT OR UPDATE OF "parent_comment_id", "post_id"
  ON "comments"
  FOR EACH ROW
  EXECUTE FUNCTION "enforce_comment_one_level_reply"();

ALTER TABLE "posts"
  ADD CONSTRAINT "posts_pinned_order_check"
  CHECK (
    ("pinned_order" IS NULL OR "pinned_order" >= 1)
    AND ("is_pinned" = true OR "pinned_order" IS NULL)
  );

ALTER TABLE "post_revisions"
  ADD CONSTRAINT "post_revisions_number_positive_check"
  CHECK ("revision_number" >= 1);

ALTER TABLE "media"
  ADD CONSTRAINT "media_size_positive_check"
  CHECK ("size_bytes" > 0);

ALTER TABLE "media"
  ADD CONSTRAINT "media_dimensions_positive_check"
  CHECK (
    ("width" IS NULL OR "width" > 0)
    AND ("height" IS NULL OR "height" > 0)
  );

ALTER TABLE "post_media"
  ADD CONSTRAINT "post_media_sort_order_non_negative_check"
  CHECK ("sort_order" >= 0);

ALTER TABLE "message_media"
  ADD CONSTRAINT "message_media_sort_order_non_negative_check"
  CHECK ("sort_order" >= 0);

ALTER TABLE "outbox_events"
  ADD CONSTRAINT "outbox_events_attempt_count_non_negative_check"
  CHECK ("attempt_count" >= 0);

-- -----------------------------------------------------------------------------
-- 9. Canonical 1:1 conversations & message sender participation (GAP-04)
-- -----------------------------------------------------------------------------
-- Enforce canonical ordering and forbid self-conversations.
-- Combined with UNIQUE (participant_low_id, participant_high_id), participant
-- order can never produce duplicate conversations.
ALTER TABLE "conversations"
  ADD CONSTRAINT "conversations_canonical_pair_check"
  CHECK ("participant_low_id" < "participant_high_id");

-- Immediate guard: any inserted/updated participant must belong to the
-- conversation's canonical pair.
CREATE OR REPLACE FUNCTION "enforce_conversation_participant_in_pair"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_low UUID;
  v_high UUID;
BEGIN
  SELECT c."participant_low_id", c."participant_high_id"
    INTO v_low, v_high
  FROM "conversations" c
  WHERE c."id" = NEW."conversation_id";

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Conversation (%) does not exist.', NEW."conversation_id";
  END IF;

  IF NEW."user_id" <> v_low AND NEW."user_id" <> v_high THEN
    RAISE EXCEPTION 'User (%) is not part of canonical conversation (%) pair.',
      NEW."user_id", NEW."conversation_id";
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER "trg_conversation_participants_pair_guard"
  BEFORE INSERT OR UPDATE OF "conversation_id", "user_id"
  ON "conversation_participants"
  FOR EACH ROW
  EXECUTE FUNCTION "enforce_conversation_participant_in_pair"();

-- Transaction-safe deferred guard: at COMMIT, every conversation must have
-- EXACTLY two participant rows matching (participant_low_id, participant_high_id).
CREATE OR REPLACE FUNCTION "verify_single_conversation_participants"(p_conversation_id UUID)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_low UUID;
  v_high UUID;
  v_total INTEGER;
  v_low_count INTEGER;
  v_high_count INTEGER;
BEGIN
  SELECT c."participant_low_id", c."participant_high_id"
    INTO v_low, v_high
  FROM "conversations" c
  WHERE c."id" = p_conversation_id;

  IF NOT FOUND THEN
    RETURN;
  END IF;

  SELECT
    COUNT(*),
    COUNT(*) FILTER (WHERE p."user_id" = v_low),
    COUNT(*) FILTER (WHERE p."user_id" = v_high)
    INTO v_total, v_low_count, v_high_count
  FROM "conversation_participants" p
  WHERE p."conversation_id" = p_conversation_id;

  IF v_total <> 2 OR v_low_count <> 1 OR v_high_count <> 1 THEN
    RAISE EXCEPTION 'Conversation (%) must have exactly two participants matching its canonical pair (found total=%, low=%, high=%).',
      p_conversation_id, v_total, v_low_count, v_high_count;
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION "trg_fn_verify_conversation_participants"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF TG_TABLE_NAME = 'conversations' THEN
    IF TG_OP = 'DELETE' THEN
      RETURN NULL;
    END IF;
    PERFORM "verify_single_conversation_participants"(NEW."id");
  ELSE
    IF TG_OP = 'INSERT' THEN
      PERFORM "verify_single_conversation_participants"(NEW."conversation_id");
    ELSIF TG_OP = 'DELETE' THEN
      PERFORM "verify_single_conversation_participants"(OLD."conversation_id");
    ELSE
      PERFORM "verify_single_conversation_participants"(NEW."conversation_id");
      IF OLD."conversation_id" <> NEW."conversation_id" THEN
        PERFORM "verify_single_conversation_participants"(OLD."conversation_id");
      END IF;
    END IF;
  END IF;

  RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER "trg_conversations_verify_participants"
  AFTER INSERT OR UPDATE OF "participant_low_id", "participant_high_id"
  ON "conversations"
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW
  EXECUTE FUNCTION "trg_fn_verify_conversation_participants"();

CREATE CONSTRAINT TRIGGER "trg_conversation_participants_verify"
  AFTER INSERT OR UPDATE OF "conversation_id", "user_id" OR DELETE
  ON "conversation_participants"
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW
  EXECUTE FUNCTION "trg_fn_verify_conversation_participants"();

-- Composite FK guarantees every message sender is a participant in that conversation.
ALTER TABLE "messages"
  ADD CONSTRAINT "messages_conversation_sender_fkey"
  FOREIGN KEY ("conversation_id", "sender_id")
  REFERENCES "conversation_participants" ("conversation_id", "user_id")
  ON DELETE RESTRICT ON UPDATE CASCADE;

-- -----------------------------------------------------------------------------
-- 10. Append-only AuditEvent immutability
-- -----------------------------------------------------------------------------
-- Block ordinary UPDATE and DELETE on audit_events.
-- In production/staging, also REVOKE UPDATE, DELETE, TRUNCATE on audit_events
-- from the application runtime PostgreSQL role.
CREATE OR REPLACE FUNCTION "prevent_audit_event_mutation"()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  RAISE EXCEPTION 'audit_events is append-only; % operations are prohibited.', TG_OP;
END;
$$;

CREATE TRIGGER "trg_audit_events_immutable"
  BEFORE UPDATE OR DELETE ON "audit_events"
  FOR EACH ROW
  EXECUTE FUNCTION "prevent_audit_event_mutation"();
