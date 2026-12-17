// Підключення береться зі змінних середовища (у Docker їх задає docker-compose.yml).
module.exports = {
  client: 'pg',
  connection: {
    host: process.env.PGHOST || 'localhost',
    port: Number(process.env.PGPORT || 5433),
    user: process.env.PGUSER || 'store',
    password: process.env.PGPASSWORD || 'store_password',
    database: process.env.PGDATABASE || 'electronics_store',
  },
  pool: { min: 0, max: 10 },
  migrations: { directory: `${__dirname}/migrations` },
  seeds: { directory: `${__dirname}/seeds` },
};
