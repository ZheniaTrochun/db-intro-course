import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createCity, createReview, createUser, createVenue, deleteUserSoft } from '../helpers/factories';
import { deleteRejectedVenue, moderateVenue, proposeVenue } from '../../src/venues/service';
import { venueDetails, venuesByCity } from '../../src/venues/repository';
import { ForbiddenError, NotFoundError } from '../../src/shared/errors';

useCleanDb();
const count = async (t: string) => (await rawQuery(`SELECT COUNT(*)::int AS n FROM ${t}`)).rows[0].n;

const bare = (cityId: number, createdBy: number) => ({
  cityId, createdBy, name: 'Bare', description: 'd', address: 'a',
  latitude: 50.4, longitude: 30.5, phone: '+380000000000', website: 'https://x.test',
  typeIds: [] as number[], featureIds: [] as number[], hours: [], menu: [],
});

describe('proposeVenue, other cases', () => {
  it('creates a venue without types, hours and menu, and links features', async () => {
    const cityId = await createCity(), user = await createUser();
    const v = await proposeVenue(bare(cityId, user));
    expect(v?.menuItems).toEqual([]);
    expect(v?.workingHours).toEqual([]);

    const featureId = (await rawQuery("INSERT INTO feature(name) VALUES ('Wi-Fi') RETURNING feature_id")).rows[0].feature_id;
    const withFeature = await proposeVenue({ ...bare(cityId, user), featureIds: [featureId] });
    const links = await rawQuery('SELECT feature_id FROM venue_feature WHERE venue_id = $1', [withFeature!.venueId]);
    expect(links.rows).toEqual([{ feature_id: featureId }]);
  });

  it('unknown city gives NotFoundError and writes nothing', async () => {
    await expect(proposeVenue(bare(9999, await createUser()))).rejects.toBeInstanceOf(NotFoundError);
    expect(await count('venue')).toBe(0);
  });
});

describe('moderateVenue, other cases', () => {
  it('request_changes keeps the venue pending and stores the trimmed note', async () => {
    const moderatorId = await createUser('moderator'), venueId = await createVenue();
    const v = await moderateVenue({ venueId, moderatorId, action: 'request_changes', note: '  add a phone  ' });
    expect(v.status).toBe('pending');
    expect(v.moderationAction.note).toBe('add a phone');
  });

  it('unknown or deleted moderator and unknown venue are rejected', async () => {
    const venueId = await createVenue();
    await expect(moderateVenue({ venueId, moderatorId: 9999, action: 'approve' })).rejects.toBeInstanceOf(NotFoundError);
    const gone = await createUser('moderator');
    await deleteUserSoft(gone);
    await expect(moderateVenue({ venueId, moderatorId: gone, action: 'approve' })).rejects.toBeInstanceOf(ForbiddenError);
    await expect(moderateVenue({ venueId: 9999, moderatorId: await createUser('admin'), action: 'approve' }))
      .rejects.toBeInstanceOf(NotFoundError);
    expect(await count('moderation_action')).toBe(0);
  });
});

describe('deleteRejectedVenue, other cases', () => {
  it('short form (venueId, moderatorId) removes a venue whose review has no comments', async () => {
    const venueId = await createVenue({ status: 'rejected' });
    await createReview({ venueId });
    const res = await deleteRejectedVenue(venueId, await createUser('moderator'));
    expect(res).toEqual({ venueId, photos: 0, reports: 0 });
    expect(await count('venue')).toBe(0);
    expect(await count('review')).toBe(0);
  });

  it('unknown venue gives NotFoundError', async () => {
    await expect(deleteRejectedVenue(9999)).rejects.toBeInstanceOf(NotFoundError);
  });
});

describe('venuesByCity and venueDetails, other cases', () => {
  async function city() {
    const cityId = await createCity();
    for (const [name, status] of [['Beta', 'approved'], ['Alpha', 'approved'], ['Gamma', 'pending']] as const) {
      const id = await createVenue({ cityId, status });
      await rawQuery('UPDATE venue SET name = $1 WHERE venue_id = $2', [name, id]);
    }
    return cityId;
  }

  it('status as a string and sorting by name', async () => {
    const cityId = await city();
    const approved = await venuesByCity(cityId, 'approved');
    expect(approved.total).toBe(2);
    const byName = await venuesByCity(cityId, { sort: 'name', order: 'asc' });
    expect(byName.items.map((v) => v.name)).toEqual(['Alpha', 'Beta', 'Gamma']);
  });

  it('a page past the end still reports the total', async () => {
    const cityId = await city();
    expect(await venuesByCity(cityId, { offset: 10 })).toMatchObject({ total: 3, items: [] });
    expect(await venuesByCity(cityId, { status: 'approved', offset: 10 })).toMatchObject({ total: 2, items: [] });
  });

  it('unknown venue page gives NotFoundError', async () => {
    await expect(venueDetails(9999)).rejects.toBeInstanceOf(NotFoundError);
  });
});
