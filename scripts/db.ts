import 'dotenv/config';
import { execSync } from 'node:child_process';
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import pg from 'pg';

export async function withClient<T>(url: string, fn: (c: pg.Client) => Promise<T>): Promise<T> {
	const c = new pg.Client({ connectionString: url });
	await c.connect();
	try { return await fn(c); } finally { await c.end(); }
}

export async function ensureDatabase(url: string): Promise<void> {
	const u = new URL(url);
	const name = u.pathname.slice(1);
	if (!/^[a-z0-9_]+$/i.test(name)) throw new Error(`Недопустиме ім'я бази: ${name}`);
	u.pathname = '/postgres';
	await withClient(u.toString(), async (c) => {
		const { rowCount } = await c.query('SELECT 1 FROM pg_database WHERE datname = $1', [name]);
		if (!rowCount) await c.query(`CREATE DATABASE "${name}"`);
	});
}

export async function migrate(url: string): Promise<void> {
	await withClient(url, async (c) => {
		await c.query(`CREATE TABLE IF NOT EXISTS schema_migrations (
			filename TEXT PRIMARY KEY, applied_at TIMESTAMPTZ NOT NULL DEFAULT NOW())`);
		// раніше перша міграція звалась initial_schema.sql, щоб стара база не накотила її вдруге
		await c.query("UPDATE schema_migrations SET filename = '001_initial_schema.sql' WHERE filename = 'initial_schema.sql'");
		const { rows } = await c.query<{ filename: string }>('SELECT filename FROM schema_migrations');
		const applied = new Set(rows.map((r) => r.filename));
		let changed = false;
		const files = readdirSync('migrations').filter((f) => f.endsWith('.sql')).sort();
		for (const f of files) {
			if (applied.has(f)) continue;
			console.log(`applying ${f}`);
			await c.query('BEGIN');
			try {
				await c.query(readFileSync(join('migrations', f), 'utf8'));
				await c.query('INSERT INTO schema_migrations(filename) VALUES ($1)', [f]);
				await c.query('COMMIT');
			} catch (e) { await c.query('ROLLBACK'); throw e; }
			changed = true;
		}
		const { rows: [m] } = await c.query("SELECT to_regclass('prisma.signatures') IS NOT NULL AS signed");
		if (changed || !m.signed) sign(url);
	});
}

// без підпису prisma orm при кожному запуску пише CONTRACT.SIGNATURE_MISSING
export function sign(url: string): void {
	execSync('npx prisma db sign --no-advance-ref', { stdio: 'pipe', env: { ...process.env, DATABASE_URL: url } });
}

export const RESET_SQL = `
DO $$ DECLARE r record; BEGIN
	FOR r IN SELECT tablename FROM pg_tables
			 WHERE schemaname = 'public' AND tablename <> 'schema_migrations'
	LOOP EXECUTE format('TRUNCATE TABLE %I RESTART IDENTITY CASCADE', r.tablename); END LOOP;
END $$;`;

export async function seed(url: string): Promise<void> {
	await withClient(url, async (c) => {
		const sql = readFileSync('seed/seed.sql', 'utf8')
			.replace(/^\s*(BEGIN|COMMIT);\s*$/gim, '');
		await c.query('BEGIN');
		try {
			await c.query(RESET_SQL);
			await c.query(sql);
			await c.query('COMMIT');
		} catch (e) {
			await c.query('ROLLBACK');
			throw e;
		}
	});
}