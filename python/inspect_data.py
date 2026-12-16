import pandas as pd

df = pd.read_csv("data/raw/incident_event_log.csv", na_values="?", low_memory=False)

latest = df.sort_values("sys_mod_count").drop_duplicates("number", keep="last")

print("Total rows:", len(df))
print("Unique incidents:", len(latest))
print(df.columns.tolist())