import { sql } from '../shared/sql';
import { ForbiddenError, NotFoundError } from '../shared/errors';
import { RecommendInput, validateRecommendInput } from './validators';

export interface RecommendedVenue {
  venue_id: number;
  venue: string;
  address: string;
  distance_km: number;
  avg_price: number | null;
  rating: number;
  reviews: number;
  score: number;
  sponsored: boolean;
}

async function assertUser(userId: number): Promise<void> {
  const [user] = await sql<{ deleted: boolean }>(
    `SELECT d.user_id IS NOT NULL AS deleted
     FROM users u LEFT JOIN user_deletion d ON d.user_id = u.user_id
     WHERE u.user_id = $1`,
    [userId],
  );
  if (!user) throw new NotFoundError(`Користувача ${userId} не знайдено`);
  if (user.deleted) throw new ForbiddenError(`Користувач ${userId} видалений`);
}

export async function recommendVenues(input: RecommendInput): Promise<RecommendedVenue[]> {
  validateRecommendInput(input);
  if (input.userId !== undefined) await assertUser(input.userId);

  return sql<RecommendedVenue>('SELECT * FROM recommend_venues($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)', [
    input.now ?? new Date(),
    input.cityId,
    input.latitude,
    input.longitude,
    input.maxDistanceKm ?? 5,
    input.maxAvgPrice ?? null,
    input.typeIds ?? [],
    [...new Set(input.featureIds ?? [])],
    input.userId ?? null,
    input.openOnly ?? true,
    input.limit ?? 5,
  ]);
}