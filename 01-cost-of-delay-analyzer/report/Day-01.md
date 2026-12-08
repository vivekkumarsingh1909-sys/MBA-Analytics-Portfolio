# Day 1: Project Setup, Data Acquisition and CSV Conversion
 
**Project:** Cost of Delay Analyzer
**Goal of the day:** Set up the project, get the dataset, and convert it into a CSV file that can be loaded into PostgreSQL on Day 2.
 
---
 
## Work done
 
1. **Defined the problem and objectives.** I wrote a problem statement and five objectives for the project, so that every later step stays linked to one clear business question: how much does delay in the purchase-to-pay process cost a company, and which cases are likely to be delayed?
 
2. **Created the GitHub repository.** I made a public repository named *MBA-Analytics-Portfolio* and, inside it, a folder `01-cost-of-delay-analyzer` with a README containing the problem statement, objectives, tools and data source.
 
3. **Selected and downloaded the dataset.** I chose the BPI Challenge 2019 purchase-order event log (about 695 MB, `.xes` format). It is real, publicly available data and has the three fields this project needs: case ID, activity and timestamp.
 
4. **Verified the source and citation.** I checked the dataset's official DataCite record and noted the exact citation. The dataset is shared under a Creative Commons Attribution (CC BY) licence, so credit to the author is required. The raw data is not uploaded to this repository.
 
5. **Studied the XES format.** XES (eXtensible Event Stream) is an XML-based standard for process event logs, organised as Log → Trace → Event. It cannot be opened directly in Excel, Power BI or PostgreSQL, so it has to be converted to CSV first.
 
6. **Set up the working environment.** I installed the Python libraries *pandas* and *pm4py* using pip, and set up VS Code with a separate project folder for the raw data, so that the large file is never uploaded to GitHub.
 
7. **Converted the XES file to CSV.** I wrote a Python script (`convert.py`) that reads the XES file with pm4py, prints the size and column names, and saves the data as `bpi2019.csv`.
 
   Result:
   - **1,595,923 rows** (one row per event)
   - **21 columns**
   - **251,734 cases** (purchase items), which matches the dataset description
 
8. **Understood the columns.** Of the 21 columns, 5 belong to each event and 16 describe the case.
 
---
 
## Columns in the dataset
 
| Purpose | Column(s) |
|---|---|
| Case ID (one purchase item) | `case:concept:name` |
| Activity (process stage) | `concept:name` |
| Timestamp | `time:timestamp` |
| Who performed the step | `org:resource`, `User` |
| Amount (anonymized) | `Cumulative net worth (EUR)` |
| Vendor | `case:Vendor`, `case:Name` |
| Company (subsidiary) | `case:Company` |
| Item category and type | `case:Item Category`, `case:Item Type` |
| Spend area | `case:Spend area text`, `case:Sub spend area text`, `case:Spend classification text` |
| Purchase document details | `case:Purchasing Document`, `case:Item`, `case:Document Type`, `case:Purch. Doc. Category name` |
| Matching flags | `case:GR-Based Inv. Verif.`, `case:Goods Receipt`, `case:Source` |
 
---
 
## Challenges faced
 
**1. The first version of the script was wrong (AttributeError).**
The first runs stopped with `AttributeError: 'function' object has no attribute 'shape'`. This means the variable `df` held a function instead of a table, so the XES file had not actually been read. The likely reason was that `read_xes` was not called properly with brackets and the file path, so Python stored the function itself in `df`. I cleared the script, wrote it again in a clean form (path stored in a variable, then `df = pm4py.read_xes(path)`), and the file was read correctly after that.
 
**2. MemoryError.**
After the code was fixed, the script stopped with a `MemoryError`, because pm4py loads the whole file of about 1.6 million events into memory at once. After freeing up memory on the laptop, the script ran successfully and created `bpi2019.csv`.
 
**What I learned:** an error message names the exact line and reason, so reading it carefully is the fastest way to debug. Also, large event logs need enough free RAM, and if memory is still short, the file can be read in smaller parts instead of all at once.
 
---
 
## The conversion script
 
```python
import pm4py
 
path = r"<path to BPI_Challenge_2019.xes>"
df = pm4py.read_xes(path)
print(type(df))
print(df.shape)
print(df.columns.tolist())
df.to_csv("bpi2019.csv", index=False)
print("Done")
```
 
What each line does:
- `read_xes(path)` reads the XES file and builds a table (DataFrame) in memory.
- `df.shape` shows (rows, columns), and `df.columns.tolist()` lists the column names.
- `to_csv(...)` saves the table as `bpi2019.csv`; `index=False` stops pandas from adding an extra row-number column.
 
---
 
## Output of the day
 
- `bpi2019.csv` (kept on my computer, not uploaded because of its size and the dataset licence)
- `convert.py` (the script above)
