/* ============================================================
   Case Study #1 – Danny's Diner
   8 Week SQL Challenge by Danny Ma
   Source: https://8weeksqlchallenge.com/case-study-1/
   Dialect: PostgreSQL 13
   ============================================================ */

-- 1. What is the total amount each customer spent at the restaurant?
SELECT s.customer_id,
       SUM(m.price) AS total_amount
FROM dannys_diner.sales s
JOIN dannys_diner.menu m ON m.product_id = s.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id;


-- 2. How many days has each customer visited the restaurant?
SELECT customer_id,
       COUNT(DISTINCT order_date) AS visit_days
FROM dannys_diner.sales
GROUP BY customer_id
ORDER BY customer_id;


-- 3. What was the first item from the menu purchased by each customer?
--    Data has day-level precision, so I use product_id as a tie-breaker.
WITH ranked AS (
    SELECT customer_id,
           order_date,
           product_id,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY order_date, product_id
           ) AS rn
    FROM dannys_diner.sales
)
SELECT r.customer_id, r.order_date, m.product_name
FROM ranked r
JOIN dannys_diner.menu m ON m.product_id = r.product_id
WHERE r.rn = 1
ORDER BY r.customer_id;


-- 4. What is the most purchased item on the menu and how many times
--    was it purchased by all customers?
SELECT m.product_name,
       COUNT(*) AS times_purchased
FROM dannys_diner.sales s
JOIN dannys_diner.menu m ON m.product_id = s.product_id
GROUP BY m.product_id, m.product_name
ORDER BY times_purchased DESC
LIMIT 1;


-- 5. Which item was the most popular for each customer?
--    ROW_NUMBER + product_id tie-breaker gives exactly one item per customer.
WITH product_buyed AS (
    SELECT customer_id, product_id, COUNT(*) AS cnt
    FROM dannys_diner.sales
    GROUP BY customer_id, product_id
),
ranked AS (
    SELECT customer_id,
           product_id,
           cnt,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY cnt DESC, product_id
           ) AS rn
    FROM product_buyed
)
SELECT r.customer_id, m.product_name, r.cnt
FROM ranked r
JOIN dannys_diner.menu m ON m.product_id = r.product_id
WHERE r.rn = 1
ORDER BY r.customer_id;


-- 6. Which item was purchased first by the customer after they became a member?
--    >= join_date: the join day itself counts as "after becoming a member".
WITH after_join AS (
    SELECT m.customer_id, s.order_date, s.product_id
    FROM dannys_diner.members m
    JOIN dannys_diner.sales s ON s.customer_id = m.customer_id
    WHERE s.order_date >= m.join_date
),
ranked AS (
    SELECT customer_id,
           order_date,
           product_id,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY order_date, product_id
           ) AS rn
    FROM after_join
)
SELECT r.customer_id, r.order_date, m.product_name
FROM ranked r
JOIN dannys_diner.menu m ON m.product_id = r.product_id
WHERE r.rn = 1
ORDER BY r.customer_id;


-- 7. Which item was purchased just before the customer became a member?
--    order_date DESC + product_id tie-breaker => last purchase before joining.
WITH before_join AS (
    SELECT m.customer_id, s.order_date, s.product_id
    FROM dannys_diner.members m
    JOIN dannys_diner.sales s ON s.customer_id = m.customer_id
    WHERE s.order_date < m.join_date
),
ranked AS (
    SELECT customer_id,
           order_date,
           product_id,
           ROW_NUMBER() OVER (
               PARTITION BY customer_id
               ORDER BY order_date DESC, product_id
           ) AS rn
    FROM before_join
)
SELECT r.customer_id, r.order_date, m.product_name
FROM ranked r
JOIN dannys_diner.menu m ON m.product_id = r.product_id
WHERE r.rn = 1
ORDER BY r.customer_id;


-- 8. What is the total items and amount spent for each member
--    before they became a member?
SELECT m.customer_id,
       COUNT(*)      AS total_items,
       SUM(me.price) AS total_amount
FROM dannys_diner.members m
JOIN dannys_diner.sales s ON s.customer_id = m.customer_id
JOIN dannys_diner.menu me ON me.product_id = s.product_id
WHERE s.order_date < m.join_date
GROUP BY m.customer_id
ORDER BY m.customer_id;


-- 9. If each $1 spent equates to 10 points and sushi has a 2x points
--    multiplier – how many points would each customer have?
--    Single-pass version with CASE WHEN (replaces the two-CTE + UNION ALL approach).
SELECT s.customer_id,
       SUM(
           me.price * 10 *
           CASE WHEN me.product_name = 'sushi' THEN 2 ELSE 1 END
       ) AS total_points
FROM dannys_diner.sales s
JOIN dannys_diner.menu me ON me.product_id = s.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id;


-- 10. In the first week after a customer joins the program (including
--     their join date) they earn 2x points on all items, not just sushi –
--     how many points do customer A and B have at the end of January?
--     Interpretation: full rules — 2x on everything in week 1, and sushi
--     keeps its 2x multiplier outside week 1 as well.
SELECT s.customer_id,
       SUM(
           CASE
               WHEN s.order_date >= m.join_date
                AND s.order_date < m.join_date + INTERVAL '7 days'
                   THEN me.price * 10 * 2
               WHEN me.product_name = 'sushi'
                   THEN me.price * 10 * 2
               ELSE me.price * 10
           END
       ) AS points
FROM dannys_diner.sales s
JOIN dannys_diner.menu me ON me.product_id = s.product_id
JOIN dannys_diner.members m ON m.customer_id = s.customer_id
WHERE s.order_date <= '2021-01-31'
GROUP BY s.customer_id
ORDER BY s.customer_id;
