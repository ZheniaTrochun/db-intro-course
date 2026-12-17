import { describe, it, expect } from 'vitest';
import { closeSql, sql } from '../../src/shared/sql';

describe('sql()', () => {
  it('sends params separately from the text and closes the pool', async () => {
    expect(await sql<{ n: number }>('SELECT $1::int + 1 AS n', [41])).toEqual([{ n: 42 }]);
    expect(await sql<{ s: string }>('SELECT $1::text AS s', ["'; DROP TABLE review; --"])).toEqual([{ s: "'; DROP TABLE review; --" }]);
    await closeSql();
    await expect(sql('SELECT 1')).rejects.toThrow();
  });
});
