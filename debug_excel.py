
import pandas as pd
try:
    df = pd.read_excel('data/jobs_master.xlsx')
    print("Columns:", df.columns.tolist())
    print("First row sample:", df.iloc[0].to_dict())
except Exception as e:
    print(e)
