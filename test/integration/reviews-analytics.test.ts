import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createUser, createVenue } from '../helpers/factories';
import { monthlyRatingTrend } from '../../src/reviews/analytics';

useCleanDb();

async function reviewAt(venueId: number, rating: number, createdAt: string, status: 'visible' | 'hidden' = 'visible') {
  await rawQuery(
    `INSERT INTO review(venue_id, user_id, rating, text, visited_on, status, created_at, updated_at)
     VALUES ($1, $2, $3, 'test', '2026-01-01', $4, $5, $5)`,
    [venueId, await createUser(), rating, status, createdAt],
  );
}

const pick = (rows: Awaited<ReturnType<typeof monthlyRatingTrend>>, venueId: number) =>
  rows.filter((r) => r.venue_id === venueId).map(({ month, reviews, avg_rating, prev_avg, change }) => ({ month, reviews, avg_rating, prev_avg, change }));

describe('monthlyRatingTrend', () => {
  it('averages by month and compares with the previous month', async () => {
    const v = await createVenue({ status: 'approved' });
    await reviewAt(v, 8, '2026-01-10 12:00+02');
    await reviewAt(v, 10, '2026-01-20 12:00+02');
    await reviewAt(v, 6, '2026-02-05 12:00+02');
    await reviewAt(v, 7, '2026-03-05 12:00+02');
    await reviewAt(v, 1, '2026-03-06 12:00+02', 'hidden');

    expect(pick(await monthlyRatingTrend(), v)).toEqual([
      { month: '2026-01', reviews: 2, avg_rating: 9, prev_avg: null, change: null },
      { month: '2026-02', reviews: 1, avg_rating: 6, prev_avg: 9, change: -3 },
      { month: '2026-03', reviews: 1, avg_rating: 7, prev_avg: 6, change: 1 },
    ]);
  });

  it('LAG does not cross venues and the filter works', async () => {
    const a = await createVenue({ status: 'approved' }), b = await createVenue({ status: 'approved' });
    await reviewAt(a, 4, '2026-01-10 12:00+02');
    await reviewAt(b, 9, '2026-02-10 12:00+02');
    await reviewAt(await createVenue({ status: 'pending' }), 5, '2026-02-10 12:00+02');

    const all = await monthlyRatingTrend();
    expect(all).toHaveLength(2);
    expect(pick(all, b)[0].prev_avg).toBeNull();
    expect((await monthlyRatingTrend(a)).map((r) => r.venue_id)).toEqual([a]);
  });

  it('month is taken in Kyiv time', async () => {
    const v = await createVenue({ status: 'approved' });
    await reviewAt(v, 5, '2026-02-01 00:30+02');
    expect((await monthlyRatingTrend(v))[0].month).toBe('2026-02');
  });
});
