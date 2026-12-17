import { sql } from '../shared/sql';

export interface VenueRank { city: string; venue: string; avg_rating: number; reviews: number; rank_in_city: number }

export const venueRatingByCity = () => sql<VenueRank>(`
  WITH stats AS (
    SELECT v.venue_id, v.name AS venue, c.name AS city,
           ROUND(AVG(r.rating)::numeric, 2)::float AS avg_rating,
           COUNT(r.review_id)::int AS reviews
    FROM venue v
    JOIN city c ON c.city_id = v.city_id
    JOIN review r ON r.venue_id = v.venue_id AND r.status = 'visible'
    WHERE v.status = 'approved'
    GROUP BY v.venue_id, v.name, c.name
  )
  SELECT city, venue, avg_rating, reviews,
         RANK() OVER (PARTITION BY city ORDER BY avg_rating DESC)::int AS rank_in_city
  FROM stats
  ORDER BY city, rank_in_city`);