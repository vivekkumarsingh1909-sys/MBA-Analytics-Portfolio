"""
Cost of Delay Analyzer
01_xes_to_csv.py  (Day 1)

Reads the BPI Challenge 2019 event log (XES format) and saves it as a CSV file,
so that it can be loaded into PostgreSQL.

Data: van Dongen, B. (2019). BPI Challenge 2019 (Version 1) [Dataset].
4TU.Centre for Research Data.
https://doi.org/10.4121/uuid:d06aff4b-79f0-45e6-8ec8-e19730c248f1

Requirements: pip install pandas pm4py
Note: the file has about 1.6 million events, so it needs enough free RAM.
Close other programs before running it.
"""

import pm4py

# Path of the downloaded XES file (change this to your own path)
path = r"<path to BPI_Challenge_2019.xes>"

# Read the XES file into a table (DataFrame)
df = pm4py.read_xes(path)

print(type(df))                 # should show a pandas DataFrame
print(df.shape)                 # (rows, columns): expected (1595923, 21)
print(df.columns.tolist())      # names of all columns

# Save the table as a CSV file in the same folder as this script
df.to_csv("bpi2019.csv", index=False)
print("Done")
