import { sql } from '../shared/sql';
import { NotFoundError, ValidationError } from '../shared/errors';
import { Page, validatePage } from '../reviews/validators';
import { validateVenueId } from './validators';

export interface ActivePromotion {
  promotion_id: number;
  title: string;
  description: string;
  image_url: string;
  type: 'featured' | 'offer';
  starts_at: Date;
  ends_at: Date;
  venue_id: number;
  venue: string;
}

export async function activePromotionsByCity(cityId: number, page: Page = {}) {
  if (!Number.isInteger(cityId) || cityId < 1) throw new ValidationError('cityId must be a positive integer');
  const { limit, offset } = validatePage(page);

  const rows = await sql<ActivePromotion & { total: number }>(
    `SELECT p.promotion_id, p.title, p.description, p.image_url, p.type,
            p.starts_at, p.ends_at, v.venue_id, v.name AS venue,
            COUNT(*) OVER()::int AS total
     FROM promotion p
     JOIN venue v ON v.venue_id = p.venue_id
     WHERE v.city_id = $1
       AND v.status = 'approved'
       AND p.status = 'active'
       AND p.starts_at <= NOW() AND p.ends_at >= NOW()
     ORDER BY p.starts_at DESC, p.promotion_id DESC
     LIMIT $2 OFFSET $3`,
    [cityId, limit, offset],
  );

  let total = rows[0]?.total;
  if (total === undefined) {
    const [{ n }] = await sql<{ n: number }>(
      `SELECT COUNT(*)::int AS n
       FROM promotion p JOIN venue v ON v.venue_id = p.venue_id
       WHERE v.city_id = $1 AND v.status = 'approved' AND p.status = 'active'
         AND p.starts_at <= NOW() AND p.ends_at >= NOW()`,
      [cityId],
    );
    total = n;
  }

  const items = rows.map(({ total: _t, ...item }) => item);
  return { total, limit, offset, items };
}

export interface StaffMember {
  user_id: number;
  display_name: string;
  role: 'owner' | 'manager';
  added_at: Date;
}

export async function venueStaff(venueId: number): Promise<StaffMember[]> {
  validateVenueId(venueId);

  const venue = await sql<{ venue_id: number }>('SELECT venue_id FROM venue WHERE venue_id = $1', [venueId]);
  if (venue.length === 0) throw new NotFoundError(`Заклад ${venueId} не знайдено`);

  return sql<StaffMember>(
    `SELECT u.user_id, u.display_name, s.role, s.added_at
     FROM venue_staff s
     JOIN users u ON u.user_id = s.user_id
     LEFT JOIN user_deletion d ON d.user_id = u.user_id
     WHERE s.venue_id = $1 AND d.user_id IS NULL
     ORDER BY (s.role = 'owner') DESC, s.added_at, u.user_id`,
    [venueId],
  );
}