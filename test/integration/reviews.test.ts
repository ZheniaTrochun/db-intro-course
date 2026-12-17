import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createUser, createVenue } from '../helpers/factories';
import { createReviewWithPhotos, deleteReview, editReview } from '../../src/reviews/service';
import { ConflictError, ForbiddenError, NotFoundError, ValidationError } from '../../src/shared/errors';

useCleanDb();
const count = async (t: string) => (await rawQuery(`SELECT COUNT(*)::int AS n FROM ${t}`)).rows[0].n;

const input = (venueId: number, userId: number, photoUrls = ['https://img.test/1.jpg', 'https://img.test/2.jpg']) => ({
  venueId, userId, rating: 8, text: 'Смачно', visitedOn: '2026-03-01', photoUrls,
});

async function setup() {
  const venueId = await createVenue({ status: 'approved' });
  const userId = await createUser();
  return { venueId, userId };
}

async function addComment(reviewId: number, userId: number, parentId: number | null = null): Promise<number> {
  return (await rawQuery(
    'INSERT INTO review_comment(review_id, user_id, parent_comment_id, text) VALUES ($1, $2, $3, $4) RETURNING review_comment_id',
    [reviewId, userId, parentId, 'коментар'],
  )).rows[0].review_comment_id;
}

async function report(target: 'review' | 'comment', id: number, reporterId: number) {
  const link = target === 'review' ? 'report_review(report_id, review_id)' : 'report_comment(report_id, comment_id)';
  await rawQuery(
    `WITH r AS (INSERT INTO report(reporter_id, reason) VALUES ($1, 'spam') RETURNING report_id)
     INSERT INTO ${link} SELECT report_id, $2 FROM r`,
    [reporterId, id],
  );
}

describe('createReviewWithPhotos', () => {
  it('creates a review and links its photos', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    expect(r.rating).toBe(8);
    expect(r.photos).toHaveLength(2);
    expect(await count('photo')).toBe(2);
    const links = await rawQuery('SELECT review_id FROM photo_review');
    expect(links.rows.every((l) => l.review_id === r.reviewId)).toBe(true);
  });

  it('ROLLBACK: second review for the same venue keeps no extra photos', async () => {
    const { venueId, userId } = await setup();
    await createReviewWithPhotos(input(venueId, userId));
    await expect(createReviewWithPhotos(input(venueId, userId, ['https://img.test/3.jpg'])))
      .rejects.toBeInstanceOf(ConflictError);
    expect(await count('review')).toBe(1);
    expect(await count('photo')).toBe(2);
  });

  it('does not allow reviews for a venue that is not approved', async () => {
    const venueId = await createVenue({ status: 'pending' });
    await expect(createReviewWithPhotos(input(venueId, await createUser()))).rejects.toBeInstanceOf(ValidationError);
    expect(await count('review')).toBe(0);
    expect(await count('photo')).toBe(0);
  });

  it('rejects unknown venue and deleted user', async () => {
    const { venueId, userId } = await setup();
    await expect(createReviewWithPhotos(input(9999, userId))).rejects.toBeInstanceOf(NotFoundError);
    await rawQuery('INSERT INTO user_deletion(user_id) VALUES ($1)', [userId]);
    await expect(createReviewWithPhotos(input(venueId, userId))).rejects.toBeInstanceOf(ForbiddenError);
    expect(await count('review')).toBe(0);
  });

  it('review without photos is fine, unknown author is not', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId, []));
    expect(r.photos).toEqual([]);
    expect(await count('photo')).toBe(0);
    await expect(createReviewWithPhotos(input(venueId, 9999))).rejects.toBeInstanceOf(NotFoundError);
    expect(await count('review')).toBe(1);
  });
});

describe('editReview', () => {
  it('updates the review when the version matches', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    const e = await editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, rating: 3, text: 'Вже не те' });
    expect(e?.rating).toBe(3);
    expect(e?.text).toBe('Вже не те');
    expect(e!.updatedAt.getTime()).toBeGreaterThanOrEqual(r.updatedAt.getTime());
  });

  it('CONFLICT: stale version does not overwrite the newer edit', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    await editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, rating: 5 });
    await expect(editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, rating: 1 }))
      .rejects.toBeInstanceOf(ConflictError);
    expect((await rawQuery('SELECT rating FROM review WHERE review_id = $1', [r.reviewId])).rows[0].rating).toBe(5);
  });

  it('CONFLICT: two parallel edits with the same version, only one wins', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    const results = await Promise.allSettled([2, 9].map((rating) =>
      editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, rating })));
    expect(results.filter((x) => x.status === 'fulfilled')).toHaveLength(1);
    const failed = results.find((x) => x.status === 'rejected') as PromiseRejectedResult;
    expect(failed.reason).toBeInstanceOf(ConflictError);
  });

  it('only the author can edit', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    await expect(editReview({ reviewId: r.reviewId, userId: await createUser(), expectedUpdatedAt: r.updatedAt, rating: 1 }))
      .rejects.toBeInstanceOf(ForbiddenError);
    await expect(editReview({ reviewId: 9999, userId, expectedUpdatedAt: r.updatedAt, rating: 1 }))
      .rejects.toBeInstanceOf(NotFoundError);
  });

  it('changes only the passed fields', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    const e = await editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, visitedOn: '2026-02-01' });
    expect(e?.visitedOn).toBe('2026-02-01');
    expect(e?.rating).toBe(8);
    expect(e?.text).toBe('Смачно');
  });

  it('a review hidden by a moderator cannot be edited', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    await rawQuery("UPDATE review SET status = 'hidden' WHERE review_id = $1", [r.reviewId]);
    await expect(editReview({ reviewId: r.reviewId, userId, expectedUpdatedAt: r.updatedAt, text: 'нове' }))
      .rejects.toBeInstanceOf(ForbiddenError);
  });
});

describe('deleteReview', () => {
  it('removes comments, photos and reports of the review and nothing else', async () => {
    const { venueId, userId } = await setup();
    const other = await createUser();
    const r = await createReviewWithPhotos(input(venueId, userId));
    const keep = await createReviewWithPhotos(input(venueId, other, ['https://img.test/keep.jpg']));
    const c1 = await addComment(r.reviewId, other);
    await addComment(r.reviewId, userId, c1);
    await report('review', r.reviewId, other);
    await report('comment', c1, userId);
    await report('review', keep.reviewId, userId);

    const res = await deleteReview({ reviewId: r.reviewId, userId });
    expect(res).toEqual({ reviewId: r.reviewId, comments: 2, photos: 2, reports: 2 });
    expect(await count('review')).toBe(1);
    expect(await count('review_comment')).toBe(0);
    expect(await count('photo')).toBe(1);
    expect(await count('report')).toBe(1);
    expect(await count('report_review')).toBe(1);
  });

  it('a stranger cannot delete, a moderator can', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId));
    await expect(deleteReview({ reviewId: r.reviewId, userId: await createUser() })).rejects.toBeInstanceOf(ForbiddenError);
    expect(await count('review')).toBe(1);
    await deleteReview({ reviewId: r.reviewId, userId: await createUser('moderator') });
    expect(await count('review')).toBe(0);
    expect(await count('photo')).toBe(0);
  });

  it('unknown review gives NotFoundError', async () => {
    await expect(deleteReview({ reviewId: 9999, userId: await createUser() })).rejects.toBeInstanceOf(NotFoundError);
  });

  it('a review without photos, comments and reports is deleted too', async () => {
    const { venueId, userId } = await setup();
    const r = await createReviewWithPhotos(input(venueId, userId, []));
    expect(await deleteReview({ reviewId: r.reviewId, userId })).toEqual({ reviewId: r.reviewId, comments: 0, photos: 0, reports: 0 });
    expect(await count('review')).toBe(0);
  });
});
