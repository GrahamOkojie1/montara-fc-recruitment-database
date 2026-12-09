# ⚽ Montara FC | Recruitment & Talent Identification Database

![Status](https://img.shields.io/badge/status-complete-12B5A6?style=flat-square)
![Tools](https://img.shields.io/badge/tools-MySQL%20·%20MongoDB%20·%20SQL-3A86FF?style=flat-square)
![Domain](https://img.shields.io/badge/domain-Sports%20recruitment-FF9F1C?style=flat-square)

> **In one line:** I designed the same football recruitment workflow in MySQL and MongoDB, then used SQL to show the recruitment team where its pipeline has gaps: 20 of 35 targets have never been scouted, and there is no active target at centre back, right back or goalkeeper.

![Project architecture](assets/architecture.svg)

**Case study:** [grahamokojie1.github.io/projects/montara-fc-recruitment.html](https://grahamokojie1.github.io/projects/montara-fc-recruitment.html)

## 1. Business problem

Montara FC is a fictional club whose recruitment department tracks prospective signings in spreadsheets. Scouting reports, performance numbers and shortlist decisions live in different places, so the team cannot easily answer simple questions such as "who are our best-value targets?" or "which positions have nobody in the pipeline?". The goal was to design a database that keeps this information consistent and makes those questions quick to answer, and to compare a relational (MySQL) design with a document (MongoDB) design for the same workflow.

## 2. Requirements

| # | As a… | I need… | So that… |
|---|---|---|---|
| R1 | Head of recruitment | one view of each target's club, performance, scouting reports and shortlist history | I can make a signing decision without chasing spreadsheets |
| R2 | Head of recruitment | to see where every target sits in the pipeline | I know what is active, under review, signed or dropped |
| R3 | Scouting manager | to compare how each scout rates players | I can spot inconsistent ratings and calibrate the team |
| R4 | Sporting director | to see potential against estimated market value | budget goes to the best-value targets |
| R5 | Data owner | business rules enforced by the database (valid positions, ratings 1 to 10, starts not above appearances, no duplicate shortlist entries) | the data stays trustworthy as it grows |

**Success measures:** pipeline count by status, share of targets scouted, average potential rating, potential per €1m of market value, contributions per 90 minutes.

## 3. Data

- **Source:** educational test data created for the Database Management module of a Postgraduate Diploma in Business Analytics at Atlantic Technological University (ATU), Galway. It is not a verified football statistics feed. Player, club and league names refer to real footballers and competitions, but the scouting ratings, strengths and weaknesses, market values, statistics and recruitment decisions are illustrative. They are not factual assessments of any player and must not be read as such.
- **Size:** 10 leagues, 21 clubs, 5 scouts and 35 players, with 35 season performance records, 20 scouting reports and 12 shortlist entries (71 top-level MongoDB documents).
- **Data handling:** only publicly known names, dates of birth and nationalities are used. No database credentials or academic submission files are included.

| Entity | Records | MongoDB location |
|---|---:|---|
| Leagues | 10 | `leagues` |
| Clubs | 21 | `clubs` |
| Scouts | 5 | `scouts` |
| Players | 35 | `players` |
| Performance | 35 | `players.Performance` |
| Scouting reports | 20 | `players.ScoutingReports` |
| Shortlist history | 12 | `players.Shortlist` |

## 4. Approach

1. **Relational design (MySQL).** Seven tables with primary keys, foreign keys, unique constraints and CHECK constraints for the business rules in R5.
2. **Document design (MongoDB).** A hybrid model: performance, scouting reports and shortlist history are embedded in each player document, while clubs, leagues and scouts are referenced. Position-specific metrics (saves for goalkeepers, shots and expected goals for strikers) show flexible fields.
3. **Migration.** The final data was exported from MongoDB and rebuilt into a clean, explicit-ID MySQL seed so both models hold the same records.
4. **Analysis.** SQL queries answer the business questions in R1 to R4 ([`mysql/04_recruitment_insights.sql`](mysql/04_recruitment_insights.sql)).
5. **Validation and CRUD.** Codd's rules illustrated in SQL; unique indexes, JSON Schema validation and insert, update and delete tests in MongoDB.

### Relational model

```mermaid
erDiagram
    LEAGUE ||--o{ CLUB : contains
    CLUB ||--o{ PLAYER : registers
    PLAYER ||--o{ PERFORMANCE : records
    PLAYER ||--o{ SCOUTING_REPORT : receives
    SCOUT ||--o{ SCOUTING_REPORT : writes
    PLAYER ||--o{ SHORTLIST : enters
```

### Document model

```mermaid
flowchart LR
    P[players] -->|ClubID| C[clubs]
    C -->|LeagueID| L[leagues]
    P --> A[Performance array]
    P --> B[ScoutingReports array]
    P --> D[Shortlist array]
    B -->|ScoutID| S[scouts]
```

### Example queries

**MySQL: value for money by position**

```sql
SELECT P.Position,
       ROUND(AVG(SR.PotentialRating), 1) AS AvgPotential,
       ROUND(AVG(SR.EstimatedMarketValue) / 1000000, 1) AS AvgValueEURm,
       ROUND(AVG(SR.PotentialRating) / (AVG(SR.EstimatedMarketValue) / 1000000), 2) AS PotentialPerEURm
FROM SCOUTING_REPORT SR
JOIN PLAYER P ON P.PlayerID = SR.PlayerID
GROUP BY P.Position
ORDER BY PotentialPerEURm DESC;
```

**MongoDB: a player and their full recruitment history in one read**

```javascript
db.players.findOne({ PlayerID: 1 })
```

**MongoDB: flexible, position-specific attributes**

```javascript
db.players.find({
  $or: [
    { "Performance.Saves": { $exists: true } },
    { "Performance.Shots": { $exists: true } }
  ]
}, { _id: 0, FirstName: 1, LastName: 1, Performance: 1 })
```

## 5. Key findings

All figures come from `mysql/04_recruitment_insights.sql` on the illustrative dataset.

1. **Most of the pool is unassessed.** Only 15 of 35 targets (43%) have a scouting report, so 20 players are in the database with no professional opinion behind them.
2. **The pipeline has positional gaps.** Of 12 shortlist entries, 6 are active, 3 under review, 1 signed, 1 rejected and 1 withdrawn. No active or under-review target is a centre back, right back or goalkeeper, even though the pool holds 8 centre backs, and there are no left backs in the pool at all.
3. **Defensive midfielders are the best value.** They average a potential rating of 8.7 at about €9.3m, which is 0.93 rating points per €1m. Attacking midfielders give 0.19 points per €1m.
4. **Scouts use different thresholds.** One scout recommended "Shortlist" in 6 of 7 reports (86%); another recommended it in 0 of 4, with a similar average rating (8.7 against 8.3).
5. **Second opinions split.** Three of the five players with two reports received one "Monitor" and one "Shortlist" recommendation.
6. **The pool is young.** 18 of 35 players (51%) are under 21 at the start of the 2026/27 season.

## 6. Recommendations

- **Scout the unassessed 20 first in the gap positions** (centre back, right back, goalkeeper) before the next window. Owner: head of recruitment.
- **Run a rating calibration session** with a shared rubric for what "Shortlist" means, and review the split recommendations together. Owner: scouting manager.
- **Add a value-for-money view** (potential per €1m) to the shortlist meeting pack so budget conversations start from the same numbers. Owner: data and analytics.

## 7. MySQL or MongoDB?

| Dimension | MySQL | MongoDB |
|---|---|---|
| Relationships | Enforced foreign keys | References and embedded arrays |
| Retrieval | JOINs across tables | One document holds a player's whole history |
| Integrity | Primary keys, CHECK and unique constraints | Unique indexes and selected schema validation |
| Flexibility | Schema change needed for new columns | Optional position-specific fields |
| Scaling | Replication and workload-specific approaches | Replication and sharding options |

MongoDB suits player-centred reads such as "show me everything on this target". MySQL suits strict integrity and cross-entity reporting such as the pipeline and value analysis above. No performance benchmark was run.

## 8. Risks, limitations and next steps

- The data is small and illustrative, so the findings show the method, not real recruitment advice.
- MongoDB enforces fewer rules than MySQL: cross-collection references are not checked, and embedded histories could grow large for long-tracked players (a separate collection would then be better).
- CSV export loses BSON types, so dates are stored as strings in MongoDB.
- Next steps: a Power BI or Tableau recruitment dashboard on top of the SQL views, and a scouting rubric table to support rating calibration.

## Repository guide

| Path | Purpose |
|---|---|
| [`mysql/01_schema.sql`](mysql/01_schema.sql) | Create the database and seven tables |
| [`mysql/02_seed.sql`](mysql/02_seed.sql) | Clean, explicit-ID seed data |
| [`mysql/03_queries.sql`](mysql/03_queries.sql) | SQL examples, CRUD and Codd's rules illustrations |
| [`mysql/04_recruitment_insights.sql`](mysql/04_recruitment_insights.sql) | Read-only business questions behind the key findings |
| [`mysql/original/`](mysql/original/) | Original coursework scripts, kept unchanged for provenance |
| [`mongodb/01_import.js`](mongodb/01_import.js) | Import the nested JSON into a fresh database |
| [`mongodb/MongoDB_Queries.js`](mongodb/MongoDB_Queries.js) | Indexes, validation, flexible fields and CRUD |
| [`mongodb/data/`](mongodb/data/) | Nested JSON for the four collections |
| [`data/`](data/) | CSV exports of the four collections |
| [`docs/implementation.md`](docs/implementation.md) | Design decisions, validation and reproducibility notes |

## Reproduce locally

Use disposable development databases. Install MySQL 8.4 and MongoDB with mongosh, then run from the repository root.

**MySQL**

```bash
mysql -u root -p < mysql/01_schema.sql
mysql -u root -p < mysql/02_seed.sql
mysql -u root -p < mysql/03_queries.sql
mysql -u root -p < mysql/04_recruitment_insights.sql
```

Run the seed once, on an empty database. Do not also run the scripts in `mysql/original/`; they combine schema, inserts and demonstrations and expect the database to exist already.

**MongoDB**

```bash
mongosh --file mongodb/01_import.js
mongosh --file mongodb/MongoDB_Queries.js
```

The import script refuses collections that already contain data. The query script adds indexes and validation, then inserts, updates and deletes a temporary player (ID 999). One deliberately invalid update is expected to fail and is handled in the script. You can also import the four JSON files with MongoDB Compass and run the query script in mongosh.

## Verification

- The MySQL scripts (`01` to `04`) run cleanly, in order, against a fresh MySQL-compatible server, and load 10 leagues, 21 clubs, 5 scouts, 35 players, 35 performance records, 20 scouting reports and 12 shortlist entries.
- The MongoDB JSON passes offline checks: unique IDs, valid club, league and scout references, and every player document meets the validator rules. The JavaScript files pass a syntax check.

---
© 2026 Graham Okojie. All rights reserved. Shared for portfolio viewing only.
