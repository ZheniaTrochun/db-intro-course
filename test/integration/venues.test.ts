import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { createCity, createReview, createUser, createVenue, createVenueType } from '../helpers/factories';
import { proposeVenue, moderateVenue, deleteRejectedVenue } from '../../src/venues/service';
import { venuesByCity, venueDetails } from '../../src/venues/repository';
import { ConflictError, ForeignKeyError, ForbiddenError, ValidationError } from '../../src/shared/errors';

useCleanDb();
const count = async (t: string) => (await rawQuery(`SELECT COUNT(*)::int AS n FROM ${t}`)).rows[0].n;

const base = (cityId: number, createdBy: number, typeIds: number[]) => ({
  cityId, createdBy, name: 'Test', description: 'd', address: 'a',
  latitude: 50.4, longitude: 30.5, phone: '+380000000000', website: 'https://x.test',
  typeIds, featureIds: [] as number[],
  hours: [{ weekday: 1, opensAt: '09:00:00', closesAt: '21:00:00' }],
  menu: [{ name: 'Shawarma', description: 'classic', price: '120.00' }],
});

describe('proposeVenue', () => {
  it('creates a venue with types, hours, and menu', async () => {
    const city = await createCity(), user = await createUser(), type = await createVenueType();
    const v: any = await proposeVenue(base(city, user, [type]));
    expect(v.status).toBe('pending');
    expect(v.menuItems).toHaveLength(1);
    expect(v.workingHours).toHaveLength(1);
  });

  it('ROLLBACK: non-existent type leaves no partial data', async () => {
    const city = await createCity(), user = await createUser();
    await expect(proposeVenue(base(city, user, [9999]))).rejects.toBeInstanceOf(ForeignKeyError);
    expect(await count('venue')).toBe(0);
    expect(await count('menu_item')).toBe(0);
  });

  it('validation: invalid coordinates do not reach the DB', async () => {
    const city = await createCity(), user = await createUser();
    await expect(proposeVenue({ ...base(city, user, []), latitude: 100 })).rejects.toBeInstanceOf(ValidationError);
    expect(await count('venue')).toBe(0);
  });
});

describe('venue moderation and repository', () => {
  it('moderates a pending venue and creates a moderation action', async () => {
    const moderator = await createUser('moderator');
    const venueId = await createVenue({ status: 'pending' });

    const venue = await moderateVenue({
      venueId,
      moderatorId: moderator,
      action: 'approve',
      note: 'Looks good',
    });

    expect(venue?.status).toBe('approved');
    const actions = await rawQuery(
      'SELECT action, note FROM moderation_action WHERE venue_id = $1',
      [venueId],
    );
    expect(actions.rows).toEqual([{ action: 'approve', note: 'Looks good' }]);
  });

  it('rejects repeated moderation and non-moderator actors', async () => {
    const moderator = await createUser('moderator');
    const user = await createUser('user');
    const venueId = await createVenue({ status: 'pending' });

    await moderateVenue({ venueId, moderatorId: moderator, action: 'reject' });
    await expect(
      moderateVenue({ venueId, moderatorId: moderator, action: 'approve' }),
    ).rejects.toBeInstanceOf(ConflictError);

    const secondVenueId = await createVenue({ status: 'pending' });
    await expect(
      moderateVenue({ venueId: secondVenueId, moderatorId: user, action: 'approve' }),
    ).rejects.toBeInstanceOf(ForbiddenError);
  });

  it('allows only one concurrent moderation of a pending venue', async () => {
    const moderator = await createUser('moderator');
    const secondModerator = await createUser('admin');
    const venueId = await createVenue({ status: 'pending' });

    const results = await Promise.allSettled([
      moderateVenue({ venueId, moderatorId: moderator, action: 'approve' }),
      moderateVenue({ venueId, moderatorId: secondModerator, action: 'reject' }),
    ]);

    expect(results.filter((result) => result.status === 'fulfilled')).toHaveLength(1);
    const rejected = results.find((result) => result.status === 'rejected') as PromiseRejectedResult;
    expect(rejected.reason).toBeInstanceOf(ConflictError);
    expect(await count('moderation_action')).toBe(1);
  });

  it('deletes only a rejected venue and rolls back on a pending venue', async () => {
    const moderator = await createUser('moderator');
    const rejectedId = await createVenue({ status: 'rejected' });
    const pendingId = await createVenue({ status: 'pending' });

    await expect(
      deleteRejectedVenue({ venueId: pendingId, moderatorId: moderator }),
    ).rejects.toBeInstanceOf(ConflictError);
    expect(await count('venue')).toBe(2);

    await expect(
      deleteRejectedVenue({ venueId: rejectedId, moderatorId: moderator }),
    ).resolves.toMatchObject({ venueId: rejectedId, photos: 0, reports: 0 });
    expect(await count('venue')).toBe(1);
  });

  it('cleans venue and review photos and reports before deleting a rejected venue', async () => {
    const venueId = await createVenue({ status: 'rejected' });
    const userId = await createUser();
    const reviewId = await createReview({ venueId, userId });
    const commentId = (await rawQuery(
      `INSERT INTO review_comment(review_id, user_id, text)
       VALUES ($1, $2, 'reported comment') RETURNING review_comment_id`,
      [reviewId, userId],
    )).rows[0].review_comment_id;

    await rawQuery(
      `WITH new_photo AS (
         INSERT INTO photo(uploaded_by, url) VALUES ($1, $2) RETURNING photo_id
       )
       INSERT INTO photo_venue(photo_id, venue_id)
       SELECT photo_id, $3 FROM new_photo`,
      [userId, 'https://img.test/venue.jpg', venueId],
    );
    await rawQuery(
      `WITH new_photo AS (
         INSERT INTO photo(uploaded_by, url) VALUES ($1, $2) RETURNING photo_id
       )
       INSERT INTO photo_review(photo_id, review_id)
       SELECT photo_id, $3 FROM new_photo`,
      [userId, 'https://img.test/review.jpg', reviewId],
    );
    await rawQuery(
      `WITH new_report AS (
         INSERT INTO report(reporter_id, reason) VALUES ($1, 'venue issue') RETURNING report_id
       )
       INSERT INTO report_venue(report_id, venue_id)
       SELECT report_id, $2 FROM new_report`,
      [userId, venueId],
    );
    await rawQuery(
      `WITH new_report AS (
         INSERT INTO report(reporter_id, reason) VALUES ($1, 'review issue') RETURNING report_id
       )
       INSERT INTO report_review(report_id, review_id)
       SELECT report_id, $2 FROM new_report`,
      [userId, reviewId],
    );
    await rawQuery(
      `WITH new_report AS (
         INSERT INTO report(reporter_id, reason) VALUES ($1, 'comment issue') RETURNING report_id
       )
       INSERT INTO report_comment(report_id, comment_id)
       SELECT report_id, $2 FROM new_report`,
      [userId, commentId],
    );

    expect(await count('photo')).toBe(2);
    expect(await count('report')).toBe(3);

    await expect(deleteRejectedVenue({ venueId })).resolves.toMatchObject({
      venueId,
      photos: 2,
      reports: 3,
    });
    expect(await count('venue')).toBe(0);
    expect(await count('review')).toBe(0);
    expect(await count('review_comment')).toBe(0);
    expect(await count('photo')).toBe(0);
    expect(await count('report')).toBe(0);
  });

  it('lists venues by city with pagination and loads venue menu', async () => {
    const cityId = await createCity();
    const venueId = await createVenue({ cityId, status: 'approved' });
    await rawQuery(
      `INSERT INTO menu_item(venue_id, name, description, price)
       VALUES ($1, 'Shawarma', 'Classic', '120.00')`,
      [venueId],
    );

    const page = await venuesByCity(cityId, { status: 'approved', limit: 10, offset: 0 });
    expect(page.total).toBe(1);
    expect(page.items[0].venue_id).toBe(venueId);

    const details = await venueDetails(venueId);
    expect(details.menu).toHaveLength(1);
    expect(details.menu[0].name).toBe('Shawarma');
  });
});