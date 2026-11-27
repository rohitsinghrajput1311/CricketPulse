const express = require('express');
const os = require('os');
const path = require('path');
const { Pool } = require('pg');

const app = express();
const pool = new Pool({ connectionString: process.env.DATABASE_URL, max: 5 });
const FORMATS = ['Test', 'ODI', 'T20I'];

app.disable('x-powered-by');
app.use(express.static(path.join(__dirname, 'public')));

// Used by Docker HEALTHCHECK, Compose and the page footer.
app.get('/api/health', async (_req, res) => {
  const container = os.hostname();
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', db: 'up', container });
  } catch {
    res.status(503).json({ status: 'degraded', db: 'down', container });
  }
});

// All players for one format, most runs first.
app.get('/api/stats', async (req, res) => {
  const format = FORMATS.includes(req.query.format) ? req.query.format : 'ODI';
  try {
    const { rows } = await pool.query(
      `SELECT p.id, p.name, p.country, p.role,
              s.matches, s.runs,
              s.average::float AS average, s.strike_rate::float AS strike_rate,
              s.hundreds, s.fifties, s.note
         FROM players p
         JOIN stats s ON s.player_id = p.id
        WHERE s.format = $1
        ORDER BY s.runs DESC`,
      [format]
    );
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Could not load stats' });
  }
});

const port = process.env.PORT || 3000;
const server = app.listen(port, () => console.log(`Cricket dashboard listening on ${port}`));

// Docker sends SIGTERM on `docker stop`: finish requests, close DB, exit cleanly.
process.on('SIGTERM', () => {
  server.close(() => pool.end().then(() => process.exit(0)));
});
