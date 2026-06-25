# Tujenge SACCO — Membership & Loan Portfolio Analysis (SQL)

A SQL analysis of a Kenyan savings and credit cooperative (SACCO), exploring its
membership base, account holdings, and loan portfolio health to support
data-driven management decisions.

> **Note on the data:** *Tujenge SACCO* is a fictional institution and the
> dataset is fully synthetic, created for portfolio and skills-demonstration
> purposes. No real member or client data is used.

---

## Background

Tujenge SACCO is a Kenyan savings & credit cooperative founded in 2015, serving
roughly 1,000 members through 10 branches nationwide. Members save, hold
current/investment accounts, and borrow across five loan products. As the book
has grown, management wants to understand: *Who are our members? How do branches
compare? How healthy is the loan portfolio, and where is risk building?*

This project answers those questions in SQL.

## Tools

- **MySQL 8** — all analysis
- **Python (pandas + SQLAlchemy)** — used to load the source CSVs into MySQL
  (see `setup_notes.md`)

## Dataset

Five related tables:

| Table | Description | Key columns |
|---|---|---|
| `branches` | The 10 branches | BranchID, Location, Region, Manager |
| `customers` | ~1,000 members | CustomerID, FullName, Age, Income, BranchID, JoinDate |
| `accounts` | Members' accounts (1–3 each) | AccountID, CustomerID, Type, Balance, CreditScore |
| `loans` | Loan records | LoanID, CustomerID, LoanAccountID, Amount, LoanType, Status |
| `transactions` | Account transactions | TransactionID, AccountID, Date, Amount, Type, Status |

**Relationships:** customers belong to branches; accounts and loans belong to
customers; transactions belong to accounts; each loan links to its loan account
via `LoanAccountID`.

## The Analysis

The full, commented query script is in
[`tujenge_sacco_analysis.sql`](tujenge_sacco_analysis.sql), organised in three
sections:

**1. Membership overview** — total members, distribution by branch, gender split.

**2. Accounts & balances** — accounts by type, total/average balances, and
high-value members (>1M KES total holdings).

**3. Loan portfolio health** — loan status breakdown, lending by product type,
and **default rate by loan type**.

## Key Findings

A short summary of insights — including an important caveat about reading default
rates — is in [`findings.md`](findings.md). Highlights:

- Membership is spread fairly evenly across the 10 branches.
- The loan book is dominated by **Active** loans (~90%), consistent with a young,
  growing lender.
- **Loan-type accounts carry a zero balance** in the accounts table by design —
  a reminder to source loan values from the `loans` table, not account balances.
- Car Loans show the highest default rate (~8%), but **all default rates rest on
  very small default counts**, so the ranking should be treated as indicative,
  not definitive.

## Skills Demonstrated

- Multi-table **JOINs** (INNER and LEFT) and understanding when each matters
- Aggregation: `COUNT`, `SUM`, `AVG`, `GROUP BY`
- Filtering aggregates with **`HAVING`** vs row filtering with `WHERE`
- **Conditional aggregation** (`SUM(CASE WHEN ...)`) for metrics like default rate
- Decimal-safe percentage calculation and `ROUND`
- **Critical interpretation** of results (e.g. small-sample caveats on rates)

## Repository Contents

| File | Purpose |
|---|---|
| `README.md` | This case study |
| `tujenge_sacco_analysis.sql` | The full commented analysis |
| `findings.md` | Plain-language summary of insights |
| `setup_notes.md` | How the data was loaded into MySQL |
