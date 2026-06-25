# Setup Notes — Loading the Data into MySQL

How the source CSV files were loaded into MySQL before analysis.

## Approach

The five CSV files (`branches`, `customers`, `accounts`, `loans`, `transactions`)
were loaded into a MySQL database (`banking`) using **Python with pandas and
SQLAlchemy**. This is a clean, repeatable alternative to manual imports.

## Process

1. Read each CSV into a pandas DataFrame with `pd.read_csv()`.
2. Create a SQLAlchemy engine pointing at the local MySQL server.
3. Write each DataFrame to a table with `DataFrame.to_sql()`.

```python
import os
from urllib.parse import quote_plus
from dotenv import load_dotenv
import pandas as pd
from sqlalchemy import create_engine

# Load CSVs (stored in the data/ folder)
accounts_df     = pd.read_csv("data/accounts.csv")
branches_df     = pd.read_csv("data/branches.csv")
customers_df    = pd.read_csv("data/customers.csv")
loans_df        = pd.read_csv("data/loans.csv")
transactions_df = pd.read_csv("data/transactions.csv")

# Connect to MySQL — credentials kept out of code via a .env file
load_dotenv()
password = quote_plus(os.getenv("DB_PASSWORD"))
engine = create_engine(f"mysql+pymysql://root:{password}@localhost/banking")

# Upload
accounts_df.to_sql("accounts", con=engine, if_exists="replace", index=False)
branches_df.to_sql("branches", con=engine, if_exists="replace", index=False)
customers_df.to_sql("customers", con=engine, if_exists="replace", index=False)
loans_df.to_sql("loans", con=engine, if_exists="replace", index=False)
transactions_df.to_sql("transactions", con=engine, if_exists="replace", index=False)
```

## Security note

Database credentials are **not** hard-coded. The password is stored in a local
`.env` file (excluded from version control via `.gitignore`) and read at runtime
with `os.getenv()`. A `.env.example` documents the required variable without
exposing the secret:

```
DB_PASSWORD=your_password_here
```
