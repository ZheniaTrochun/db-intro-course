import { describe, expect, it } from 'vitest';
import { endExpiredPromotions, reviewPromotion, submitPromotion } from '../../src/business';
import { ConflictError, ForbiddenError, NotFoundError, ValidationError } from '../../src/shared/errors';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createPromotionRow, createUser, createVenue, createVenueStaff, deleteUserSoft } from '../helpers/factories';

useCleanDb();

const statusOf = async (id: number) =>
  (await rawQuery('SELECT status FROM promotion WHERE promotion_id = $1', [id])).rows[0].status;

describe('submitPromotion', () => {
  it('moves a draft to pending for venue staff', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    await createVenueStaff({ venueId, userId: owner });
    const promotionId = await createPromotionRow({ venueId, status: 'draft' });

    const result = await submitPromotion({ promotionId, userId: owner });
    expect(result?.status).toBe('pending');
  });

  it('FORBIDDEN: a stranger cannot submit', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const stranger = await createUser();
    const promotionId = await createPromotionRow({ venueId, status: 'draft' });

    await expect(submitPromotion({ promotionId, userId: stranger })).rejects.toBeInstanceOf(ForbiddenError);
    expect(await statusOf(promotionId)).toBe('draft');
  });

  it('FORBIDDEN: a soft-deleted staff member cannot submit', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    await createVenueStaff({ venueId, userId: owner });
    await deleteUserSoft(owner);
    const promotionId = await createPromotionRow({ venueId, status: 'draft' });

    await expect(submitPromotion({ promotionId, userId: owner })).rejects.toBeInstanceOf(ForbiddenError);
  });

  it('CONFLICT: only a draft can be submitted', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const owner = await createUser();
    await createVenueStaff({ venueId, userId: owner });
    const promotionId = await createPromotionRow({ venueId, status: 'active' });

    await expect(submitPromotion({ promotionId, userId: owner })).rejects.toBeInstanceOf(ConflictError);
  });

  it('NOT_FOUND and VALIDATION', async () => {
    const owner = await createUser();
    await expect(submitPromotion({ promotionId: 9999, userId: owner })).rejects.toBeInstanceOf(NotFoundError);
    await expect(submitPromotion({ promotionId: 0, userId: owner })).rejects.toBeInstanceOf(ValidationError);
  });
});

describe('reviewPromotion', () => {
  it('approves a pending promotion and stores the reviewer', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const promotionId = await createPromotionRow({ venueId, status: 'pending', startOffsetDays: -1, endOffsetDays: 5 });

    const result = await reviewPromotion({ promotionId, reviewerId: moderator, decision: 'approve', note: 'ok' });
    expect(result?.status).toBe('active');
    expect(result?.reviewedBy).toBe(moderator);
    expect(result?.reviewNote).toBe('ok');
  });

  it('rejects a pending promotion with a note', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const admin = await createUser('admin');
    const promotionId = await createPromotionRow({ venueId, status: 'pending' });

    const result = await reviewPromotion({ promotionId, reviewerId: admin, decision: 'reject', note: 'bad image' });
    expect(result?.status).toBe('rejected');
  });

  it('VALIDATION: rejection needs a note', async () => {
    const moderator = await createUser('moderator');
    await expect(
      reviewPromotion({ promotionId: 1, reviewerId: moderator, decision: 'reject' }),
    ).rejects.toBeInstanceOf(ValidationError);
  });

  it('FORBIDDEN: a regular user cannot review', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const user = await createUser();
    const promotionId = await createPromotionRow({ venueId, status: 'pending' });

    await expect(
      reviewPromotion({ promotionId, reviewerId: user, decision: 'approve' }),
    ).rejects.toBeInstanceOf(ForbiddenError);
    expect(await statusOf(promotionId)).toBe('pending');
  });

  it('CONFLICT: a promotion that is not pending cannot be reviewed', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const promotionId = await createPromotionRow({ venueId, status: 'draft' });

    await expect(
      reviewPromotion({ promotionId, reviewerId: moderator, decision: 'approve' }),
    ).rejects.toBeInstanceOf(ConflictError);
  });

  it('FORBIDDEN: the trigger blocks activation for a venue that is not approved', async () => {
    const venueId = await createVenue({ status: 'pending' });
    const moderator = await createUser('moderator');
    const promotionId = await createPromotionRow({ venueId, status: 'pending' });

    await expect(
      reviewPromotion({ promotionId, reviewerId: moderator, decision: 'approve' }),
    ).rejects.toBeInstanceOf(ForbiddenError);
    expect(await statusOf(promotionId)).toBe('pending');
  });

  it('only one of two concurrent reviews wins', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const m1 = await createUser('moderator');
    const m2 = await createUser('moderator');
    const promotionId = await createPromotionRow({ venueId, status: 'pending' });

    const results = await Promise.allSettled([
      reviewPromotion({ promotionId, reviewerId: m1, decision: 'approve' }),
      reviewPromotion({ promotionId, reviewerId: m2, decision: 'reject', note: 'no' }),
    ]);
    expect(results.filter((r) => r.status === 'fulfilled')).toHaveLength(1);
    const failed = results.find((r) => r.status === 'rejected') as PromiseRejectedResult;
    expect(failed.reason).toBeInstanceOf(ConflictError);
  });
});

describe('status transition trigger', () => {
  it('rejects forbidden transitions made with raw SQL', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const promotionId = await createPromotionRow({ venueId, status: 'draft' });

    await expect(rawQuery("UPDATE promotion SET status = 'active' WHERE promotion_id = $1", [promotionId]))
      .rejects.toThrow(/Invalid promotion status transition/);
    await expect(rawQuery("UPDATE promotion SET status = 'ended' WHERE promotion_id = $1", [promotionId]))
      .rejects.toThrow(/Invalid promotion status transition/);
  });

  it('clears review data when a rejected promotion goes back to draft', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const moderator = await createUser('moderator');
    const promotionId = await createPromotionRow({ venueId, status: 'pending' });
    await reviewPromotion({ promotionId, reviewerId: moderator, decision: 'reject', note: 'fix' });

    await rawQuery("UPDATE promotion SET status = 'draft' WHERE promotion_id = $1", [promotionId]);
    const row = (await rawQuery('SELECT status, reviewed_by, reviewed_at, review_note FROM promotion WHERE promotion_id = $1', [promotionId])).rows[0];
    expect(row).toEqual({ status: 'draft', reviewed_by: null, reviewed_at: null, review_note: null });
  });
});

describe('endExpiredPromotions', () => {
  it('ends only active promotions whose end date has passed', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const expired = await createPromotionRow({ venueId, status: 'active', startOffsetDays: -10, endOffsetDays: -1 });
    const running = await createPromotionRow({ venueId, status: 'active', startOffsetDays: -1, endOffsetDays: 5 });
    const draft = await createPromotionRow({ venueId, status: 'draft', startOffsetDays: -10, endOffsetDays: -1 });

    expect(await endExpiredPromotions()).toBe(1);
    expect(await statusOf(expired)).toBe('ended');
    expect(await statusOf(running)).toBe('active');
    expect(await statusOf(draft)).toBe('draft');
    expect(await endExpiredPromotions()).toBe(0);
  });
});