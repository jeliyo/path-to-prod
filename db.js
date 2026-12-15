// Postgres access. With no DATABASE_URL (local runs, CI), falls back to the sample rows.
const SAMPLE = [
  { id: 1, title: "Add sign-up form for spring event", owner: "Ops", status: "Open" },
  { id: 2, title: "Export volunteer list to CSV", owner: "Programs", status: "In review" },
  { id: 3, title: "Events for January", owner: "Marketing", status: "Open" },
];

let pool = null;
if (process.env.DATABASE_URL) {
  const { Pool } = require("pg");
  // Internal connection string: private network only, the database has no public endpoint.
  pool = new Pool({ connectionString: process.env.DATABASE_URL, max: 3 });
}

async function listRequests() {
  if (!pool) return SAMPLE;
  const { rows } = await pool.query("SELECT id, title, owner, status FROM requests ORDER BY id");
  return rows;
}

async function migrate() {
  if (!pool) return console.log("no DATABASE_URL, skipping migrate");
  await pool.query(`CREATE TABLE IF NOT EXISTS requests (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    owner TEXT NOT NULL,
    status TEXT NOT NULL
  )`);
  // Add any sample row the table doesn't have yet (matched by title), so new rows
  // reach databases that were seeded earlier. Existing rows are left untouched.
  let added = 0;
  for (const r of SAMPLE) {
    const { rowCount } = await pool.query(
      "INSERT INTO requests (title, owner, status) SELECT $1, $2, $3 WHERE NOT EXISTS (SELECT 1 FROM requests WHERE title = $1)",
      [r.title, r.owner, r.status]
    );
    added += rowCount;
  }
  console.log(`seeded ${added} new rows`);
  await pool.end();
}

module.exports = { listRequests, migrate, usingDb: () => Boolean(pool) };
