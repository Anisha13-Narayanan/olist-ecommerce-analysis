-- Query 6: Running total (cumulative) revenue by month
-- Revenue = item price on DELIVERED orders. Uses full months only (Jan 2017 - Aug 2018),
-- the same range used for the dashboard trend.
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp)::date AS order_month,
        SUM(oi.price)                                         AS revenue
    FROM olist.orders o
    JOIN olist.order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= DATE '2017-01-01'
      AND o.order_purchase_timestamp <  DATE '2018-09-01'
    GROUP BY 1
)
SELECT
    order_month,
    ROUND(revenue, 2)                                              AS revenue,
    ROUND(SUM(revenue) OVER (ORDER BY order_month), 2)             AS cumulative_revenue,
    ROUND(100.0 * SUM(revenue) OVER (ORDER BY order_month)
          / SUM(revenue) OVER (), 1)                               AS cumulative_pct_of_total
FROM monthly
ORDER BY order_month;
