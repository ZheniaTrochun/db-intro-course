import { seed } from './db';
seed(process.env.DATABASE_URL!).catch((e) => { console.error(e); process.exit(1); });