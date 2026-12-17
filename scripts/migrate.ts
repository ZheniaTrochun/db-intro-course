import { migrate } from './db';
migrate(process.env.DATABASE_URL!).catch((e) => { console.error(e); process.exit(1); });