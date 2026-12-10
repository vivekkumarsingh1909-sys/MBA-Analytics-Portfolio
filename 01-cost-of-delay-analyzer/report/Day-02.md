# Day 2: Loading the Data into PostgreSQL and Preparing the Event Log
 
**Project:** Cost of Delay Analyzer
**Goal of the day:** Load `bpi2019.csv` into PostgreSQL, understand the activities in the data, and build a clean `event_log` table with correct data types and indexes.
 
---
 
## Work done
 
1. **Created the database.** I used PostgreSQL 18 with pgAdmin 4 and created a database named `Cost_of_delay_db`.
 
2. **Created a staging table.** I made a table `staging_log` with 21 columns, all of type `TEXT`, in the same order as the CSV columns. Everything is kept as text on purpose: the raw data can be loaded without any type conversion, so a single badly formatted value cannot make the import fail. The clean, properly typed table is built from it afterwards, and the raw copy stays untouched as a backup.
 
3. **Imported the CSV.** I loaded `bpi2019.csv` into `staging_log` using pgAdmin's Import/Export tool. The table has **1,595,923 rows**, which matches the row count from the Day 1 conversion.
 
4. **Fixed a column name.** The amount column was first created as `cumlative_net_worth` (a spelling mistake), so I renamed it to `cumulative_net_worth` using `ALTER TABLE ... RENAME COLUMN`.
 
5. **Verified the data.** Two checks confirmed the load: 1,595,923 events and 251,734 cases, and 42 distinct activities. These match the dataset description.
 
6. **Explored the activities.** I grouped the data by activity and compared the number of events with the number of cases (distinct `case_id`) for each one.
 
7. **Built the clean table `event_log`.** Using `CREATE TABLE ... AS SELECT`, I converted `event_time` from text to `timestamptz` and the amount to `numeric` (renamed `net_worth`). A table created this way is either built completely or not at all: if even one value could not be converted, PostgreSQL would stop with an error and no table would exist. The table was created without any error, so every value was convertible. Empty values, if any, become `NULL`, so I also checked the table for missing values.
 
8. **Created indexes** on `event_log` to make lookups by case and by activity faster, and ran `ANALYZE` so the database has up-to-date statistics.
 
---
 
## Events vs cases
 
- A **case** is one purchase order item, identified by `case_id`.
- An **event** is one step that happened to that item.
- `COUNT(*)` counts events (how many times a step happened). `COUNT(DISTINCT case_id)` counts cases (in how many different items it happened).
- If events are higher than cases, the step was repeated within the same item.
 
```sql
SELECT activity,
       COUNT(*) AS events,
       COUNT(DISTINCT case_id) AS cases
FROM staging_log
GROUP BY activity
ORDER BY events DESC;
```
 
---
 
## What the activity list showed
 
| Observation | Numbers |
|---|---|
| Every case starts with `Create Purchase Order Item` | 251,734 events in 251,734 cases |
| One item can have several goods receipts | `Record Goods Receipt`: 314,097 events in 234,479 cases |
| Not every case has a `Clear Invoice` | 183,677 of 251,734 cases (about 73%); the reason for the rest still has to be investigated |
| Service items seem to follow a different process | `Record Service Entry Sheet`: 164,975 events in only 5,604 cases |
| `SRM:` activities are rare | Present in only about 1,440 cases |
| Payment blocks are frequent | `Remove Payment Block`: 57,136 events |
 
From this, the main path of the process looks like:
 
**Create Purchase Order Item → Record Goods Receipt → Record Invoice Receipt → Clear Invoice**
 
This is my first understanding of the process, and I will confirm it in the next steps.
 
---
 
## Staging table vs clean table
 
| | `staging_log` | `event_log` |
|---|---|---|
| Purpose | Raw backup copy | Clean table used for analysis |
| `event_time` | Text | Date-time (`timestamptz`) |
| Amount | Text | Number (`numeric`) |
| Date and amount calculations | Not possible | Possible |
| Indexes | No | Yes |
 
The raw table is never modified. If something goes wrong in `event_log`, it can be dropped and rebuilt from `staging_log`.
 
---
 
## Indexes
 
An index works like the index at the back of a book: instead of reading the whole table, the database jumps straight to the matching rows.
 
```sql
CREATE INDEX idx_event_case_time ON event_log (case_id, event_time);
CREATE INDEX idx_event_activity ON event_log (activity);
ANALYZE event_log;
```
 
- `idx_event_case_time` helps when looking at the events of one case in time order.
- `idx_event_activity` helps when picking out the rows of one activity.
- Queries that scan the whole table may not benefit much, so the indexes are useful, but the analysis does not depend on them.
 
---
 
## Challenge faced
 
I first wrote the rename statement with `MODIFY COLUMN`, which is MySQL syntax. PostgreSQL does not support it, and it uses `RENAME COLUMN` instead:
 
```sql
ALTER TABLE staging_log RENAME COLUMN cumlative_net_worth TO cumulative_net_worth;
```
 
**What I learned:** SQL syntax differs between database systems, so a statement that works in one may fail in another.
 
---
 
## Output of the day
 
- Database `Cost_of_delay_db` with the tables `staging_log` (raw) and `event_log` (clean, indexed)
- SQL script: `sql/01_load_and_prepare.sql`
 
## Next step
 
Check the data quality (how many cases have the full goods receipt, invoice receipt and invoice clearing path, which item categories exist, and which months the data covers), then build a case-level summary table with one row per purchase item.
 
---
 
**Data citation:** van Dongen, B. (2019). *BPI Challenge 2019* (Version 1) [Dataset]. 4TU.Centre for Research Data. https://doi.org/10.4121/uuid:d06aff4b-79f0-45e6-8ec8-e19730c248f1
 
