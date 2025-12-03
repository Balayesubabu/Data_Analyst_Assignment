B. SQL Queries (Clinic Management System)
--Find the revenue we got from each sales channel in a given year.
SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021          -- given year
GROUP BY sales_channel;
--Find top 10 most valuable customers for a given year.
SELECT 
    cs.uid,
    c.name,
    SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN customer c ON cs.uid = c.uid
WHERE YEAR(cs.datetime) = 2021       -- given year
GROUP BY cs.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;
---Month-wise revenue, expense, profit & status for a given year.
SELECT 
    MONTH(cs.datetime) AS month,
    COALESCE(SUM(cs.amount), 0) AS revenue,
    COALESCE(SUM(e.amount), 0) AS expense,
    (COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0)) AS profit,
    CASE 
        WHEN (COALESCE(SUM(cs.amount), 0) - COALESCE(SUM(e.amount), 0)) >= 0 
        THEN 'Profitable'
        ELSE 'Not-Profitable'
    END AS status
FROM clinic_sales cs
LEFT JOIN expenses e 
    ON MONTH(cs.datetime) = MONTH(e.datetime)
   AND YEAR(cs.datetime) = YEAR(e.datetime)
WHERE YEAR(cs.datetime) = 2021
GROUP BY MONTH(cs.datetime)
ORDER BY month;
--For each city, find the most profitable clinic for a given month.
WITH revenue AS (
    SELECT 
        cid,
        SUM(amount) AS rev
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021 AND MONTH(datetime) = 9    -- given month
    GROUP BY cid
),
expense AS (
    SELECT 
        cid,
        SUM(amount) AS exp
    FROM expenses
    WHERE YEAR(datetime) = 2021 AND MONTH(datetime) = 9
    GROUP BY cid
),
profit AS (
    SELECT 
        c.cid,
        c.city,
        COALESCE(r.rev, 0) - COALESCE(e.exp, 0) AS profit
    FROM clinics c
    LEFT JOIN revenue r ON c.cid = r.cid
    LEFT JOIN expense e ON c.cid = e.cid
)
SELECT p.city, p.cid AS clinic_id, p.profit
FROM profit p
JOIN (
    SELECT city, MAX(profit) AS max_profit
    FROM profit
    GROUP BY city
) mp 
ON p.city = mp.city AND p.profit = mp.max_profit;
-- For each state, find the second least profitable clinic for a given    month
WITH revenue AS (
    SELECT cid, SUM(amount) AS rev
    FROM clinic_sales
    WHERE YEAR(datetime) = 2021 AND MONTH(datetime) = 9
    GROUP BY cid
),
expense AS (
    SELECT cid, SUM(amount) AS exp
    FROM expenses
    WHERE YEAR(datetime) = 2021 AND MONTH(datetime) = 9
    GROUP BY cid
),
profit AS (
    SELECT 
        c.cid,
        c.state,
        COALESCE(r.rev, 0) - COALESCE(e.exp, 0) AS profit
    FROM clinics c
    LEFT JOIN revenue r ON c.cid = r.cid
    LEFT JOIN expense e ON c.cid = e.cid
),
ranked AS (
    SELECT 
        cid,
        state,
        profit,
        DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rnk
    FROM profit
)
SELECT state, cid AS clinic_id, profit
FROM ranked
WHERE rnk = 2;


