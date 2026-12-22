-- ============================================================
-- Cost of Delay Analyzer
-- 01_load_and_prepare.sql  (Day 2)
-- Database: Cost_of_delay_db (PostgreSQL 18)
-- ============================================================

-- 1. Staging table: raw copy of bpi2019.csv, every column kept as TEXT
--    (same column order as the CSV). Note: the amount column was first
--    created as "cumlative_net_worth" (typo) and later renamed.
CREATE TABLE staging_log (
  usr TEXT,
  org_resource TEXT,
  activity TEXT,
  cumulative_net_worth TEXT,
  event_time TEXT,
  spend_area TEXT,
  company TEXT,
  document_type TEXT,
  sub_spend_area TEXT,
  purchasing_document TEXT,
  doc_category TEXT,
  vendor TEXT,
  item_type TEXT,
  item_category TEXT,
  spend_classification TEXT,
  source TEXT,
  vendor_name TEXT,
  gr_based_inv_verif TEXT,
  item TEXT,
  case_id TEXT,
  goods_receipt TEXT
);

-- 2. Import bpi2019.csv into staging_log with pgAdmin:
--    right-click the table > Import/Export Data > Import,
--    format csv, header ON, delimiter ",", encoding UTF8.

-- 3. Verify the load (expected: 1595923 events, 251734 cases)
SELECT COUNT(*) AS total_events,
       COUNT(DISTINCT case_id) AS total_cases
FROM staging_log;

-- 4. Activities: events vs cases (expected: 42 rows)
SELECT activity,
       COUNT(*) AS events,
       COUNT(DISTINCT case_id) AS cases
FROM staging_log
GROUP BY activity
ORDER BY events DESC;

-- 5. Clean table with proper data types.
--    NULLIF turns empty strings into NULL so the cast does not fail.
CREATE TABLE event_log AS
SELECT
  case_id,
  activity,
  NULLIF(event_time, '')::timestamptz AS event_time,
  NULLIF(cumulative_net_worth, '')::numeric AS net_worth,
  usr, org_resource,
  company, vendor, vendor_name,
  item_category, item_type,
  spend_area, sub_spend_area, spend_classification,
  document_type, doc_category,
  purchasing_document, item,
  gr_based_inv_verif, goods_receipt, source
FROM staging_log;

-- 6. Check the clean table: row count, missing values, date range
SELECT COUNT(*) AS rows_count,
       COUNT(*) - COUNT(event_time) AS null_time,
       COUNT(*) - COUNT(net_worth) AS null_amount,
       MIN(event_time) AS first_event,
       MAX(event_time) AS last_event
FROM event_log;

-- 7. Indexes for faster lookups by case and by activity
CREATE INDEX idx_event_case_time ON event_log (case_id, event_time);
CREATE INDEX idx_event_activity ON event_log (activity);
ANALYZE event_log;

-- 8. Confirm the indexes exist
SELECT indexname
FROM pg_indexes
WHERE tablename = 'event_log';
