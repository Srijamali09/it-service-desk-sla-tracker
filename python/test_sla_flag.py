# Load pandas and give it the short name pd
import pandas as pd

# Read the CSV (same as before)
df = pd.read_csv("data/raw/incident_event_log.csv", na_values="?", low_memory=False)

# Convert the date columns from text into real dates
# The format is day/month/year hour:minute, for example 28/3/2016 10:36
for col in ["opened_at", "resolved_at", "closed_at"]:
    df[col] = pd.to_datetime(df[col], format="%d/%m/%Y %H:%M")

# Keep only the latest row for each incident (copy() gives us our own table to add columns to)
latest = df.sort_values("sys_mod_count").drop_duplicates("number", keep="last").copy()

# Resolution time in hours = resolved time minus opened time
latest["resolution_hours"] = (latest["resolved_at"] - latest["opened_at"]).dt.total_seconds() / 3600

# Closing time in hours = closed time minus opened time
latest["closed_hours"] = (latest["closed_at"] - latest["opened_at"]).dt.total_seconds() / 3600

# TEST 1: is the made_sla = True group faster than the False group?
# count = incidents with a resolution time, median = the middle value, mean = the average
print("Resolution hours by made_sla:")
print(latest.groupby("made_sla")["resolution_hours"].agg(["count", "median", "mean"]).round(1))

# TEST 1b: the same comparison inside each priority
print("Resolution hours by priority and made_sla:")
print(latest.groupby(["priority", "made_sla"])["resolution_hours"].agg(["count", "median"]).round(1))

# TEST 2: a resolution time below zero would mean the data has an error
print("Resolved before opened:", (latest["resolution_hours"] < 0).sum())

# TEST 3: the incidents that have no resolved_at in their latest row
missing = latest[latest["resolved_at"].isna()]
print("Incidents with no resolved_at:", len(missing))

# Do these incidents have a resolved_at in any earlier row?
ever_resolved = df[df["resolved_at"].notna()]["number"].unique()
print("Of these, resolved_at exists in an earlier row:", missing["number"].isin(ever_resolved).sum())

# What is made_sla for them, and how long did they take to close?
print(missing["made_sla"].value_counts())
print(missing["closed_hours"].describe().round(1))