import { sql } from '../shared/sql';
import { ValidationError } from '../shared/errors';

export interface VenueCtr {
  venue_id: number;
  venue: string;
  impressions: number;
  clicks: number;
  ctr: number;
  ctr_rank: number;
}

export async function promotionCtrByVenue(minImpressions = 100): Promise<VenueCtr[]> {
  if (!Number.isInteger(minImpressions) || minImpressions < 0)
    throw new ValidationError('minImpressions must be a non-negative integer');

  return sql<VenueCtr>(
    `WITH per_venue AS (
       SELECT v.venue_id, v.name AS venue,
              SUM(ps.impressions) AS impressions,
              SUM(ps.clicks)      AS clicks
       FROM promotion_stat ps
       JOIN promotion p ON p.promotion_id = ps.promotion_id
       JOIN venue v     ON v.venue_id = p.venue_id
       WHERE v.status = 'approved'
       GROUP BY v.venue_id, v.name
       HAVING SUM(ps.impressions) >= $1
     ),
     with_ctr AS (
       SELECT venue_id, venue, impressions, clicks,
              ROUND(clicks::numeric / NULLIF(impressions, 0), 4) AS ctr
       FROM per_venue
     )
     SELECT venue_id, venue,
            impressions::int AS impressions,
            clicks::int AS clicks,
            COALESCE(ctr, 0)::float8 AS ctr,
            RANK() OVER (ORDER BY ctr DESC NULLS LAST)::int AS ctr_rank
     FROM with_ctr
     ORDER BY ctr_rank, venue`,
    [minImpressions],
  );
}