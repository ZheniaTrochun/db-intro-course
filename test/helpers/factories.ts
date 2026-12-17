import { rawQuery } from './db';

let seq = 0;
const n = () => ++seq;
const id = async (sql: string, p: unknown[]) => (await rawQuery(sql, p)).rows[0] as Record<string, number>;

export async function createCity(name = `City ${n()}`): Promise<number> {
  return (await id('INSERT INTO city(name, region) VALUES ($1, $2) RETURNING city_id', [name, 'Region'])).city_id;
}

export async function createUser(role: 'user' | 'moderator' | 'admin' = 'user'): Promise<number> {
  const i = n();
  return (await id(
    'INSERT INTO users(email, pass_hash, display_name, role) VALUES ($1, $2, $3, $4) RETURNING user_id',
    [`user${i}@test.local`, 'hash', `User ${i}`, role],
  )).user_id;
}

export async function createVenueType(name = `Type ${n()}`): Promise<number> {
  return (await id('INSERT INTO venue_type(name) VALUES ($1) RETURNING venue_type_id', [name])).venue_type_id;
}

export async function createVenue(o: { cityId?: number; status?: 'pending' | 'approved' | 'rejected'; createdBy?: number | null } = {}): Promise<number> {
  const i = n();
  const cityId = o.cityId ?? (await createCity());
  return (await id(
    `INSERT INTO venue(city_id, created_by, status, name, description, address, latitude, longitude, phone_number, website)
     VALUES ($1, $2, $3, $4, 'test', $5, 50.45, 30.52, '+380000000000', 'https://example.com') RETURNING venue_id`,
    [cityId, o.createdBy ?? null, o.status ?? 'pending', `Venue ${i}`, `Street ${i}`],
  )).venue_id;
}

export async function createReview(o: { venueId?: number; userId?: number; rating?: number } = {}): Promise<number> {
  const venueId = o.venueId ?? (await createVenue({ status: 'approved' }));
  const userId = o.userId ?? (await createUser());
  return (await id(
    `INSERT INTO review(venue_id, user_id, rating, text, visited_on) VALUES ($1, $2, $3, 'test', '2026-01-01') RETURNING review_id`,
    [venueId, userId, o.rating ?? 8],
  )).review_id;
}

export async function createVenueStaff(o: { venueId: number; userId: number; role?: 'owner' | 'manager' }): Promise<void> {
  await rawQuery('INSERT INTO venue_staff(venue_id, user_id, role) VALUES ($1, $2, $3)', [o.venueId, o.userId, o.role ?? 'owner']);
}

export async function deleteUserSoft(userId: number): Promise<void> {
  await rawQuery('INSERT INTO user_deletion(user_id, deleted_at) VALUES ($1, NOW())', [userId]);
}

export async function createClaim(o: { venueId: number; claimantId: number; status?: 'pending' | 'approved' | 'rejected' }): Promise<number> {
  return (await id(
    `INSERT INTO venue_claim(venue_id, claimant_id, contact_info, evidence, status)
     VALUES ($1, $2, 'contact', 'evidence', $3) RETURNING venue_claim_id`,
    [o.venueId, o.claimantId, o.status ?? 'pending'],
  )).venue_claim_id;
}

export async function createPromotionRow(o: {
  venueId: number;
  status?: 'draft' | 'pending' | 'active' | 'ended' | 'rejected';
  startOffsetDays?: number;
  endOffsetDays?: number;
  title?: string;
}): Promise<number> {
  const i = n();
  return (await id(
    `INSERT INTO promotion(venue_id, status, title, description, image_url, starts_at, ends_at)
     VALUES ($1, $2, $3, 'desc', 'https://example.com/p.png',
             NOW() + ($4 || ' days')::interval, NOW() + ($5 || ' days')::interval)
     RETURNING promotion_id`,
    [o.venueId, o.status ?? 'active', o.title ?? `Promo ${i}`, String(o.startOffsetDays ?? -1), String(o.endOffsetDays ?? 1)],
  )).promotion_id;
}

export async function createPromotionStat(o: { promotionId: number; impressions: number; clicks: number; daysAgo?: number }): Promise<void> {
  await rawQuery(
    `INSERT INTO promotion_stat(promotion_id, stat_date, impressions, clicks)
     VALUES ($1, CURRENT_DATE - $2::int, $3, $4)`,
    [o.promotionId, o.daysAgo ?? 0, o.impressions, o.clicks],
  );
}