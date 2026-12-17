import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createUser, createVenue } from '../helpers/factories';
import { latestVenueReviews, userFavorites } from '../../src/reviews/repository';
import { ValidationError } from '../../src/shared/errors';

useCleanDb();

async function reviewAt(venueId: number, createdAt: string, status: 'visible' | 'hidden' = 'visible'): Promise<number> {
  return (await rawQuery(
    `INSERT INTO review(venue_id, user_id, rating, text, visited_on, status, created_at, updated_at)
     VALUES ($1, $2, 7, 'test', '2026-01-01', $3, $4, $4) RETURNING review_id`,
    [venueId, await createUser(), status, createdAt],
  )).rows[0].review_id;
}

describe('latestVenueReviews', () => {
  it('returns visible reviews of the venue, newest first, with pages', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const ids = [];
    for (const d of ['01', '02', '03', '04']) ids.push(await reviewAt(venueId, `2026-03-${d} 12:00+02`));
    await reviewAt(venueId, '2026-03-05 12:00+02', 'hidden');
    await reviewAt(await createVenue({ status: 'approved' }), '2026-03-06 12:00+02');

    const p1 = await latestVenueReviews(venueId, { limit: 2, offset: 0 });
    const p2 = await latestVenueReviews(venueId, { limit: 2, offset: 2 });
    expect(p1.total).toBe(4);
    expect(p1.items.map((r) => r.reviewId)).toEqual([ids[3], ids[2]]);
    expect(p2.items.map((r) => r.reviewId)).toEqual([ids[1], ids[0]]);
    expect(p1.items[0].author).toMatch(/^User /);
    expect(p1.items[0]).not.toHaveProperty('passHash');
  });

  it('same created_at is ordered by id', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const a = await reviewAt(venueId, '2026-03-01 12:00+02');
    const b = await reviewAt(venueId, '2026-03-01 12:00+02');
    expect((await latestVenueReviews(venueId)).items.map((r) => r.reviewId)).toEqual([b, a]);
  });

  it('bad page parameters do not reach the DB', async () => {
    await expect(latestVenueReviews(1, { limit: 0 })).rejects.toBeInstanceOf(ValidationError);
  });

  it('review whose author row is gone shows no author', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const id = await reviewAt(venueId, '2026-03-01 12:00+02');
    await rawQuery('UPDATE review SET user_id = NULL WHERE review_id = $1', [id]);
    expect((await latestVenueReviews(venueId)).items[0].author).toBeNull();
  });
});

describe('userFavorites', () => {
  it('returns favorite venues of the user, newest first', async () => {
    const userId = await createUser(), other = await createUser();
    const [a, b, c] = [await createVenue({ status: 'approved' }), await createVenue({ status: 'approved' }), await createVenue({ status: 'approved' })];
    await rawQuery(
      `INSERT INTO user_favorite(user_id, venue_id, created_at) VALUES
       ($1, $2, '2026-03-01'), ($1, $3, '2026-03-03'), ($1, $4, '2026-03-02'), ($5, $2, '2026-03-04')`,
      [userId, a, b, c, other],
    );

    const all = await userFavorites(userId);
    expect(all.map((f) => f.venueId)).toEqual([b, c, a]);
    expect(all[0].name).toMatch(/^Venue /);
    expect((await userFavorites(userId, { limit: 1, offset: 1 })).map((f) => f.venueId)).toEqual([c]);
    expect(await userFavorites(await createUser())).toEqual([]);
  });
});
