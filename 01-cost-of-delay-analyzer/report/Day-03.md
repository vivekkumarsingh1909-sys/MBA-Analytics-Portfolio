# Day 3: Data Quality Checks

**Project:** Cost of Delay Analyzer
**Goal of the day:** Check the quality of the `event_log` table before calculating any waiting times: find the period the data really covers, spot wrong dates, and understand the types of purchase items.

---

## Work done

1. **Checked the types of purchase items.** I counted the cases by `item_category`. There are four categories and every case belongs to exactly one of them:

   | Item category | Cases |
   |---|---|
   | 3-way match, invoice before GR | 221,010 |
   | 3-way match, invoice after GR | 15,182 |
   | Consignment | 14,498 |
   | 2-way match | 1,044 |
   | **Total** | **251,734** |

   About 88% of the cases are "invoice before goods receipt" items. This matters because in these items the invoice does not have to wait for the goods receipt, so the order of the stages may differ between categories.

2. **Checked events per month.** I grouped all events by month (45 months appear in the table). The result showed that almost all events fall in one period, with a few scattered events far outside it.

3. **Checked events per year.**

   | Year | Events |
   |---|---|
   | 1948 | 10 |
   | 1993 | 9 |
   | 2001 | 22 |
   | 2008 | 45 |
   | 2015 | 2 |
   | 2016 | 7 |
   | 2017 | 204 |
   | **2018** | **1,550,126** |
   | **2019** | **45,496** |
   | 2020 | 2 |
   | **Total** | **1,595,923** |

4. **Found the period the data really covers.**
   - First purchase order item created: **1 January 2018**
   - Last purchase order item created: **17 January 2019**
   - Events inside the main period (1 January 2018 to 18 January 2019): **1,595,615**, which is **99.98%** of all events
   - The last recorded event is dated **18 January 2019**, which suggests that the data was extracted around that date.
   - Monthly volume inside the period is steady, between about 1.0 and 1.5 lakh events a month, with lower numbers in January 2018 (70,892), December 2018 (102,039) and January 2019 (45,489), where the log begins or ends. There is no month without data.

   Dates are displayed in Indian time (+05:30) by pgAdmin, while the original data is in UTC, so a few events may fall on a different day depending on the time zone.

5. **Looked at the events outside the main period.** Only **308 events** (belonging to **256 cases**, 0.10% of all cases) lie outside 1 January 2018 to 31 January 2019, and they come from just three activities:

   | Activity | Events | Cases | Dates |
   |---|---|---|---|
   | Vendor creates invoice | 273 | 241 | 1948-01-27 to 2020-04-10 |
   | Vendor creates debit memo | 28 | 27 | 1948-01-27 to 2019-05-01 |
   | Create Purchase Requisition Item | 7 | 7 | 2017-02-04 to 2017-12-31 |

   None of the four main process activities (Create Purchase Order Item, Record Goods Receipt, Record Invoice Receipt, Clear Invoice) has an event outside the main period.

6. **Decided how to handle the wrong dates.** Dates in 1948, 1993, 2001 and 2008 (86 events in total) are decades before the process began, so they are clearly wrong. I did not delete or correct them, because the true dates are unknown and deleting would make the data less reliable. Instead I added a flag column `suspect_date` to `event_log` and marked every event dated before 1 January 2015 as `true`. Events from 2015 to 2017 and events after January 2019 are not flagged, as they may be genuine. Any calculation that uses the flagged activities can now exclude them with `WHERE suspect_date = false`.

---

## Challenges faced

1. **A check returned all zeros.** The first path-completeness query returned 0 for every column although the table has 251,734 cases. I had written the activity names in small letters (`'record goods receipt'`), while the table stores them as `'Record Goods Receipt'`. SQL keywords are not case-sensitive, but text inside quotes is, so no row matched.
2. **Syntax errors.** One query failed because a comma was missing between two columns in the `SELECT` list. Another failed because `ORDER BY DESC` had no column name, and because quotes were used around an alias (`'year'`). In SQL, single quotes are for text values, not for column or alias names.

**What I learned:** always check the exact spelling and capital letters of text values, and read the `at or near "..."` part of an error message, because it points to the place of the mistake.

---

## Output of the day

- `suspect_date` flag column in `event_log`
- SQL script: `sql/02_data_checks.sql`

## Next step

- Check how many items are fully completed (goods receipt, invoice receipt and clear invoice), by item category and by the month in which the order was created. Items created close to the extraction date may not have finished the process, so a missing `Clear Invoice` for them is likely an open case and not a delay.
- Check whether the invoice or the goods receipt comes first in each category.
- Build a case-level summary table with one row per purchase item.

---

**Data citation:** van Dongen, B. (2019). *BPI Challenge 2019* (Version 1) [Dataset]. 4TU.Centre for Research Data. https://doi.org/10.4121/uuid:d06aff4b-79f0-45e6-8ec8-e19730c248f1
