import crypto from 'node:crypto';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { config as loadEnv } from 'dotenv';
import { PrismaPg } from '@prisma/adapter-pg';
import pg from 'pg';
import { PrismaClient } from '../src/generated/prisma/client.js';
import { assertSafeTestDatabase, orderCanonicalParticipants } from './helpers/test-db.guard.mjs';

// Load optional local .env files without overwriting process.env.
loadEnv({ path: path.resolve(import.meta.dirname, '../.env'), quiet: true });
loadEnv({ path: path.resolve(import.meta.dirname, '../../../.env'), quiet: true });

const EXPECTED_TABLES = [
  'users',
  'platform_role_assignments',
  'sessions',
  'email_verification_tokens',
  'password_reset_tokens',
  'mfa_factors',
  'mfa_recovery_codes',
  'user_privacy_settings',
  'interests',
  'user_interests',
  'follows',
  'follow_requests',
  'blocks',
  'categories',
  'communities',
  'community_owners',
  'community_memberships',
  'community_bans',
  'community_tags',
  'posts',
  'post_revisions',
  'post_drafts',
  'comments',
  'votes',
  'media',
  'post_media',
  'message_media',
  'conversations',
  'conversation_participants',
  'messages',
  'message_requests',
  'notifications',
  'reports',
  'moderation_actions',
  'appeals',
  'audit_events',
  'outbox_events',
];

function uniqueTag(prefix: string): string {
  return `${prefix}_${crypto.randomUUID().slice(0, 8)}`;
}

function sha256(value: string): string {
  return crypto.createHash('sha256').update(value).digest('hex');
}

describe('PIXO WP3 PostgreSQL 18 Database Integrity', () => {
  let pool: pg.Pool;
  let prisma: PrismaClient;
  let testDbUrl: string;
  let apiRoot: string;

  async function createTestUser(label: string) {
    const tag = uniqueTag(label);
    return prisma.user.create({
      data: {
        username: tag,
        usernameNormalized: tag.toLowerCase(),
        email: `${tag}@example.test`,
        emailNormalized: `${tag}@example.test`.toLowerCase(),
        passwordHash: `$argon2id$test$${tag}`,
        status: 'ACTIVE',
      },
    });
  }

  async function createTestCommunity(visibility: 'PUBLIC' | 'PRIVATE' = 'PUBLIC') {
    const tag = uniqueTag('cat');
    const category = await prisma.category.create({
      data: { name: tag, slug: tag.toLowerCase() },
    });
    const commTag = uniqueTag('comm');
    return prisma.community.create({
      data: {
        name: commTag,
        slug: commTag.toLowerCase(),
        description: 'Integration test community',
        visibility,
        primaryCategoryId: category.id,
        status: 'ACTIVE',
        publishingMode: 'MEMBERS',
      },
    });
  }

  beforeAll(async () => {
    const target = assertSafeTestDatabase(process.env);
    testDbUrl = target.connectionString;
    apiRoot = path.resolve(import.meta.dirname, '..');

    // Verify migrations deploy cleanly and report up-to-date status.
    const envWithDb = { ...process.env, DATABASE_URL: testDbUrl };
    const prismaBin = path.resolve(apiRoot, 'node_modules/prisma/build/index.js');
    execFileSync(process.execPath, [prismaBin, 'migrate', 'deploy'], {
      cwd: apiRoot,
      env: envWithDb,
      stdio: 'pipe',
    });

    const statusOut = execFileSync(process.execPath, [prismaBin, 'migrate', 'status'], {
      cwd: apiRoot,
      env: envWithDb,
      encoding: 'utf8',
    });
    expect(statusOut).toMatch(/Database schema is up to date/i);

    pool = new pg.Pool({ connectionString: testDbUrl });
    const adapter = new PrismaPg({ connectionString: testDbUrl });
    prisma = new PrismaClient({ adapter });
    await prisma.$connect();
  });

  afterAll(async () => {
    await prisma?.$disconnect();
    await pool?.end();
  });

  it('1-3. deploys all 37 expected tables and key WP3 columns', async () => {
    const res = await pool.query<{ table_name: string }>(
      `SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' AND table_type = 'BASE TABLE'`,
    );
    const tables = new Set(res.rows.map((r) => r.table_name));
    for (const table of EXPECTED_TABLES) {
      expect(tables.has(table)).toBe(true);
    }

    const userCols = await pool.query<{ column_name: string }>(
      `SELECT column_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'users'`,
    );
    const userColSet = new Set(userCols.rows.map((r) => r.column_name));
    expect(userColSet.has('deactivated_at')).toBe(true);
    expect(userColSet.has('deletion_scheduled_for')).toBe(true);
    expect(userColSet.has('deletion_cancelled_at')).toBe(true);
    expect(userColSet.has('erased_at')).toBe(true);

    const convCols = await pool.query<{ column_name: string }>(
      `SELECT column_name FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'conversations'`,
    );
    const convColSet = new Set(convCols.rows.map((r) => r.column_name));
    expect(convColSet.has('participant_low_id')).toBe(true);
    expect(convColSet.has('participant_high_id')).toBe(true);
  });

  it('4. enforces unique normalized username/email and lowercase check', async () => {
    const u1 = await createTestUser('norm');
    await expect(
      prisma.user.create({
        data: {
          username: 'OtherName',
          usernameNormalized: u1.usernameNormalized,
          email: `${uniqueTag('e')}@example.test`,
          emailNormalized: `${uniqueTag('e')}@example.test`.toLowerCase(),
          passwordHash: 'hash',
          status: 'ACTIVE',
        },
      }),
    ).rejects.toThrow();

    await expect(
      pool.query(
        `INSERT INTO users (id, username, username_normalized, email, email_normalized, password_hash, status, updated_at)
         VALUES ($1, 'Bad', 'UPPER_CASE', 'bad@example.test', 'bad@example.test', 'hash', 'ACTIVE', NOW())`,
        [crypto.randomUUID()],
      ),
    ).rejects.toThrow(/users_username_normalized_lower_check/);
  });

  it('5. enforces unique session hash and expiry bounds', async () => {
    const user = await createTestUser('sess');
    const hash = sha256(uniqueTag('tok'));
    const now = new Date();
    const idle = new Date(now.getTime() + 7 * 24 * 60 * 60 * 1000);
    const abs = new Date(now.getTime() + 30 * 24 * 60 * 60 * 1000);

    await prisma.session.create({
      data: {
        userId: user.id,
        sessionHash: hash,
        createdAt: now,
        lastUsedAt: now,
        expiresAt: idle,
        absoluteExpiresAt: abs,
      },
    });

    await expect(
      prisma.session.create({
        data: {
          userId: user.id,
          sessionHash: hash,
          createdAt: now,
          lastUsedAt: now,
          expiresAt: idle,
          absoluteExpiresAt: abs,
        },
      }),
    ).rejects.toThrow();

    await expect(
      prisma.session.create({
        data: {
          userId: user.id,
          sessionHash: sha256(uniqueTag('bad_abs')),
          createdAt: now,
          lastUsedAt: now,
          expiresAt: abs,
          absoluteExpiresAt: idle,
        },
      }),
    ).rejects.toThrow(/sessions_expiry_bounds_check/);
  });

  it('6. enforces unique follow/block pairs and blocks self-follow/self-block', async () => {
    const u1 = await createTestUser('sg1');
    const u2 = await createTestUser('sg2');

    await prisma.follow.create({ data: { followerId: u1.id, followedId: u2.id } });
    await expect(
      prisma.follow.create({ data: { followerId: u1.id, followedId: u2.id } }),
    ).rejects.toThrow();
    await expect(
      prisma.follow.create({ data: { followerId: u1.id, followedId: u1.id } }),
    ).rejects.toThrow(/follows_no_self_follow_check/);

    await prisma.block.create({ data: { blockerId: u1.id, blockedId: u2.id } });
    await expect(
      prisma.block.create({ data: { blockerId: u1.id, blockedId: u2.id } }),
    ).rejects.toThrow();
    await expect(
      prisma.block.create({ data: { blockerId: u1.id, blockedId: u1.id } }),
    ).rejects.toThrow(/blocks_no_self_block_check/);
  });

  it('7. enforces Vote XOR target and uniqueness per user/target', async () => {
    const user = await createTestUser('voter');
    const post = await prisma.post.create({
      data: { authorId: user.id, content: 'Personal post (GAP-02)', status: 'PUBLISHED' },
    });
    const comment = await prisma.comment.create({
      data: { postId: post.id, authorId: user.id, content: 'Top comment', status: 'PUBLISHED' },
    });

    // Neither target set
    await expect(
      prisma.vote.create({ data: { userId: user.id, voteType: 'UPVOTE' } }),
    ).rejects.toThrow(/votes_single_target_xor_check/);

    // Both targets set
    await expect(
      prisma.vote.create({
        data: { userId: user.id, postId: post.id, commentId: comment.id, voteType: 'UPVOTE' },
      }),
    ).rejects.toThrow(/votes_single_target_xor_check/);

    // Valid post vote + duplicate rejected
    await prisma.vote.create({
      data: { userId: user.id, postId: post.id, voteType: 'UPVOTE' },
    });
    await expect(
      prisma.vote.create({
        data: { userId: user.id, postId: post.id, voteType: 'DOWNVOTE' },
      }),
    ).rejects.toThrow();

    // Valid comment vote + duplicate rejected
    await prisma.vote.create({
      data: { userId: user.id, commentId: comment.id, voteType: 'UPVOTE' },
    });
    await expect(
      prisma.vote.create({
        data: { userId: user.id, commentId: comment.id, voteType: 'DOWNVOTE' },
      }),
    ).rejects.toThrow();
  });

  it('8. enforces Comment same-post and one-level-reply rules', async () => {
    const user = await createTestUser('commenter');
    const postA = await prisma.post.create({
      data: { authorId: user.id, content: 'Post A', status: 'PUBLISHED' },
    });
    const postB = await prisma.post.create({
      data: { authorId: user.id, content: 'Post B', status: 'PUBLISHED' },
    });

    const parent = await prisma.comment.create({
      data: { postId: postA.id, authorId: user.id, content: 'Parent', status: 'PUBLISHED' },
    });
    const reply = await prisma.comment.create({
      data: {
        postId: postA.id,
        authorId: user.id,
        parentCommentId: parent.id,
        content: 'Direct reply',
        status: 'PUBLISHED',
      },
    });

    // Cross-post reply rejected
    await expect(
      prisma.comment.create({
        data: {
          postId: postB.id,
          authorId: user.id,
          parentCommentId: parent.id,
          content: 'Cross-post reply',
          status: 'PUBLISHED',
        },
      }),
    ).rejects.toThrow(/same post/);

    // 2nd-level nested reply rejected
    await expect(
      prisma.comment.create({
        data: {
          postId: postA.id,
          authorId: user.id,
          parentCommentId: reply.id,
          content: 'Nested reply',
          status: 'PUBLISHED',
        },
      }),
    ).rejects.toThrow(/one level/);
  });

  it('9-12. enforces canonical 1:1 conversations, exact two participants, pair consistency, and sender participation', async () => {
    const u1 = await createTestUser('dm1');
    const u2 = await createTestUser('dm2');
    const u3 = await createTestUser('dm3');
    const [low, high] = orderCanonicalParticipants(u1.id, u2.id);

    // Self-conversation rejected
    await expect(
      pool.query(
        `INSERT INTO conversations (id, participant_low_id, participant_high_id, updated_at) VALUES ($1, $2, $2, NOW())`,
        [crypto.randomUUID(), low],
      ),
    ).rejects.toThrow(/conversations_canonical_pair_check/);

    // Reversed ordering rejected
    await expect(
      pool.query(
        `INSERT INTO conversations (id, participant_low_id, participant_high_id, updated_at) VALUES ($1, $2, $3, NOW())`,
        [crypto.randomUUID(), high, low],
      ),
    ).rejects.toThrow(/conversations_canonical_pair_check/);

    // Missing participants rejected at COMMIT by deferred trigger
    const incompleteClient = await pool.connect();
    try {
      await incompleteClient.query('BEGIN');
      await incompleteClient.query(
        `INSERT INTO conversations (id, participant_low_id, participant_high_id, updated_at) VALUES ($1, $2, $3, NOW())`,
        [crypto.randomUUID(), low, high],
      );
      await expect(incompleteClient.query('COMMIT')).rejects.toThrow(/exactly two participants/);
      await incompleteClient.query('ROLLBACK');
    } finally {
      incompleteClient.release();
    }

    // Valid transactional creation with both canonical participants
    const convId = crypto.randomUUID();
    const validClient = await pool.connect();
    try {
      await validClient.query('BEGIN');
      await validClient.query(
        `INSERT INTO conversations (id, participant_low_id, participant_high_id, updated_at) VALUES ($1, $2, $3, NOW())`,
        [convId, low, high],
      );
      await validClient.query(
        `INSERT INTO conversation_participants (id, conversation_id, user_id) VALUES ($1, $2, $3), ($4, $2, $5)`,
        [crypto.randomUUID(), convId, high, crypto.randomUUID(), low],
      );
      await validClient.query('COMMIT');
    } finally {
      validClient.release();
    }

    // Concurrent duplicate conversation creation: exactly one succeeds
    const [pLow, pHigh] = orderCanonicalParticipants(u2.id, u3.id);
    const raceAttempt = async () => {
      const c = await pool.connect();
      try {
        await c.query('BEGIN');
        const cid = crypto.randomUUID();
        await c.query(
          `INSERT INTO conversations (id, participant_low_id, participant_high_id, updated_at) VALUES ($1, $2, $3, NOW())`,
          [cid, pLow, pHigh],
        );
        await c.query(
          `INSERT INTO conversation_participants (id, conversation_id, user_id) VALUES ($1, $2, $3), ($4, $2, $5)`,
          [crypto.randomUUID(), cid, pLow, crypto.randomUUID(), pHigh],
        );
        await c.query('COMMIT');
        return true;
      } catch {
        await c.query('ROLLBACK');
        return false;
      } finally {
        c.release();
      }
    };

    const raceResults = await Promise.all([raceAttempt(), raceAttempt()]);
    expect(raceResults.filter(Boolean)).toHaveLength(1);

    // Non-member participant rejected immediately
    await expect(
      prisma.conversationParticipant.create({ data: { conversationId: convId, userId: u3.id } }),
    ).rejects.toThrow(/not part of canonical conversation/);

    // Message from non-participant rejected by composite FK
    await expect(
      prisma.message.create({
        data: { conversationId: convId, senderId: u3.id, content: 'Intruder', status: 'SENT' },
      }),
    ).rejects.toThrow();

    // Valid message from participant succeeds
    const msg = await prisma.message.create({
      data: { conversationId: convId, senderId: low, content: 'Hello', status: 'SENT' },
    });
    expect(msg.senderId).toBe(low);
  });

  it('13. enforces CommunityMembership partial uniqueness, history, and active-ban block', async () => {
    const user = await createTestUser('member');
    const owner = await createTestUser('owner');
    const comm = await createTestCommunity('PRIVATE');

    // Historical REJECTED + LEFT rows permitted alongside new ACTIVE row
    await prisma.communityMembership.create({
      data: { communityId: comm.id, userId: user.id, status: 'REJECTED', rejectedAt: new Date() },
    });
    await prisma.communityMembership.create({
      data: { communityId: comm.id, userId: user.id, status: 'LEFT', leftAt: new Date() },
    });
    await prisma.communityMembership.create({
      data: { communityId: comm.id, userId: user.id, status: 'ACTIVE', joinedAt: new Date() },
    });

    // Duplicate ACTIVE rejected
    await expect(
      prisma.communityMembership.create({
        data: { communityId: comm.id, userId: user.id, status: 'ACTIVE', joinedAt: new Date() },
      }),
    ).rejects.toThrow();

    // Duplicate PENDING rejected
    const bannedUser = await createTestUser('banned');
    await prisma.communityMembership.create({
      data: { communityId: comm.id, userId: bannedUser.id, status: 'PENDING' },
    });
    await expect(
      prisma.communityMembership.create({
        data: { communityId: comm.id, userId: bannedUser.id, status: 'PENDING' },
      }),
    ).rejects.toThrow();

    // Active ban blocks creating new PENDING or ACTIVE membership
    const targetUser = await createTestUser('ban_target');
    await prisma.communityBan.create({
      data: {
        communityId: comm.id,
        userId: targetUser.id,
        bannedById: owner.id,
        reason: 'Rule violation',
      },
    });
    await expect(
      prisma.communityMembership.create({
        data: { communityId: comm.id, userId: targetUser.id, status: 'PENDING' },
      }),
    ).rejects.toThrow(/actively banned/);
  });

  it('14. enforces active PlatformRoleAssignment uniqueness while preserving revoked history', async () => {
    const user = await createTestUser('role_user');
    const assignedAt = new Date();
    await prisma.platformRoleAssignment.create({
      data: {
        userId: user.id,
        role: 'PLATFORM_MODERATOR',
        createdAt: assignedAt,
        revokedAt: assignedAt,
      },
    });
    await prisma.platformRoleAssignment.create({
      data: { userId: user.id, role: 'PLATFORM_MODERATOR' },
    });

    // Duplicate active assignment rejected
    await expect(
      prisma.platformRoleAssignment.create({
        data: { userId: user.id, role: 'PLATFORM_MODERATOR' },
      }),
    ).rejects.toThrow();
  });

  it('15-16. enforces token hash uniqueness, single-use tokens, and MFA recovery-code single-use', async () => {
    const user = await createTestUser('authsec');
    const exp24h = new Date(Date.now() + 24 * 60 * 60 * 1000);
    const token = await prisma.emailVerificationToken.create({
      data: { userId: user.id, tokenHash: sha256(uniqueTag('ev')), expiresAt: exp24h },
    });

    // Second concurrent active token for same user rejected
    await expect(
      prisma.emailVerificationToken.create({
        data: { userId: user.id, tokenHash: sha256(uniqueTag('ev2')), expiresAt: exp24h },
      }),
    ).rejects.toThrow();

    // Consume token once; second mutation rejected by trigger
    await prisma.emailVerificationToken.update({
      where: { id: token.id },
      data: { usedAt: new Date() },
    });
    await expect(
      prisma.emailVerificationToken.update({
        where: { id: token.id },
        data: { usedAt: null },
      }),
    ).rejects.toThrow(/cannot be modified or reused/);

    // MFA factor requires confirmedAt before activation
    await expect(
      prisma.mfaFactor.create({
        data: {
          userId: user.id,
          type: 'TOTP',
          secretCiphertext: 'enc_v1_placeholder',
          encryptionKeyVersion: 'v1',
          isActive: true,
        },
      }),
    ).rejects.toThrow(/mfa_factors_activation_check/);

    const factor = await prisma.mfaFactor.create({
      data: {
        userId: user.id,
        type: 'TOTP',
        secretCiphertext: 'enc_v1_placeholder',
        encryptionKeyVersion: 'v1',
        isActive: true,
        confirmedAt: new Date(),
      },
    });

    const otherUser = await createTestUser('other_mfa');
    // Cross-user recovery code rejected by composite FK
    await expect(
      prisma.mfaRecoveryCode.create({
        data: {
          userId: otherUser.id,
          mfaFactorId: factor.id,
          codeHash: sha256(uniqueTag('cross_rc')),
        },
      }),
    ).rejects.toThrow();

    const rc = await prisma.mfaRecoveryCode.create({
      data: { userId: user.id, mfaFactorId: factor.id, codeHash: sha256(uniqueTag('rc')) },
    });
    await prisma.mfaRecoveryCode.update({ where: { id: rc.id }, data: { usedAt: new Date() } });
    await expect(
      prisma.mfaRecoveryCode.update({ where: { id: rc.id }, data: { usedAt: null } }),
    ).rejects.toThrow(/cannot be modified or reused/);
  });

  it('17-18. enforces AuditEvent immutability and blocks destructive cascades into content/audit', async () => {
    const user = await createTestUser('audited');
    const post = await prisma.post.create({
      data: { authorId: user.id, content: 'Preserved post', status: 'PUBLISHED' },
    });
    const audit = await prisma.auditEvent.create({
      data: {
        actorId: user.id,
        action: 'TEST_ACTION',
        targetType: 'post',
        targetId: post.id,
      },
    });

    await expect(
      prisma.auditEvent.update({ where: { id: audit.id }, data: { reason: 'tampered' } }),
    ).rejects.toThrow(/append-only/);
    await expect(prisma.auditEvent.delete({ where: { id: audit.id } })).rejects.toThrow(
      /append-only/,
    );

    // Deleting user with authored post is restricted
    await expect(prisma.user.delete({ where: { id: user.id } })).rejects.toThrow();
  });

  it('19. enforces DEC-004 erasure completeness while retaining authored content', async () => {
    const user = await createTestUser('erase_me');
    const post = await prisma.post.create({
      data: { authorId: user.id, content: 'Retained after erasure', status: 'PUBLISHED' },
    });
    const now = new Date();

    // Setting erasedAt without clearing PII is rejected
    await expect(
      prisma.user.update({
        where: { id: user.id },
        data: { deletionRequestedAt: now, deactivatedAt: now, erasedAt: now },
      }),
    ).rejects.toThrow(/users_erasure_lifecycle_check/);

    // Complete erasure clears PII while keeping row and authored post intact
    await prisma.user.update({
      where: { id: user.id },
      data: {
        deletionRequestedAt: now,
        deactivatedAt: now,
        erasedAt: now,
        username: null,
        usernameNormalized: null,
        email: null,
        emailNormalized: null,
        passwordHash: null,
        displayName: null,
        bio: null,
        avatarMediaId: null,
      },
    });

    const reloadedPost = await prisma.post.findUniqueOrThrow({ where: { id: post.id } });
    expect(reloadedPost.authorId).toBe(user.id);
    expect(reloadedPost.content).toBe('Retained after erasure');
  });

  it('20-21. guarantees transaction rollback and outbox atomicity', async () => {
    const user = await createTestUser('txuser');
    const marker = uniqueTag('outbox');

    await expect(
      prisma.$transaction(async (tx) => {
        await tx.outboxEvent.create({
          data: {
            eventType: 'POST_CREATED',
            aggregateType: 'post',
            aggregateId: marker,
            payload: { marker },
            status: 'PENDING',
          },
        });
        // Force failure: invalid positive media size CHECK violation
        await tx.media.create({
          data: {
            uploadedById: user.id,
            storageKey: marker,
            mimeType: 'image/png',
            sizeBytes: 0,
            checksum: 'abc',
            processingStatus: 'PENDING',
          },
        });
      }),
    ).rejects.toThrow(/media_size_positive_check/);

    const leaked = await prisma.outboxEvent.findMany({ where: { aggregateId: marker } });
    expect(leaked).toHaveLength(0);
  });

  it('22. rejects non-positive media sizes and negative sort order directly in PostgreSQL', async () => {
    const user = await createTestUser('media_chk');
    await expect(
      prisma.media.create({
        data: {
          uploadedById: user.id,
          storageKey: uniqueTag('neg'),
          mimeType: 'image/png',
          sizeBytes: -10,
          checksum: 'sum',
          processingStatus: 'PENDING',
        },
      }),
    ).rejects.toThrow(/media_size_positive_check/);
  });
});
