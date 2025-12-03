A. Given the below schema for a hotel management system, write appropriate query to answer the following :- 
--- For every user in the system, get the user_id and last booked room_no 
SELECT 
    u.user_id,
    b.room_no
FROM users u
LEFT JOIN bookings b 
    ON b.user_id = u.user_id
WHERE b.booking_date = (
    SELECT MAX(b2.booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);
---Get booking_id and total billing amount of every booking created in November, 2021 
SELECT 
    bc.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM booking_commercials bc
JOIN items i 
    ON bc.item_id = i.item_id
JOIN bookings b 
    ON b.booking_id = bc.booking_id
WHERE MONTH(b.booking_date) = 11
  AND YEAR(b.booking_date) = 2021
GROUP BY bc.booking_id;
---Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000
SELECT 
    bc.bill_id,
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i 
    ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;
--Determine the most ordered and least ordered item of each month of year 2021
WITH item_month_summary AS (
    SELECT
        i.item_id,
        i.item_name,
        MONTH(bc.bill_date) AS month_no,
        SUM(bc.item_quantity) AS total_qty
    FROM booking_commercials bc
    JOIN items i 
        ON bc.item_id = i.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY i.item_id, i.item_name, MONTH(bc.bill_date)
),
ranked_items AS (
    SELECT 
        *,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty DESC) AS most_rank,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty ASC) AS least_rank
    FROM item_month_summary
)
SELECT 
    month_no,
    item_name AS most_ordered_item,
    total_qty AS quantity
FROM ranked_items
WHERE most_rank = 1
UNION ALL
SELECT 
    month_no
 item_name AS least_ordered_item,
    total_qty AS quantity
FROM ranked_items
WHERE least_rank = 1
ORDER BY month_no;
--Find the customers with the second highest bill value of each month of year 2021
WITH bill_totals AS (
    SELECT 
        bc.bill_id,
        b.user_id,
        MONTH(bc.bill_date) AS month_no,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON b.booking_id = bc.booking_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY bc.bill_id, b.user_id, MONTH(bc.bill_date)
),
ranked_bills AS (
    SELECT 
        *,
        DENSE_RANK() OVER (PARTITION BY month_no ORDER BY bill_amount DESC) AS bill_rank
    FROM bill_totals
)
SELECT 
    month_no,
    user_id,
    bill_id,
    bill_amount
FROM ranked_bills
WHERE bill_rank = 2
ORDER BY month_no;
