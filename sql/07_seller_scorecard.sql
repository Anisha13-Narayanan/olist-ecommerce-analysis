-- Query 5: Seller scorecard - orders, revenue, delivery delay, late rate, review score
-- Revenue = item price on DELIVERED orders. Delay = delivered date minus estimated
-- date (negative = early). Only sellers with at least 30 orders are shown, because
-- averages for tiny sellers are unreliable.
-- Duplicate-row control:
--   * item rows are first collapsed to ONE row per (seller, order)
--   * reviews are collapsed to ONE row per order (latest review)
-- An order with items from two sellers counts once for each seller.

WITH latest_review AS (
    SELECT order_id, review_score
    FROM (
        SELECT
            order_id,
            review_score,
            ROW_NUMBER() OVER (
                PARTITION BY order_id
                ORDER BY review_answer_timestamp DESC NULLS LAST,
                         review_creation_date DESC NULLS LAST
            ) AS rn
        FROM olist.order_reviews
    ) r
    WHERE rn = 1
),
seller_orders AS (
    SELECT
        oi.seller_id,
        oi.order_id,
        SUM(oi.price) AS revenue
    FROM olist.order_items oi
    JOIN olist.orders o ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id, oi.order_id
)
SELECT
    RANK() OVER (ORDER BY SUM(so.revenue) DESC)                      AS revenue_rank,
    so.seller_id,
    s.seller_state,
    COUNT(*)                                                         AS orders,
    ROUND(SUM(so.revenue), 2)                                        AS revenue,
    ROUND(AVG(o.order_delivered_customer_date::date
              - o.order_estimated_delivery_date::date), 1)           AS avg_delay_days,
    ROUND(100.0 * AVG(((o.order_delivered_customer_date::date
              - o.order_estimated_delivery_date::date) > 0)::int), 1) AS pct_late,
    ROUND(AVG(r.review_score), 2)                                    AS avg_review_score
FROM seller_orders so
JOIN olist.sellers s       ON s.seller_id = so.seller_id
JOIN olist.orders o        ON o.order_id = so.order_id
LEFT JOIN latest_review r  ON r.order_id = so.order_id
GROUP BY so.seller_id, s.seller_state
HAVING COUNT(*) >= 30
ORDER BY revenue_rank;
