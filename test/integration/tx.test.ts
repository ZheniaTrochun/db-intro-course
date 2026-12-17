import { describe, it, expect } from 'vitest';
import { rawQuery, useCleanDb } from '../helpers/db';
import { withTransaction } from '../../src/shared/tx';
import { ConflictError } from '../../src/shared/errors';

useCleanDb();
const count = async () => (await rawQuery('SELECT COUNT(*)::int AS n FROM venue_type')).rows[0].n;

describe('withTransaction', () => {
  it('COMMIT persists the record', async () => {
    await withTransaction(async (tx) => { await tx.orm.public.VenueType.create({ name: 'A' }); });
    expect(await count()).toBe(1);
  });

  it('ROLLBACK on error leaves no records', async () => {
    await expect(withTransaction(async (tx) => {
      await tx.orm.public.VenueType.create({ name: 'B' });
      throw new Error('boom');
    })).rejects.toThrow('boom');
    expect(await count()).toBe(0);
  });

  it('unique constraint violation -> ConflictError', async () => {
    await withTransaction(async (tx) => { await tx.orm.public.VenueType.create({ name: 'C' }); });
    await expect(withTransaction(async (tx) => { await tx.orm.public.VenueType.create({ name: 'C' }); }))
      .rejects.toBeInstanceOf(ConflictError);
  });
});