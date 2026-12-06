-- PesaPap Growth Analytics
-- SQL business questions and data validation
-- Database: pesapap.db

-- Validation: Check whether any transaction references a missing user.
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT t.txn_id) AS unique_transaction_ids,
    COUNT(DISTINCT t.user_id) AS users_with_transactions,
    SUM(CASE WHEN u.user_id IS NULL THEN 1 ELSE 0 END) AS orphan_transactions,
    SUM(CASE WHEN t.amount <= 0 THEN 1 ELSE 0 END) AS non_positive_amounts
FROM transactions AS t
LEFT JOIN users AS u
    ON t.user_id = u.user_id;


-- Question (a): How many users signed up in each county?
SELECT
    county,
    COUNT(*) AS total_users
FROM users
GROUP BY county
ORDER BY total_users DESC;

