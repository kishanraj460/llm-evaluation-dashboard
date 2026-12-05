"""Export the master workbook to CSV (UTF-8 with BOM so Excel shows Hindi correctly)."""
import pandas as pd

df = pd.read_excel("data/FINAL_MASTER_EVAL_DATA.xlsx", sheet_name="master_llm_eval_data")
df.to_csv("data/FINAL_MASTER_EVAL_DATA.csv", index=False, encoding="utf-8-sig")
print(f"Exported {len(df)} rows")
