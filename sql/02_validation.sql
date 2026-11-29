-- Days 1-2: row counts, nulls, key checks. Paste every result into docs/data_checks.md.
SET search_path = olist;

-- 1. Row counts (compare with the file row counts; write them in the README)
SELECT 'customers' AS tbl, COUNT(*) FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation;

-- 2. Order status mix and date range
SELECT order_status, COUNT(*) FROM orders GROUP BY 1 ORDER BY 2 DESC;
SELECT MIN(order_purchase_timestamp), MAX(order_purchase_timestamp) FROM orders;

-- 3. Nulls in the columns the analysis depends on
SELECT
  COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS no_delivery_date,
  COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS no_estimate,
  COUNT(*) FILTER (WHERE order_status = 'delivered'
                   AND order_delivered_customer_date IS NULL)    AS delivered_but_no_date
FROM orders;
SELECT COUNT(*) FILTER (WHERE product_category_name IS NULL) AS products_no_category FROM products;

-- 4. Duplicate-risk checks (these explain why joins can double-count)
SELECT COUNT(*) AS orders_with_multiple_reviews FROM (
  SELECT order_id FROM order_reviews GROUP BY 1 HAVING COUNT(*) > 1) t;
SELECT COUNT(*) AS orders_with_multiple_payments FROM (
  SELECT order_id FROM order_payments GROUP BY 1 HAVING COUNT(*) > 1) t;
SELECT COUNT(*) AS orders_with_multiple_items FROM (
  SELECT order_id FROM order_items GROUP BY 1 HAVING COUNT(*) > 1) t;
SELECT COUNT(*) - COUNT(DISTINCT review_id) AS repeated_review_ids FROM order_reviews;

-- 5. Customer identity: customer_id is per order; customer_unique_id is per person.
--    Repeat-customer rate must use customer_unique_id.
SELECT COUNT(DISTINCT customer_id) AS customer_ids,
       COUNT(DISTINCT customer_unique_id) AS unique_customers FROM customers;

-- 6. Revenue reconciliation baseline: three ways to measure, so you know which to quote.
SELECT
  (SELECT SUM(price) FROM order_items)                         AS items_price,
  (SELECT SUM(price + freight_value) FROM order_items)         AS items_price_plus_freight,
  (SELECT SUM(payment_value) FROM order_payments)              AS payments_total;
-- Safe join pattern: aggregate to one row per order BEFORE joining.
SELECT COUNT(*) AS orders_in_items_not_in_payments FROM (
  SELECT DISTINCT order_id FROM order_items
  EXCEPT SELECT DISTINCT order_id FROM order_payments) t;
