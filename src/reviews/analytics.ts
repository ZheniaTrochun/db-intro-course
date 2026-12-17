import { sql } from '../shared/sql';

export interface MonthlyRating {
  venue_id: number; venue: string; month: string;
  reviews: number; avg_rating: number; prev_avg: number | null; change: number | null;
}

export const monthlyRatingTrend = (venueId?: number) => sql<MonthlyRating>(`
  WITH monthly AS (
    SELECT r.venue_id, v.name AS venue,
           DATE_TRUNC('month', r.created_at AT TIME ZONE 'Europe/Kyiv') AS month_start,
           COUNT(*)::int AS reviews,
           ROUND(AVG(r.rating)::numeric, 2) AS avg_rating
    FROM review r
    JOIN venue v ON v.venue_id = r.venue_id
    WHERE r.status = 'visible' AND v.status = 'approved'
      AND ($1::int IS NULL OR r.venue_id = $1::int)
    GROUP BY r.venue_id, v.name, month_start
  )
  SELECT venue_id, venue, TO_CHAR(month_start, 'YYYY-MM') AS month, reviews,
         avg_rating::float AS avg_rating,
         (LAG(avg_rating) OVER w)::float AS prev_avg,
         (avg_rating - LAG(avg_rating) OVER w)::float AS change
  FROM monthly
  WINDOW w AS (PARTITION BY venue_id ORDER BY month_start)
  ORDER BY venue_id, month_start`, [venueId ?? null]);
