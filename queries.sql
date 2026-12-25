-- 1. Database Schema (DDL)
CREATE TABLE orders (
  order_id      VARCHAR(20) PRIMARY KEY,
  order_date    DATE NOT NULL,
  customer_id   VARCHAR(20) NOT NULL,
  region        VARCHAR(20) NOT NULL,
  category      VARCHAR(40) NOT NULL,
  product_name  VARCHAR(100) NOT NULL,
  quantity      INT NOT NULL,
  discount_pct  DECIMAL(5,2) DEFAULT 0,
  revenue       DECIMAL(12,2) NOT NULL,
  profit        DECIMAL(12,2) NOT NULL
);

-- 2. Quarterly Revenue & Profit Margin
SELECT
  YEAR(order_date) AS yr,
  QUARTER(order_date) AS qtr,
  SUM(revenue) AS total_revenue,
  SUM(profit) AS total_profit,
  ROUND(SUM(profit) * 100.0 / NULLIF(SUM(revenue), 0), 2) AS margin_pct
FROM orders
GROUP BY yr, qtr
ORDER BY yr, qtr;

-- 3. Repeat Customer Rate (CTE)
WITH customer_orders AS (
  SELECT customer_id, COUNT(*) AS order_count
  FROM orders
  GROUP BY customer_id
)
SELECT
  COUNT(*) AS total_customers,
  SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
  ROUND(
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2
  ) AS repeat_rate_pct
FROM customer_orders;

-- 4. Top 8 Products by Revenue
SELECT
  product_name,
  category,
  SUM(quantity) AS units_sold,
  SUM(revenue) AS total_revenue,
  SUM(profit) AS total_profit
FROM orders
GROUP BY product_name, category
ORDER BY total_revenue DESC
LIMIT 8;
