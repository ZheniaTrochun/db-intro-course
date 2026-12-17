import { describe, expect, it } from 'vitest';
import { activePromotionsByCity, venueStaff } from '../../src/business';
import { NotFoundError, ValidationError } from '../../src/shared/errors';
import { useCleanDb } from '../helpers/db';
import {
  createCity, createPromotionRow, createUser, createVenue, createVenueStaff, deleteUserSoft,
} from '../helpers/factories';

useCleanDb();

describe('activePromotionsByCity', () => {
  it('returns only active, in-date promotions of approved venues in the city, newest first, with pages', async () => {
    const cityId = await createCity();
    const otherCity = await createCity();
    const venue = await createVenue({ cityId, status: 'approved' });
    const pending = await createVenue({ cityId, status: 'pending' });
    const otherVenue = await createVenue({ cityId: otherCity, status: 'approved' });

    const p1 = await createPromotionRow({ venueId: venue, startOffsetDays: -3 });
    const p2 = await createPromotionRow({ venueId: venue, startOffsetDays: -2 });
    const p3 = await createPromotionRow({ venueId: venue, startOffsetDays: -1 });
    await createPromotionRow({ venueId: venue, status: 'draft' });
    await createPromotionRow({ venueId: venue, startOffsetDays: 1, endOffsetDays: 5 });
    await createPromotionRow({ venueId: venue, startOffsetDays: -5, endOffsetDays: -1 });
    await createPromotionRow({ venueId: pending });
    await createPromotionRow({ venueId: otherVenue });

    const all = await activePromotionsByCity(cityId);
    expect(all.total).toBe(3);
    expect(all.items.map((i) => i.promotion_id)).toEqual([p3, p2, p1]);

    const page2 = await activePromotionsByCity(cityId, { limit: 2, offset: 2 });
    expect(page2.total).toBe(3);
    expect(page2.items.map((i) => i.promotion_id)).toEqual([p1]);

    const beyond = await activePromotionsByCity(cityId, { limit: 2, offset: 10 });
    expect(beyond.total).toBe(3);
    expect(beyond.items).toEqual([]);
  });

  it('VALIDATION: bad limit and bad city id do not reach the DB', async () => {
    await expect(activePromotionsByCity(1, { limit: 0 })).rejects.toBeInstanceOf(ValidationError);
    await expect(activePromotionsByCity(1, { limit: 51 })).rejects.toBeInstanceOf(ValidationError);
    await expect(activePromotionsByCity(0)).rejects.toBeInstanceOf(ValidationError);
  });
});

describe('venueStaff', () => {
  it('returns staff without sensitive data, owner first, excluding soft-deleted users', async () => {
    const venueId = await createVenue({ status: 'approved' });
    const manager = await createUser();
    const owner = await createUser();
    const gone = await createUser();
    await createVenueStaff({ venueId, userId: manager, role: 'manager' });
    await createVenueStaff({ venueId, userId: owner, role: 'owner' });
    await createVenueStaff({ venueId, userId: gone, role: 'manager' });
    await deleteUserSoft(gone);

    const staff = await venueStaff(venueId);
    expect(staff.map((s) => s.user_id)).toEqual([owner, manager]);
    expect(Object.keys(staff[0]).sort()).toEqual(['added_at', 'display_name', 'role', 'user_id']);
  });

  it('NOT_FOUND for an unknown venue, empty list for a venue without staff', async () => {
    await expect(venueStaff(999999)).rejects.toBeInstanceOf(NotFoundError);
    const venueId = await createVenue({ status: 'approved' });
    expect(await venueStaff(venueId)).toEqual([]);
  });
});