import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';

useCleanDb();

describe('002_add_indexes', () => {
  it('adds 5 indexes on top of the 31 for PK and UNIQUE', async () => {
    const own = await rawQuery(
      `SELECT indexname FROM pg_indexes WHERE schemaname = 'public' AND indexname LIKE 'idx\\_%' ORDER BY indexname`,
    );
    expect(own.rows.map((r) => r.indexname)).toEqual([
      'idx_photo_review_review',
      'idx_promotion_venue',
      'idx_review_comment_review',
      'idx_review_venue_visible_recent',
      'idx_venue_city_status',
    ]);
    const all = await rawQuery(
      `SELECT COUNT(*)::int AS n FROM pg_indexes WHERE schemaname = 'public' AND tablename <> 'schema_migrations'`,
    );
    expect(all.rows[0].n).toBe(36);
  });

  it('latest visible reviews can be read from the partial index without a sort', async () => {
    const res = (await rawQuery(
      `SET enable_seqscan = off;
       EXPLAIN SELECT review_id FROM review WHERE venue_id = 1 AND status = 'visible'
       ORDER BY created_at DESC, review_id DESC LIMIT 3;
       RESET enable_seqscan;`,
    )) as unknown as { rows: Record<string, string>[] }[];
    const plan = res[1].rows.map((r) => r['QUERY PLAN']).join('\n');
    expect(plan).toContain('idx_review_venue_visible_recent');
    expect(plan).not.toContain('Sort');
  });
});
