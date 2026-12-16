CREATE FUNCTION recommend_venues(
    p_now TIMESTAMPTZ,
    p_city_id INT,
    p_latitude FLOAT8,
    p_longitude FLOAT8,
    p_max_distance_km FLOAT8,
    p_max_avg_price NUMERIC,
    p_type_ids INT[],
    p_feature_ids INT[],
    p_user_id INT,
    p_open_only BOOLEAN,
    p_limit INT
)
RETURNS TABLE (
    venue_id INT,
    venue VARCHAR,
    address TEXT,
    distance_km FLOAT8,
    avg_price FLOAT8,
    rating FLOAT8,
    reviews INT,
    score FLOAT8,
    sponsored BOOLEAN
)
LANGUAGE sql
AS $$
WITH moment AS (
  SELECT p_now AT TIME ZONE 'Europe/Kyiv' AS local
),
clock AS (
  SELECT local::time AS t,
         local::date AS today,
         EXTRACT(ISODOW FROM local)::int AS dow,
         EXTRACT(ISODOW FROM local - INTERVAL '1 day')::int AS prev_dow
  FROM moment
),
nearby AS (
  SELECT v.venue_id, v.name AS venue, v.address,
         6371 * 2 * ASIN(SQRT(LEAST(1,
           POWER(SIN(RADIANS(v.latitude - p_latitude) / 2), 2) +
           COS(RADIANS(p_latitude)) * COS(RADIANS(v.latitude)) *
           POWER(SIN(RADIANS(v.longitude - p_longitude) / 2), 2)
         ))) AS distance_km
  FROM venue v
  WHERE v.city_id = p_city_id AND v.status = 'approved'
),
prices AS (
  SELECT venue_id, AVG(price) AS avg_price
  FROM menu_item
  WHERE is_available
  GROUP BY venue_id
),
global_rating AS (
  SELECT COALESCE(AVG(rating), 5.5) AS mean FROM review WHERE status = 'visible'
),
ratings AS (
  SELECT venue_id, COUNT(*) AS reviews, SUM(rating) AS total
  FROM review
  WHERE status = 'visible'
  GROUP BY venue_id
),
liked AS (
  SELECT venue_id FROM user_favorite WHERE user_id = p_user_id
  UNION
  SELECT venue_id FROM review WHERE user_id = p_user_id AND rating >= 8 AND status = 'visible'
),
taste AS (
  SELECT 'type' AS kind, venue_type_id AS tag
  FROM venue_type_assignment WHERE venue_id IN (SELECT venue_id FROM liked)
  UNION
  SELECT 'feature', feature_id
  FROM venue_feature WHERE venue_id IN (SELECT venue_id FROM liked)
),
tags AS (
  SELECT venue_id, 'type' AS kind, venue_type_id AS tag FROM venue_type_assignment
  UNION ALL
  SELECT venue_id, 'feature', feature_id FROM venue_feature
),
matches AS (
  SELECT t.venue_id, COUNT(x.tag)::float8 / COUNT(*) AS share
  FROM tags t
  LEFT JOIN taste x ON x.kind = t.kind AND x.tag = t.tag
  GROUP BY t.venue_id
),
filtered AS (
  SELECT n.venue_id, n.venue, n.address, n.distance_km, p.avg_price,
         COALESCE(r.reviews, 0) AS reviews,
         (COALESCE(r.total, 0) + 5 * g.mean) / (COALESCE(r.reviews, 0) + 5) AS rating,
         COALESCE(m.share, 0) AS taste
  FROM nearby n
  CROSS JOIN global_rating g
  LEFT JOIN prices p ON p.venue_id = n.venue_id
  LEFT JOIN ratings r ON r.venue_id = n.venue_id
  LEFT JOIN matches m ON m.venue_id = n.venue_id
  WHERE n.distance_km <= p_max_distance_km
    AND (p_max_avg_price IS NULL OR p.avg_price <= p_max_avg_price)
    AND (cardinality(p_type_ids) = 0 OR EXISTS (
          SELECT 1 FROM venue_type_assignment a
          WHERE a.venue_id = n.venue_id AND a.venue_type_id = ANY(p_type_ids)))
    AND (SELECT COUNT(*) FROM venue_feature f
         WHERE f.venue_id = n.venue_id AND f.feature_id = ANY(p_feature_ids)) = cardinality(p_feature_ids)
    AND (NOT p_open_only OR EXISTS (
          SELECT 1 FROM working_hours w, clock c
          WHERE w.venue_id = n.venue_id AND (
            (w.weekday = c.dow AND (
              (w.opens_at < w.closes_at AND c.t >= w.opens_at AND c.t < w.closes_at) OR
              (w.opens_at >= w.closes_at AND c.t >= w.opens_at)))
            OR (w.weekday = c.prev_dow AND w.opens_at >= w.closes_at AND c.t < w.closes_at))))
),
scored AS (
  SELECT f.*,
         100 * (
           0.4 * (f.rating / 10) +
           0.3 * (1 - f.distance_km / p_max_distance_km) +
           0.15 * COALESCE(1 - f.avg_price / NULLIF(MAX(f.avg_price) OVER (), 0), 0) +
           0.15 * f.taste
         ) AS score
  FROM filtered f
),
candidates AS (
  SELECT s.venue_id, s.venue, s.address,
         ROUND(s.distance_km::numeric, 2)::float8 AS distance_km,
         ROUND(s.avg_price::numeric, 2)::float8 AS avg_price,
         ROUND(s.rating::numeric, 2)::float8 AS rating,
         s.reviews::int AS reviews,
         ROUND(s.score::numeric, 2)::float8 AS score,
         ad.promotion_id,
         COALESCE(ad.shown_today, 0)::int AS shown_today
  FROM scored s
  LEFT JOIN LATERAL (
    SELECT p.promotion_id, COALESCE(ps.impressions, 0) AS shown_today
    FROM promotion p
    LEFT JOIN promotion_stat ps
      ON ps.promotion_id = p.promotion_id AND ps.stat_date = (SELECT today FROM clock)
    WHERE p.venue_id = s.venue_id AND p.type = 'featured' AND p.status = 'active'
      AND p.starts_at <= p_now AND p.ends_at >= p_now
    ORDER BY shown_today, p.promotion_id
    LIMIT 1
  ) ad ON TRUE
),
ad AS (
  SELECT c.venue_id, c.promotion_id
  FROM candidates c
  WHERE c.promotion_id IS NOT NULL
  ORDER BY c.shown_today, c.score DESC, c.venue_id
  LIMIT 1
),
impression AS (
  INSERT INTO promotion_stat(promotion_id, stat_date, impressions, clicks)
  SELECT a.promotion_id, (p_now AT TIME ZONE 'Europe/Kyiv')::date, 1, 0
  FROM ad a
  ON CONFLICT (promotion_id, stat_date)
  DO UPDATE SET impressions = promotion_stat.impressions + 1
)
SELECT c.venue_id, c.venue, c.address, c.distance_km, c.avg_price, c.rating, c.reviews, c.score,
       a.venue_id IS NOT NULL AS sponsored
FROM candidates c
LEFT JOIN ad a ON a.venue_id = c.venue_id
ORDER BY sponsored DESC, c.score DESC, c.distance_km, c.venue_id
LIMIT p_limit;
$$;