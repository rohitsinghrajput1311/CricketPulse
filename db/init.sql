-- Runs once, the first time the database volume is created.
CREATE TABLE players (
  id      SERIAL PRIMARY KEY,
  name    TEXT NOT NULL UNIQUE,
  country TEXT NOT NULL,
  role    TEXT NOT NULL
);

CREATE TABLE stats (
  player_id   INT  NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  format      TEXT NOT NULL CHECK (format IN ('Test', 'ODI', 'T20I')),
  matches     INT  NOT NULL,
  runs        INT  NOT NULL,
  average     NUMERIC(5,2) NOT NULL,
  strike_rate NUMERIC(6,2) NOT NULL,
  hundreds    INT  NOT NULL,
  fifties     INT  NOT NULL,
  note        TEXT,
  PRIMARY KEY (player_id, format)
);

  INSERT INTO players (name, country, role) VALUES
  ('Sachin Tendulkar', 'India',        'Batter'),
  ('Virat Kohli',      'India',        'Batter'),
  ('Rohit Sharma',     'India',        'Batter'),
  ('MS Dhoni',         'India',        'Wicketkeeper-batter'),
  ('Rahul Dravid',     'India',        'Batter'),
  ('Ricky Ponting',    'Australia',    'Batter'),
  ('Jacques Kallis',   'South Africa', 'All-rounder'),
  ('Kumar Sangakkara', 'Sri Lanka',    'Wicketkeeper-batter'),
  ('Brian Lara',       'West Indies',  'Batter'),
  ('Suryakumar Yadav', 'India',        'Batter'),
  ('Hardik Pandya',    'India',        'All-rounder'),
  ('Jos Buttler',      'England',      'Wicketkeeper-batter'),
  ('Babar Azam',       'Pakistan',     'Batter'),
  ('Chris Gayle',      'West Indies',  'Batter');

-- Approximate career batting figures. Verify against ESPNcricinfo before you submit.
INSERT INTO stats (player_id, format, matches, runs, average, strike_rate, hundreds, fifties, note)
SELECT p.id, v.format, v.matches, v.runs, v.average, v.strike_rate, v.hundreds, v.fifties, v.note
FROM (VALUES
  ('Sachin Tendulkar', 'Test', 200, 15921, 53.78,  54.08, 51, 68, NULL),
  ('Sachin Tendulkar', 'ODI',  463, 18426, 44.83,  86.23, 49, 96, NULL),
  ('Virat Kohli',      'Test', 123,  9230, 46.85,  55.57, 30, 31, NULL),
  ('Virat Kohli',      'ODI',  321, 15195, 58.20,  94.50, 55, 80, 'ODI figures as of november 2026; player still active'),
  ('Virat Kohli',      'T20I', 125,  4188, 48.69, 137.04, 01, 38, NULL),
  ('Rohit Sharma',     'ODI',  295, 12150, 48.60,  93.27, 35, 63, 'ODI figures as of november 2026; player still active'),
  ('Rohit Sharma',     'T20I', 159,  4231, 32.05, 140.89, 05, 32, NULL),
  ('MS Dhoni',         'Test',  90,  4876, 38.09,  59.11, 06, 33, NULL),
  ('MS Dhoni',         'ODI',  350, 10773, 50.57,  87.56, 10, 73, NULL),
  ('MS Dhoni',         'T20I',  98,  1617, 37.60, 126.13, 00,  2, NULL),
  ('Rahul Dravid',     'Test', 164, 13288, 52.31,  42.51, 36, 63, NULL),
  ('Rahul Dravid',     'ODI',  344, 10889, 39.16,  71.24, 12, 83, NULL),
  ('Ricky Ponting',    'Test', 168, 13378, 51.85,  58.72, 41, 62, NULL),
  ('Ricky Ponting',    'ODI',  375, 13704, 42.03,  80.39, 30, 82, NULL),
  ('Jacques Kallis',   'Test', 166, 13289, 55.37,  44.75, 45, 58, NULL),
  ('Jacques Kallis',   'ODI',  328, 11579, 44.36,  72.89, 17, 86, NULL),
  ('Kumar Sangakkara', 'Test', 134, 12400, 57.40,  55.43, 38, 52, NULL),
  ('Kumar Sangakkara', 'ODI',  404, 14234, 41.98,  78.86, 25, 93, NULL),
  ('Brian Lara',       'Test', 131, 11953, 52.88,  60.51, 34, 48, NULL),
  ('Brian Lara',       'ODI',  299, 10405, 40.48,  79.51, 19, 63, NULL),
  ('Suryakumar Yadav', 'T20I', 113, 3272,  36.4,   162.9, 04, 25, 'T20I figures as of november 2026; player still active'),
  ('Hardik Pandya',    'T20I', 138, 2288,  28.2,   145.9, 00, 09, 'T20I figures as of november 2026; player still active'),
  ('Jos Buttler',      'T20I', 163, 4384,  34.8,   150.1, 02, 29, 'T20I figures as of november 2026; player still active'),
  ('Babar Azam',       'T20I', 145, 4596,  39.0,   128.0, 03, 39, 'T20I figures as of november 2026; player still active')
) AS v(name, format, matches, runs, average, strike_rate, hundreds, fifties, note)
JOIN players p ON p.name = v.name;
