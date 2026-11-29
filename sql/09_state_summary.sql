-- Query 7: Revenue, delivery performance and reviews by CUSTOMER state
-- Feeds the revenue map and the late-delivery-by-state chart in Power BI.
-- Revenue is summed to one row per order first; reviews are one per order (latest).
-- Delay = delivered date minus estimated date (positive = late).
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
order_revenue AS (
    SELECT order_id, SUM(price) AS revenue
    FROM olist.order_items
    GROUP BY order_id
),
state_orders AS (
    SELECT
        c.customer_state,
        o.order_id,
        r.revenue,
        (o.order_delivered_customer_date::date
         - o.order_estimated_delivery_date::date) AS delay_days,
        lr.review_score
    FROM olist.orders o
    JOIN olist.customers c      ON c.customer_id = o.customer_id
    LEFT JOIN order_revenue r   ON r.order_id = o.order_id
    LEFT JOIN latest_review lr  ON lr.order_id = o.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    customer_state,
    COUNT(*)                                                   AS orders,
    ROUND(SUM(revenue), 2)                                     AS revenue,
    ROUND(100.0 * SUM(revenue) / SUM(SUM(revenue)) OVER (), 1) AS pct_revenue,
    ROUND(AVG(delay_days), 1)                                  AS avg_delay_days,
    ROUND(100.0 * AVG((delay_days > 0)::int), 1)               AS pct_late,
    ROUND(AVG(review_score), 2)                                AS avg_review_score
FROM state_orders
GROUP BY customer_state
ORDER BY revenue DESC;
