# Implementation notes

## Scope

This project was built for the Database Management module of a Postgraduate Diploma in Business Analytics at ATU Galway. The recruitment workflow covers leagues and clubs, players, season performance, scouting reports and shortlist decisions for each recruitment window. The final SQL schema (`mysql/01_schema.sql`) is the authoritative relational design.

## Data provenance

- The original coursework SQL scripts are kept unchanged in `mysql/original/` for provenance.
- The clean MySQL seed (`mysql/02_seed.sql`) was rebuilt from the final MongoDB CSV exports, so both models hold the same records with the same IDs.
- The nested MongoDB JSON was reconstructed from the flattened CSV exports. Empty `PreferredFoot` values are stored as null and empty histories as empty arrays. MongoDB `_id` values are left out so a fresh import generates its own.
- Dates are stored as strings in MongoDB because CSV export does not keep BSON types.
- Position-specific metrics (saves, clean sheets, shots, expected goals) are synthetic demonstration values. They are added by `MongoDB_Queries.js` and are not part of the relational schema.

## Integrity rules

MySQL enforces foreign keys and CHECK constraints, including: valid positions and preferred foot, league level 1 to 5, starts not above appearances, non-negative statistics, potential rating 1 to 10, non-negative market value, and unique player/season/competition and player/recruitment window combinations.

MongoDB uses unique indexes on the entity IDs and a JSON Schema validator on `players` for required fields, permitted positions and statuses, non-negative statistics and ratings from 1 to 10. It does not check references between collections. Embedded histories can grow over time; long-tracked players would justify a separate collection, and documents have a 16 MB size limit.

## Running the scripts safely

- Use a new, empty development database.
- `03_queries.sql` creates two views, inserts, updates and deletes a test scout, updates through a view and demonstrates a rolled-back transaction.
- `04_recruitment_insights.sql` is read-only.
- `MongoDB_Queries.js` uses PlayerID 999 as a temporary record, refuses to run if it already exists and deletes it at the end. If a run stops midway, check for that record before running again. One invalid update (rating 15) is expected to fail and is caught.

## Verification

- `01` to `04` SQL scripts were run in order against a fresh MySQL-compatible server. Row counts: 10 leagues, 21 clubs, 5 scouts, 35 players, 35 performance records, 20 scouting reports, 12 shortlist entries.
- MongoDB JSON checks: 71 top-level documents, unique entity IDs, every club, league and scout reference resolves, and every player document meets the validator rules. Both JavaScript files pass `node --check`.

## Privacy

Player names are real, but every rating, value, statistic and recruitment decision is illustrative test data, not an assessment of the player. No database credentials, connection strings, academic submission PDFs or screenshots with student identifiers are included. Never commit a connection URI that contains a password; use a local `.env` file, which `.gitignore` excludes.
