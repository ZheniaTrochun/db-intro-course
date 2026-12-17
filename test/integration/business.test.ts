import { describe, expect, it } from 'vitest';
import { approveVenueClaim, createPromotion, softDeleteUser } from '../../src/business';
import { ConflictError, ForbiddenError, NotFoundError, ValidationError } from '../../src/shared/errors';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createClaim, createUser, createVenue, createVenueStaff, deleteUserSoft } from '../helpers/factories';

useCleanDb();

const input = (venueId: number, userId: number) => ({
  venueId,
  userId,
  title: 'Shawarma day',
  description: 'Two for one',
  imageUrl: 'https://example.com/a.png',
  startsAt: new Date('2026-01-01T00:00:00Z'),
  endsAt: new Date('2026-01-31T00:00:00Z'),
});

const counts = async () => {
  const p = await rawQuery('SELECT COUNT(*)::int AS n FROM promotion');
  const s = await rawQuery('SELECT COUNT(*)::int AS n FROM promotion_stat');
  return { promotions: p.rows[0].n, stats: s.rows[0].n };
};

describe('createPromotion', () => {
  it('creates a promotion and exactly one stat row for an owner and for a manager', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    const manager = await createUser();
    await createVenueStaff({ venueId, userId: owner, role: 'owner' });
    await createVenueStaff({ venueId, userId: manager, role: 'manager' });

    const a = await createPromotion(input(venueId, owner));
    expect(a.status).toBe('draft');
    expect(a.createdBy).toBe(owner);
    expect(a._type).toBe('featured');
    const o = await createPromotion({ ...input(venueId, owner), type: 'offer' });
    expect(o._type).toBe('offer');
    expect(a.stats).toHaveLength(1);
    expect(a.stats[0].impressions).toBe(0);
    expect(a.stats[0].clicks).toBe(0);

    await createPromotion(input(venueId, manager));
    expect(await counts()).toEqual({ promotions: 3, stats: 3 });
  });

  it('FORBIDDEN: a user who is not staff of the venue creates nothing', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const stranger = await createUser();
    await expect(createPromotion(input(venueId, stranger))).rejects.toBeInstanceOf(ForbiddenError);
    expect(await counts()).toEqual({ promotions: 0, stats: 0 });
  });

  it('FORBIDDEN: a soft-deleted staff member cannot create', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    await createVenueStaff({ venueId, userId: owner });
    await deleteUserSoft(owner);
    await expect(createPromotion(input(venueId, owner))).rejects.toBeInstanceOf(ForbiddenError);
  });

  it('NOT_FOUND: unknown venue and unknown user', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const user = await createUser();
    await expect(createPromotion(input(999999, user))).rejects.toBeInstanceOf(NotFoundError);
    await expect(createPromotion(input(venueId, 999999))).rejects.toBeInstanceOf(NotFoundError);
  });

  it('VALIDATION: endsAt before startsAt does not reach the DB', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    await createVenueStaff({ venueId, userId: owner });
    const bad = { ...input(venueId, owner), endsAt: new Date('2025-12-31T00:00:00Z') };
    await expect(createPromotion(bad)).rejects.toBeInstanceOf(ValidationError);
    expect(await counts()).toEqual({ promotions: 0, stats: 0 });
  });
});

const claimStatus = async (claimId: number) =>
  (await rawQuery('SELECT status, reviewed_by, reviewed_at, review_note FROM venue_claim WHERE venue_claim_id = $1', [claimId])).rows[0];

describe('approveVenueClaim', () => {
  it('approves the claim, makes the claimant an owner and rejects other pending claims', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const otherVenueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const a = await createUser();
    const b = await createUser();
    const claimA = await createClaim({ venueId, claimantId: a });
    const claimB = await createClaim({ venueId, claimantId: b });
    const claimOther = await createClaim({ venueId: otherVenueId, claimantId: b });

    const res = await approveVenueClaim({ claimId: claimA, reviewerId: moderator, note: 'ok' });
    expect(res.rejectedClaims).toBe(1);
    expect(res.ownerId).toBe(a);

    const ca = await claimStatus(claimA);
    expect(ca.status).toBe('approved');
    expect(ca.reviewed_by).toBe(moderator);
    expect(ca.reviewed_at).not.toBeNull();
    expect(ca.review_note).toBe('ok');

    expect((await claimStatus(claimB)).status).toBe('rejected');
    expect((await claimStatus(claimOther)).status).toBe('pending');

    const staff = await rawQuery('SELECT role, added_by FROM venue_staff WHERE venue_id = $1 AND user_id = $2', [venueId, a]);
    expect(staff.rows).toEqual([{ role: 'owner', added_by: moderator }]);
  });

  it('promotes an existing manager to owner without a duplicate row', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const admin = await createUser('admin');
    const user = await createUser();
    await createVenueStaff({ venueId, userId: user, role: 'manager' });
    const claim = await createClaim({ venueId, claimantId: user });

    await approveVenueClaim({ claimId: claim, reviewerId: admin });
    const staff = await rawQuery('SELECT role FROM venue_staff WHERE venue_id = $1', [venueId]);
    expect(staff.rows).toEqual([{ role: 'owner' }]);
  });

  it('CONFLICT: repeated processing', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const claim = await createClaim({ venueId, claimantId: await createUser() });
    await approveVenueClaim({ claimId: claim, reviewerId: moderator });
    await expect(approveVenueClaim({ claimId: claim, reviewerId: moderator })).rejects.toBeInstanceOf(ConflictError);
  });

  it('FORBIDDEN: a regular user cannot process, nothing changes', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const user = await createUser();
    const claim = await createClaim({ venueId, claimantId: await createUser() });
    await expect(approveVenueClaim({ claimId: claim, reviewerId: user })).rejects.toBeInstanceOf(ForbiddenError);
    expect((await claimStatus(claim)).status).toBe('pending');
    expect((await rawQuery('SELECT COUNT(*)::int AS n FROM venue_staff')).rows[0].n).toBe(0);
  });

  it('NOT_FOUND: unknown claim and unknown reviewer (claim stays pending)', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const claim = await createClaim({ venueId, claimantId: await createUser() });
    await expect(approveVenueClaim({ claimId: 999999, reviewerId: moderator })).rejects.toBeInstanceOf(NotFoundError);
    await expect(approveVenueClaim({ claimId: claim, reviewerId: 999999 })).rejects.toBeInstanceOf(NotFoundError);
    expect((await claimStatus(claim)).status).toBe('pending');
  });

  it('CONCURRENCY: two parallel approvals of the same claim, only one wins', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const m1 = await createUser('moderator');
    const m2 = await createUser('moderator');
    const claim = await createClaim({ venueId, claimantId: await createUser() });

    const results = await Promise.allSettled([
      approveVenueClaim({ claimId: claim, reviewerId: m1 }),
      approveVenueClaim({ claimId: claim, reviewerId: m2 }),
    ]);
    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    const failed = results.find((r) => r.status === 'rejected') as PromiseRejectedResult;
    expect(failed.reason).toBeInstanceOf(ConflictError);
    expect((await rawQuery('SELECT COUNT(*)::int AS n FROM venue_staff')).rows[0].n).toBe(1);
  });
});

describe('softDeleteUser', () => {
  it('adds a user_deletion row and keeps the user data', async () => {
    const userId = await createUser();
    const res = await softDeleteUser(userId);
    expect(res.userId).toBe(userId);
    expect(res.deletedAt).toBeInstanceOf(Date);
    expect((await rawQuery('SELECT COUNT(*)::int AS n FROM user_deletion WHERE user_id = $1', [userId])).rows[0].n).toBe(1);
    expect((await rawQuery('SELECT COUNT(*)::int AS n FROM users WHERE user_id = $1', [userId])).rows[0].n).toBe(1);
  });

  it('CONFLICT: repeated deletion', async () => {
    const userId = await createUser();
    await softDeleteUser(userId);
    await expect(softDeleteUser(userId)).rejects.toBeInstanceOf(ConflictError);
  });

  it('NOT_FOUND: unknown user; VALIDATION: bad id', async () => {
    await expect(softDeleteUser(999999)).rejects.toBeInstanceOf(NotFoundError);
    await expect(softDeleteUser(0)).rejects.toBeInstanceOf(ValidationError);
  });
});