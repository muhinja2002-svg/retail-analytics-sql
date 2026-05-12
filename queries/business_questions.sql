-- ============================================================
-- Retail Analytics SQL Case Study — Business Questions
-- Database: retail_db | Author: Rawlings Muhinja
-- Covers: Joins, CTEs, Window Functions, Aggregations, Subqueries
-- ============================================================


-- ── SECTION 1: REVENUE & SALES PERFORMANCE ──────────────────

-- Q1. What is the total revenue generated per month in 2024?
SELECT
    TO_CHAR(o.order_date, 'YYYY-MM')          AS month,
    COUNT(DISTINCT o.order_id)                 AS total_orders,
    SUM(oi.quantity * oi.unit_price)           AS gross_revenue,
    SUM(o.shipping_fee)                        AS shipping_revenue,
    SUM(oi.quantity * oi.unit_price)
        + SUM(o.shipping_fee)                  AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
  AND EXTRACT(YEAR FROM o.order_date) = 2024
GROUP BY TO_CHAR(o.order_date, 'YYYY-MM')
ORDER BY month;


-- Q2. Which are the top 5 best-selling products by revenue?
SELECT
    p.product_name,
    c.category_name,
    SUM(oi.quantity)                           AS units_sold,
    SUM(oi.quantity * oi.unit_price)           AS revenue,
    ROUND(
        100.0 * SUM(oi.quantity * oi.unit_price)
            / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 2
    )                                          AS revenue_pct
FROM order_items oi
JOIN products p  ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
JOIN orders o    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name, c.category_name
ORDER BY revenue DESC
LIMIT 5;


-- Q3. What is the gross profit margin per product?
SELECT
    p.product_name,
    SUM(oi.quantity * oi.unit_price)           AS revenue,
    SUM(oi.quantity * p.cost_price)            AS cogs,
    SUM(oi.quantity * (oi.unit_price - p.cost_price)) AS gross_profit,
    ROUND(
        100.0 * SUM(oi.quantity * (oi.unit_price - p.cost_price))
            / NULLIF(SUM(oi.quantity * oi.unit_price), 0), 2
    )                                          AS margin_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o   ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name
ORDER BY margin_pct DESC;


-- ── SECTION 2: CUSTOMER ANALYSIS ────────────────────────────

-- Q4. Who are the top 10 customers by lifetime value?
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name         AS customer_name,
    c.customer_tier,
    r.region_name,
    COUNT(DISTINCT o.order_id)                  AS total_orders,
    SUM(oi.quantity * oi.unit_price)            AS lifetime_value,
    MIN(o.order_date)                           AS first_order,
    MAX(o.order_date)                           AS last_order
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN regions r      ON c.region_id = r.region_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, customer_name, c.customer_tier, r.region_name
ORDER BY lifetime_value DESC
LIMIT 10;


-- Q5. What is the average order value (AOV) per customer tier?
WITH customer_orders AS (
    SELECT
        c.customer_tier,
        o.order_id,
        SUM(oi.quantity * oi.unit_price) AS order_value
    FROM customers c
    JOIN orders o       ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Delivered'
    GROUP BY c.customer_tier, o.order_id
)
SELECT
    customer_tier,
    COUNT(order_id)                         AS total_orders,
    ROUND(AVG(order_value), 2)              AS avg_order_value,
    ROUND(MIN(order_value), 2)              AS min_order_value,
    ROUND(MAX(order_value), 2)              AS max_order_value
FROM customer_orders
GROUP BY customer_tier
ORDER BY avg_order_value DESC;


-- Q6. Which customers have not placed an order in the last 90 days (churned)?
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name  AS customer_name,
    c.email,
    c.customer_tier,
    MAX(o.order_date)                   AS last_order_date,
    CURRENT_DATE - MAX(o.order_date)    AS days_since_last_order
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, customer_name, c.email, c.customer_tier
HAVING CURRENT_DATE - MAX(o.order_date) > 90
ORDER BY days_since_last_order DESC;


-- Q7. Rank customers by revenue using a window function.
SELECT
    c.first_name || ' ' || c.last_name                  AS customer_name,
    c.customer_tier,
    SUM(oi.quantity * oi.unit_price)                     AS total_spent,
    RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS revenue_rank,
    NTILE(4) OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS quartile
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, customer_name, c.customer_tier;


-- ── SECTION 3: PRODUCT & INVENTORY ──────────────────────────

-- Q8. Which products are at risk of stockout (stock < 30 units)?
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_qty,
    p.unit_price,
    CASE
        WHEN p.stock_qty = 0         THEN 'Out of Stock'
        WHEN p.stock_qty < 10        THEN 'Critical'
        WHEN p.stock_qty < 30        THEN 'Low'
        ELSE                              'Adequate'
    END AS stock_status
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.stock_qty < 30
ORDER BY p.stock_qty ASC;


-- Q9. What is the month-over-month revenue growth rate?
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_date)       AS month,
        SUM(oi.quantity * oi.unit_price)        AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'Delivered'
    GROUP BY DATE_TRUNC('month', o.order_date)
)
SELECT
    TO_CHAR(month, 'YYYY-MM')                   AS month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)          AS prev_month_revenue,
    ROUND(
        100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
            / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2
    )                                           AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;


-- Q10. Which category drives the highest revenue? (Recursive CTE for hierarchy)
WITH RECURSIVE cat_tree AS (
    SELECT category_id, category_name, parent_id, category_name AS path
    FROM categories WHERE parent_id IS NULL
    UNION ALL
    SELECT c.category_id, c.category_name, c.parent_id,
           ct.path || ' > ' || c.category_name
    FROM categories c
    JOIN cat_tree ct ON c.parent_id = ct.category_id
)
SELECT
    ct.path,
    COUNT(DISTINCT oi.item_id)                  AS items_sold,
    SUM(oi.quantity * oi.unit_price)            AS revenue
FROM cat_tree ct
JOIN products p  ON ct.category_id = p.category_id
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o    ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY ct.path
ORDER BY revenue DESC;


-- ── SECTION 4: PAYMENTS & OPERATIONS ────────────────────────

-- Q11. What is the return/cancellation rate per product?
SELECT
    p.product_name,
    COUNT(CASE WHEN o.status = 'Delivered' THEN 1 END)   AS delivered,
    COUNT(CASE WHEN o.status = 'Returned'  THEN 1 END)   AS returned,
    COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END)   AS cancelled,
    ROUND(
        100.0 * COUNT(CASE WHEN o.status IN ('Returned','Cancelled') THEN 1 END)
            / NULLIF(COUNT(*), 0), 2
    )                                                     AS return_cancel_rate_pct
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o   ON oi.order_id = o.order_id
GROUP BY p.product_name
ORDER BY return_cancel_rate_pct DESC;


-- Q12. Revenue breakdown by payment method.
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id)                  AS orders,
    SUM(oi.quantity * oi.unit_price)            AS revenue,
    ROUND(
        100.0 * SUM(oi.quantity * oi.unit_price)
            / SUM(SUM(oi.quantity * oi.unit_price)) OVER (), 2
    )                                           AS revenue_share_pct
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY o.payment_method
ORDER BY revenue DESC;


-- Q13. Regional sales performance.
SELECT
    r.region_name,
    COUNT(DISTINCT o.order_id)                  AS total_orders,
    COUNT(DISTINCT c.customer_id)               AS unique_customers,
    SUM(oi.quantity * oi.unit_price)            AS revenue,
    ROUND(AVG(oi.quantity * oi.unit_price), 2)  AS avg_item_value
FROM regions r
JOIN customers c    ON r.region_id = c.region_id
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY r.region_name
ORDER BY revenue DESC;
