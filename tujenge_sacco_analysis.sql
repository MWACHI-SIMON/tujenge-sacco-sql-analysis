/* ============================================================================
   TUJENGE SACCO — Membership & Loan Portfolio Analysis
   Author: Simon Mwachi Masaba
   Tool:   MySQL 8
   ----------------------------------------------------------------------------
   Tujenge SACCO is a Kenyan savings & credit cooperative (founded 2015) serving
   ~1,000 members across 10 branches. This script explores the membership base,
   account holdings, and loan portfolio health to support data-driven decisions
   by management.

   Tables: branches, customers, accounts, loans, transactions
   ============================================================================ */

USE banking;

/* ----------------------------------------------------------------------------
   SECTION 1 — MEMBERSHIP OVERVIEW
   ---------------------------------------------------------------------------- */

-- Q1. Total number of members
SELECT COUNT(*) AS total_members
FROM customers;

-- Q2. Members per branch (most to least).
--     LEFT JOIN ensures every branch appears, even one with zero members.
SELECT b.BranchID,
       b.Location,
       COUNT(c.CustomerID) AS no_of_members
FROM branches b
LEFT JOIN customers c ON b.BranchID = c.BranchID
GROUP BY b.BranchID, b.Location
ORDER BY no_of_members DESC;

-- Q3. Gender breakdown of membership
SELECT Gender,
       COUNT(*) AS member_count
FROM customers
GROUP BY Gender;


/* ----------------------------------------------------------------------------
   SECTION 2 — ACCOUNTS & BALANCES
   ---------------------------------------------------------------------------- */

-- Q4. Number of accounts by type
SELECT Type,
       COUNT(*) AS count_of_type
FROM accounts
GROUP BY Type
ORDER BY count_of_type DESC;

-- Q5. Total and average balance per account type.
--     NOTE: Loan accounts show a balance of 0 here by design — a loan's value
--     is held in the loans table (linked via LoanAccountID), not in
--     accounts.Balance. Summing balances alone therefore EXCLUDES the loan book.
SELECT Type,
       SUM(Balance)            AS total_balance,
       ROUND(AVG(Balance), 2)  AS avg_balance
FROM accounts
GROUP BY Type
ORDER BY total_balance DESC;

-- Q6. Members whose TOTAL balance across all accounts exceeds 1,000,000 KES.
--     Aggregates are filtered with HAVING (not WHERE), since the SUM only
--     exists after grouping.
SELECT c.FullName,
       SUM(a.Balance) AS total_balance
FROM customers c
JOIN accounts a ON c.CustomerID = a.CustomerID
GROUP BY c.CustomerID, c.FullName
HAVING total_balance > 1000000
ORDER BY total_balance DESC;


/* ----------------------------------------------------------------------------
   SECTION 3 — LOAN PORTFOLIO HEALTH
   ---------------------------------------------------------------------------- */

-- Q7. Loan count and total amount by status (Active / Paid / Default)
SELECT Status,
       COUNT(LoanID) AS loan_count,
       SUM(Amount)   AS loan_amount
FROM loans
GROUP BY Status
ORDER BY loan_amount DESC;

-- Q8. Loan book by product type: volume, total lent, and average loan size
SELECT LoanType,
       COUNT(LoanID)           AS no_of_loans,
       SUM(Amount)             AS total_amount_lent,
       ROUND(AVG(Amount), 2)   AS avg_loan_size
FROM loans
GROUP BY LoanType
ORDER BY total_amount_lent DESC;

-- Q9. Default rate by loan type (conditional aggregation).
--     The defaulted-loan count is reported ALONGSIDE the rate on purpose:
--     with few total defaults, a percentage built on 2–6 loans is fragile and
--     should not be read as a precise ranking. (See findings.md.)
SELECT LoanType,
       COUNT(LoanID) AS total_no_of_loans,
       SUM(CASE WHEN Status = 'Default' THEN 1 ELSE 0 END) AS no_of_defaulted_loans,
       ROUND(
           SUM(CASE WHEN Status = 'Default' THEN 1 ELSE 0 END) / COUNT(LoanID) * 100.0,
           2
       ) AS default_rate_pct
FROM loans
GROUP BY LoanType
ORDER BY default_rate_pct DESC;
