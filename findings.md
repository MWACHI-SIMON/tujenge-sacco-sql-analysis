# Key Findings — Tujenge SACCO Analysis

A plain-language summary of what the SQL analysis revealed. (Figures come from the
synthetic dataset; the *reasoning* is what matters here.)

## 1. Membership is evenly distributed across branches

Members are spread fairly evenly across all 10 branches (roughly 100–115 each).
In a real SACCO we would expect larger imbalances — e.g. an urban branch in
Nairobi dwarfing a rural one — so a very flat distribution like this is itself
worth noting. (Here it reflects how the synthetic data was generated.)

## 2. The loan book is young and growing

About 90% of loans are **Active**, with only a small share **Paid** or in
**Default**. This is the expected shape for a lender founded relatively recently:
most loans are still running and few have reached maturity.

## 3. Loan accounts hold a "zero balance" — a data-sourcing lesson

When summing balances by account type, **Loan accounts show a total balance of
zero.** This is by design: a loan's value lives in the `loans` table (linked via
`LoanAccountID`), not in `accounts.Balance`.

**Why it matters:** anyone reporting "total funds" by naively summing account
balances would silently exclude the entire loan book. The lesson is to understand
where each figure actually lives before aggregating.

## 4. Total lending vs. loan size tell different stories

Personal loans make up the largest share of the book *by total amount* — but
mainly because there are more of them, not because they are large. Student loans
have the **highest average size** despite a smaller count. "Where is lending
concentrated?" therefore has two valid answers (by volume vs. by individual size),
and a good report distinguishes them.

## 5. Default rates: read the denominator, not just the percentage

Default rate by loan type (ordered highest first):

| Loan Type | Total Loans | Defaults | Default Rate |
|---|---|---|---|
| Car Loan | 74 | 6 | 8.11% |
| Mortgage | 90 | 6 | 6.67% |
| Business | 90 | 5 | 5.56% |
| Personal | 104 | 3 | 2.88% |
| Student Loan | 70 | 2 | 2.86% |

On the surface: *"Car Loans are the riskiest product."*

**But the caveat is the real insight.** Every rate is built on a tiny number of
defaults (2–6 loans). Car Loan and Mortgage have the *same* 6 defaults — Car Loan
only ranks higher because it has fewer total loans. If one or two borrowers had
repaid instead, the ranking would reshuffle. With samples this small, the
*ordering* is fragile.

**Responsible reporting:** *"Car Loans show the highest default rate (8.1%), but
all loan types fall within a narrow band built on small default counts (2–6 each).
The differences may not be statistically meaningful; a larger sample or longer
observation window is needed before treating any product as materially riskier."*

A precise-looking percentage is only as trustworthy as the count beneath it.
