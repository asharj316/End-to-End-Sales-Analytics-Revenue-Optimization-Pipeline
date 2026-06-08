import pandas as pd
from sqlalchemy import create_engine


DATABASE_URL = "postgresql://postgres:cjinthehood@localhost:5432/postgres"
engine = create_engine(DATABASE_URL)

print("data extracted")


# 'final_report' se pehle SELECT * FROM lagana lazmi hai!
df_final = pd.read_sql_query("SELECT * FROM final_report;", engine)

print("convreted to dataframe")


output_path = "D:/Course/Project/salesmind_flat_final_master.csv"
df_final.to_csv(output_path, index=False)

print(f"Data exported to {output_path}")