import pandas as pd

pd.set_option("display.max_rows", None)

df = pd.read_csv("data/raw/incident_event_log.csv", na_values="?", low_memory=False)
latest = df.sort_values("sys_mod_count").drop_duplicates("number", keep="last")

print("Missing values per column:")
print(latest.isna().sum())

print(latest[["opened_at", "resolved_at", "closed_at"]].head())

print(latest["made_sla"].value_counts())
print(latest["priority"].value_counts())
print(latest["incident_state"].value_counts())