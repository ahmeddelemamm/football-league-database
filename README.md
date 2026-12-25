# Football League Database

A relational database for managing a football league: clubs, stadiums, players, coaches, referees, seasons, contracts, matches, goals, cards and appearances. Designed from an ER model down to a working **SQL Server** implementation.

## Highlights

- **14 tables** mapped from the ER diagram, with a `persons` supertype for players, coaches and referees
- Multivalued attribute (player positions) and many-to-many relationships resolved into their own tables
- **Goals** modeled as a weak entity, identified by `(match_id, goal_no)`
- Integrity enforced in the database with primary, foreign, unique and `CHECK` constraints; for example, a match can only involve clubs registered in that season
- Queries covering joins, aggregation, subqueries, `CASE`, `UNION`, stored procedures, a trigger and a transaction

## ER Diagram

[![ER Diagram](https://raw.githubusercontent.com/ahmeddelemamm/football-league-database/HEAD/docs/er_diagram.png)](docs/er_diagram.png)

## Relational Schema

[![Relational Schema](https://raw.githubusercontent.com/ahmeddelemamm/football-league-database/HEAD/docs/relational_schema.png)](docs/relational_schema.png)

## Sample Data

The data is fictional and generated for testing.

| Table | Rows |
|---|---:|
| Clubs | 6 |
| Players | 90 |
| Seasons | 2 |
| Matches | 60 |
| Goals | 118 |
| Appearances | 990 |

## Getting Started

**Requirements:** SQL Server and SQL Server Management Studio (SSMS).

Run the scripts in this order:

1. [`sql/01_create.sql`](sql/01_create.sql) creates the `football_league` database and its tables.
2. [`sql/02_insert_data.sql`](sql/02_insert_data.sql) loads the sample data.
3. [`sql/03_operations.sql`](sql/03_operations.sql) runs the queries and the database operations.

The third script changes data and creates stored procedures, so run it once on a freshly built database.
