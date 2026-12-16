# Path lets us create folders safely
from pathlib import Path

# Load pandas and give it the short name pd
import pandas as pd

# Read the raw CSV (the original file is never changed)
df = pd.read_csv("data/raw/incident_event_log.csv", na_values="?", low_memory=False)

# Convert the date columns from text into real dates (day/month/year hour:minute)
for col in ["opened_at", "resolved_at", "closed_at"]:
    df[col] = pd.to_datetime(df[col], format="%d/%m/%Y %H:%M")

# Keep only the latest row for each incident
latest = df.sort_values("sys_mod_count").drop_duplicates("number", keep="last").copy()

# Keep only the columns we need for the analysis
columns_to_keep = [
    "number", "incident_state", "priority", "impact", "urgency",
    "category", "subcategory", "contact_type", "assignment_group",
    "made_sla", "reassignment_count", "reopen_count", "sys_mod_count",
    "opened_at", "resolved_at", "closed_at",
]
clean = latest[columns_to_keep].copy()

# Fill missing text values so no incident is lost when we group by them
clean["assignment_group"] = clean["assignment_group"].fillna("Unassigned")
clean["category"] = clean["category"].fillna("Unknown")
clean["subcategory"] = clean["subcategory"].fillna("Unknown")

# Resolution time in hours (stays empty when resolved_at is missing)
clean["resolution_hours"] = (
    (clean["resolved_at"] - clean["opened_at"]).dt.total_seconds() / 3600
).round(2)

# Turn made_sla (True/False) into sla_met (1/0), then remove the old column
clean["sla_met"] = clean["made_sla"].astype(int)
clean = clean.drop(columns=["made_sla"])

# Rename number to incident_id, which is clearer, and sort by opening time
clean = clean.rename(columns={"number": "incident_id"})
clean = clean.sort_values("opened_at")

# Safety check: every incident must appear exactly once
assert clean["incident_id"].is_unique

# Create the output folder if it does not exist, then save the clean data
Path("data/processed").mkdir(parents=True, exist_ok=True)
clean.to_csv("data/processed/incidents_clean.csv", index=False)

# Save a small random sample of 100 rows (the same 100 every time) for GitHub
clean.sample(100, random_state=42).to_csv("data/sample/incidents_sample.csv", index=False)

# Print a summary so we can check the result
print("Rows in clean table:", len(clean))
print("Missing resolution_hours:", clean["resolution_hours"].isna().sum())
print("SLA met share (%):", round(clean["sla_met"].mean() * 100, 1))
print(clean.dtypes)