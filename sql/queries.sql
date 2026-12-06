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


-- Question (b): What are the transaction volume and total value for each product?
SELECT
    product,
    COUNT(*) AS total_transactions,
    SUM(amount) AS total_transaction_value,
    ROUND(AVG(amount), 2) AS average_transaction_value
FROM transactions
GROUP BY product
ORDER BY total_transaction_value DESC;


-- Question (c): How many users came from each acquisition channel, and how many transacted?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT CASE
        WHEN t.txn_id IS NOT NULL THEN u.user_id
    END) AS transacting_users,
    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN t.txn_id IS NOT NULL THEN u.user_id
        END) / COUNT(DISTINCT u.user_id),
        2
    ) AS transacting_user_rate_pct
FROM users AS u
LEFT JOIN transactions AS t
    ON u.user_id = t.user_id
GROUP BY u.acquisition_channel
ORDER BY total_users DESC;

-- Question (d): Who are the top 10 users by total transaction value?
SELECT
    u.user_id,
    u.county,
    u.acquisition_channel,
    COUNT(t.txn_id) AS total_transactions,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM users AS u
INNER JOIN transactions AS t
    ON u.user_id = t.user_id
GROUP BY
    u.user_id,
    u.county,
    u.acquisition_channel
ORDER BY total_transaction_value DESC
LIMIT 10;

-- Question (e): What is the monthly transaction volume, value, and active user count?
SELECT
    strftime('%Y-%m', t.txn_date) AS transaction_month,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT t.user_id) AS active_users,
    ROUND(SUM(t.amount), 2) AS total_transaction_value
FROM transactions AS t
INNER JOIN users AS u
    ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date
GROUP BY strftime('%Y-%m', t.txn_date)
ORDER BY transaction_month;


-- Question (f): How do conversion rates compare between experiment groups A and B?
SELECT
    "group" AS experiment_group,
    COUNT(*) AS total_users,
    SUM(converted) AS converted_users,
    COUNT(*) - SUM(converted) AS non_converted_users,
    ROUND(AVG(converted) * 100, 2) AS conversion_rate_pct
FROM experiment
GROUP BY "group"
ORDER BY experiment_group;


-- Question (g): How does valid monthly transaction value change compared with the previous month?
WITH monthly_values AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS transaction_month,
        SUM(t.amount) AS total_transaction_value
    FROM transactions AS t
    INNER JOIN users AS u
        ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
    GROUP BY strftime('%Y-%m', t.txn_date)
),
monthly_comparison AS (
    SELECT
        transaction_month,
        total_transaction_value,
        LAG(total_transaction_value) OVER (
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_values
)
SELECT
    transaction_month,
    ROUND(total_transaction_value, 2) AS total_transaction_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    ROUND(
        100.0 * (total_transaction_value - previous_month_value)
        / NULLIF(previous_month_value, 0),
        2
    ) AS month_on_month_growth_pct,
    CASE
        WHEN previous_month_value IS NULL THEN 'No previous month'
        WHEN total_transaction_value > previous_month_value THEN 'Growth'
        WHEN total_transaction_value < previous_month_value THEN 'Decline'
        ELSE 'No change'
    END AS performance_status
FROM monthly_comparison
ORDER BY transaction_month;


-- Question (h): How does monthly transaction value by transaction-size category change over time?
WITH classified_transactions AS (
    SELECT
        strftime('%Y-%m', t.txn_date) AS transaction_month,
        t.amount,
        CASE
            WHEN t.amount >= 2000 THEN 'High Value'
            ELSE 'Lower Value'
        END AS transaction_category
    FROM transactions AS t
    INNER JOIN users AS u
        ON t.user_id = u.user_id
    WHERE t.txn_date >= u.signup_date
),
monthly_category_values AS (
    SELECT
        transaction_month,
        transaction_category,
        COUNT(*) AS total_transactions,
        SUM(amount) AS total_transaction_value
    FROM classified_transactions
    GROUP BY transaction_month, transaction_category
),
category_comparison AS (
    SELECT
        transaction_month,
        transaction_category,
        total_transactions,
        total_transaction_value,
        LAG(total_transaction_value) OVER (
            PARTITION BY transaction_category
            ORDER BY transaction_month
        ) AS previous_month_value
    FROM monthly_category_values
)
SELECT
    transaction_month,
    transaction_category,
    total_transactions,
    ROUND(total_transaction_value, 2) AS total_transaction_value,
    ROUND(previous_month_value, 2) AS previous_month_value,
    CASE
        WHEN previous_month_value IS NULL THEN 'No previous month'
        WHEN total_transaction_value > previous_month_value THEN 'Growth'
        WHEN total_transaction_value < previous_month_value THEN 'Decline'
        ELSE 'No change'
    END AS performance_status
FROM category_comparison
ORDER BY transaction_month, transaction_category;

