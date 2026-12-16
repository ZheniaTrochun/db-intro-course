import { describe, it, expect, afterAll } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';

useCleanDb();

describe('schema after initial_schema', () => {
  it('25 tables', async () => {
    const r = await rawQuery(`SELECT COUNT(*)::int AS n FROM pg_tables
      WHERE schemaname = 'public' AND tablename <> 'schema_migrations'`);
    expect(r.rows[0].n).toBe(25);
  });

  it('8 triggers and 9 CHECK constraints', async () => {
    const t = await rawQuery('SELECT COUNT(*)::int AS n FROM pg_trigger WHERE NOT tgisinternal');
    const c = await rawQuery(`SELECT COUNT(*)::int AS n FROM pg_constraint WHERE contype = 'c' AND connamespace = 'public'::regnamespace`);
    expect(t.rows[0].n).toBe(8);
    expect(c.rows[0].n).toBe(9);
  });

  it('deferred trigger: photo without a target does not commit', async () => {
    await expect(rawQuery(`INSERT INTO photo (url) VALUES ('https://x.test/a.jpg')`))
      .rejects.toThrow(/exactly one target/);
  });
});