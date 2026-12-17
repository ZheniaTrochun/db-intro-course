import 'dotenv/config';
import { ensureDatabase, migrate } from '../scripts/db';

export default async function setup() {
  const url = process.env.TEST_DATABASE_URL;
  if (!url) throw new Error('TEST_DATABASE_URL is not set');
  await ensureDatabase(url);
  await migrate(url);
}