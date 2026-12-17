import { afterAll, beforeEach } from 'vitest';
import pg from 'pg';
import { RESET_SQL } from '../../scripts/db';

const pool = new pg.Pool({ connectionString: process.env.TEST_DATABASE_URL });

export const rawQuery = (text: string, params: unknown[] = []) => pool.query(text, params);
export const resetDb = () => pool.query(RESET_SQL);

export function useCleanDb() {
  beforeEach(resetDb);
  afterAll(() => pool.end());
}