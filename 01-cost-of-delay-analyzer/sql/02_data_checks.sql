-- ============================================================
-- Cost of Delay Analyzer
-- 02_data_checks.sql  (Day 3)
-- Database: Cost_of_delay_db (PostgreSQL 18)
-- Table checked: event_log
-- ============================================================

-- 1. Types of purchase items (expected: 4 categories, total 251734 cases)
SELECT item_category,
       COUNT(DISTINCT case_id) AS cases
FROM event_log
GROUP BY item_category
ORDER BY cases DESC;

-- 2. Events per month (expected: 45 rows)
SELECT DATE_TRUNC('month', event_time) AS month,
       COUNT(*) AS events
FROM event_log
GROUP BY 1
ORDER BY 1;

-- 3. Events per year (expected: 10 rows, total 1595923)
SELECT EXTRACT(YEAR FROM event_time) AS year,
       COUNT(*) AS events
FROM event_log
GROUP BY year
ORDER BY year DESC;

-- 4. Events outside the main period (1 Jan 2018 to 31 Jan 2019), by activity
--    (expected: 3 activities, 308 events)
SELECT activity,
       COUNT(*) AS events,
       COUNT(DISTINCT case_id) AS cases,
       MIN(event_time) AS earliest,
       MAX(event_time) AS latest
FROM event_log
WHERE event_time < '2018-01-01'
   OR event_time >= '2019-02-01'
GROUP BY activity
ORDER BY events DESC;

-- 5. Cases that have at least one event outside the main period (expected: 256)
SELECT COUNT(DISTINCT case_id) AS affected_cases
FROM event_log
WHERE event_time < '2018-01-01'
   OR event_time >= '2019-02-01';

-- 6. When were the purchase order items created?
SELECT MIN(event_time) AS first_po_created,
       MAX(event_time) AS last_po_created
FROM event_log
WHERE activity = 'Create Purchase Order Item';

-- 7. First and last event inside the main period
SELECT MIN(event_time) AS first_event,
       MAX(event_time) AS last_event
FROM event_log
WHERE event_time >= '2018-01-01'
  AND event_time <  '2019-02-01';

-- 8. Flag events with clearly wrong dates (before 2015). Nothing is deleted.
ALTER TABLE event_log ADD COLUMN IF NOT EXISTS suspect_date boolean;

UPDATE event_log
SET suspect_date = COALESCE(event_time < '2015-01-01', false);

-- Check (expected: 86 events flagged, 1595837 not flagged)
SELECT suspect_date,
       COUNT(*) AS events,
       COUNT(DISTINCT case_id) AS cases,
       MIN(event_time) AS earliest,
       MAX(event_time) AS latest
FROM event_log
GROUP BY suspect_date;
