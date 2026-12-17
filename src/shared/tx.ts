import { db } from '../prisma/db';
import { toAppError } from './errors';

export type Tx = Parameters<Parameters<typeof db.transaction>[0]>[0];

export async function withTransaction<T>(fn: (tx: Tx) => Promise<T>): Promise<T> {
  try {
    return await db.transaction(fn);
  } catch (e) {
    throw toAppError(e);
  }
}