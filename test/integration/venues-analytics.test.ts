import { describe, it, expect } from 'vitest';
import { useCleanDb } from '../helpers/db';
import { createVenue, createReview, createUser, createCity } from '../helpers/factories';
import { venueRatingByCity } from '../../src/venues/analytics';

useCleanDb();

describe('venueRatingByCity', () => {
  it('ranks venues by average rating', async () => {
    const a = await createVenue({ status: 'approved' });
    const b = await createVenue({ status: 'approved' });
    await createReview({ venueId: a, userId: await createUser(), rating: 10 });
    await createReview({ venueId: b, userId: await createUser(), rating: 4 });
    const rows = await venueRatingByCity();
    expect(rows.map((r) => r.avg_rating).sort((x, y) => x - y)).toEqual([4, 10]);
    expect(rows.every((r) => r.rank_in_city >= 1)).toBe(true);
  });

  it('calculates rank within each city', async () => {
    const cityId = await createCity();
    const a = await createVenue({ cityId, status: 'approved' });
    const b = await createVenue({ cityId, status: 'approved' });
    await createReview({ venueId: a, userId: await createUser(), rating: 10 });
    await createReview({ venueId: b, userId: await createUser(), rating: 4 });
    const rows = await venueRatingByCity();
    const byRating = Object.fromEntries(rows.map((r) => [r.avg_rating, r.rank_in_city]));
    expect(byRating[10]).toBe(1);
    expect(byRating[4]).toBe(2);
  });
});