/* A. Given the below schema for a hotel management system, write appropriate query to answer the following :- */
/* 1. For every user in the system, get the user_id and last booked room_no. */

SELECT user_id, room_no
FROM (
    SELECT user_id, room_no, 
           ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) AS rn
    FROM bookings
) ranked
WHERE rn = 1;

/*2. Get booking_id and total billing amount of every booking created in November, 2021*/
SELECT booking_id, total_amount
FROM bookings
WHERE MONTH(booking_date) = 11 AND YEAR(booking_date) = 2021; 

/*3. Get bill_id and bill amount of all the bills raised in October, 2021 having bill amount >1000*/
SELECT bill_id, bill_amount
FROM bills
WHERE MONTH(bill_date) = 10 AND YEAR(bill_date) = 2021 AND bill_amount > 1000;

/*4. Determine the most ordered and least ordered item of each month of year 2021*/
WITH item_counts AS (
    SELECT item_id,
           MONTH(bill_date) AS month,
           SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE YEAR(bill_date) = 2021
    GROUP BY item_id, MONTH(bill_date)
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total_qty DESC) AS max_rank,
           RANK() OVER (PARTITION BY month ORDER BY total_qty ASC) AS min_rank
    FROM item_counts
)
SELECT * FROM ranked
WHERE max_rank = 1 OR min_rank = 1;

/*5. Find the customers with the second highest bill value of each month of year 2021*/

WITH bills AS (
    SELECT b.user_id,
           MONTH(bc.bill_date) AS month,
           SUM(i.item_rate * bc.item_quantity) AS total_bill
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    JOIN bookings b ON bc.booking_id = b.booking_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY b.user_id, MONTH(bc.bill_date)
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total_bill DESC) AS rnk
    FROM bills
)
SELECT * FROM ranked
WHERE rnk = 2;




/* B For the below schema for a clinic management system, provide queries that solve for below questions :-*/

/*1. Find the revenue we got from each sales channel in a given year.*/
SELECT sales_channel, SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(sale_date) = 2021
GROUP BY sales_channel;

/*2. Find top 10 the most valuable customers for a given year*/
SELECT ui.uid, ui.customer_name,
       SUM(cs.amount) AS total_spent
FROM clinic_sales cs
JOIN user_info ui ON cs.uid = ui.uid
WHERE YEAR(cs.sale_date) = 2021
GROUP BY cs.uid, ui.customer_name
ORDER BY total_spent DESC
LIMIT 10;

/*3. Find month wise revenue, expense, profit, status (profitable / not-profitable) for a given year*/
SELECT MONTH(sale_date) AS month,
       SUM(CASE WHEN sale_type = 'revenue' THEN amount ELSE 0 END) AS total_revenue,
       SUM(CASE WHEN sale_type = 'expense' THEN amount ELSE 0 END) AS total_expense,
       SUM(CASE WHEN sale_type = 'revenue' THEN amount ELSE -amount END) AS profit,
       CASE WHEN SUM(CASE WHEN sale_type = 'revenue' THEN amount ELSE -amount END) > 0 THEN 'Profitable' ELSE 'Not-Profitable' END AS status
FROM clinic_sales
WHERE YEAR(sale_date) = 2021
GROUP BY MONTH(sale_date)
ORDER BY month;

/*4. For each city find the most profitable clinic for a given month*/
WITH clinic_profit AS (
    SELECT c.city, c.clinic_id, c.clinic_name,
           MONTH(cs.sale_date) AS month,
           SUM(CASE WHEN cs.sale_type = 'revenue' THEN cs.amount ELSE -cs.amount END) AS profit,
           RANK() OVER (PARTITION BY c.city, MONTH(cs.sale_date) ORDER BY SUM(CASE WHEN cs.sale_type = 'revenue' THEN cs.amount ELSE -cs.amount END) DESC) AS rnk
    FROM clinic_sales cs
    JOIN clinics c ON cs.clinic_id = c.clinic_id
    WHERE YEAR(cs.sale_date) = 2021
    GROUP BY c.city, c.clinic_id, c.clinic_name, MONTH(cs.sale_date)
)
SELECT city, clinic_id, clinic_name, month, profit
FROM clinic_profit
WHERE rnk = 1;

/*5. For each state find the second least profitable clinic for a given month*/
WITH clinic_profit AS (
    SELECT c.state, c.clinic_id, c.clinic_name,
           MONTH(cs.sale_date) AS month,
           SUM(CASE WHEN cs.sale_type = 'revenue' THEN cs.amount ELSE -cs.amount END) AS profit,
           RANK() OVER (PARTITION BY c.state, MONTH(cs.sale_date) ORDER BY SUM(CASE WHEN cs.sale_type = 'revenue' THEN cs.amount ELSE -cs.amount END) ASC) AS rnk
    FROM clinic_sales cs
    JOIN clinics c ON cs.clinic_id = c.clinic_id
    WHERE YEAR(cs.sale_date) = 2021
    GROUP BY c.state, c.clinic_id, c.clinic_name, MONTH(cs.sale_date)
)
SELECT state, clinic_id, clinic_name, month, profit
FROM clinic_profit
WHERE rnk = 2;
