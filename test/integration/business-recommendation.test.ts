import { describe, expect, it } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createCity, createPromotionRow, createVenue } from '../helpers/factories';
import { recommendVenues } from '../../src/business';

useCleanDb();

const where = (cityId: number) => ({ cityId, latitude: 50.45, longitude: 30.52 });

describe('recommendVenues', () => {
  it('returns only venues open at the given moment, including overnight hours', async () => {
    const cityId = await createCity();
    const night = await createVenue({ cityId, status: 'approved' });
    const day = await createVenue({ cityId, status: 'approved' });
    await rawQuery(
      `INSERT INTO working_hours(venue_id, weekday, opens_at, closes_at)
       VALUES ($1, 1, '18:00', '03:00'), ($2, 2, '09:00', '18:00')`,
      [night, day],
    );

    const result = await recommendVenues({ ...where(cityId), now: new Date('2026-12-15T01:00:00+02:00') });

    expect(result.map((v) => v.venue_id)).toEqual([night]);
  });

  it('puts a featured venue first and counts the impression', async () => {
    const cityId = await createCity();
    await createVenue({ cityId, status: 'approved' });
    const promoted = await createVenue({ cityId, status: 'approved' });
    const promotionId = await createPromotionRow({ venueId: promoted });
    await rawQuery(`UPDATE promotion SET type = 'featured' WHERE promotion_id = $1`, [promotionId]);

    const [first] = await recommendVenues({ ...where(cityId), openOnly: false });
    await recommendVenues({ ...where(cityId), openOnly: false });

    expect(first).toMatchObject({ venue_id: promoted, sponsored: true });
    const { rows } = await rawQuery('SELECT impressions FROM promotion_stat WHERE promotion_id = $1', [promotionId]);
    expect(rows).toEqual([{ impressions: 2 }]);
  });

  it('filters by budget', async () => {
    const cityId = await createCity();
    const cheap = await createVenue({ cityId, status: 'approved' });
    const pricey = await createVenue({ cityId, status: 'approved' });
    await rawQuery(
      `INSERT INTO menu_item(venue_id, name, description, price)
       VALUES ($1, 'a', 'a', 100), ($2, 'b', 'b', 300)`,
      [cheap, pricey],
    );

    const result = await recommendVenues({ ...where(cityId), openOnly: false, maxAvgPrice: 150 });

    expect(result.map((v) => v.venue_id)).toEqual([cheap]);
  });
});