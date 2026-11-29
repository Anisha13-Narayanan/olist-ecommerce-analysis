-- Query 2: Top product categories by revenue, with rank, share and cumulative share
-- Revenue definition: sum of item price on DELIVERED orders (excludes freight).
-- Category names come from the translation table; a few categories have no English
-- name, so COALESCE falls back to the Portuguese name, then to 'unknown'.

WITH category_revenue AS (
    SELECT
        COALESCE(t.product_category_name_english,
                 p.product_category_name,
                 'unknown')              AS category,
        COUNT(DISTINCT oi.order_id)      AS orders,
        COUNT(*)                         AS items_sold,
        SUM(oi.price)                    AS revenue
    FROM olist.order_items oi
    JOIN olist.orders o    ON o.order_id = oi.order_id
    JOIN olist.products p  ON p.product_id = oi.product_id
    LEFT JOIN olist.category_translation t
           ON t.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT
    RANK() OVER (ORDER BY revenue DESC)                              AS revenue_rank,
    category,
    orders,
    items_sold,
    ROUND(revenue, 2)                                                AS revenue,
    ROUND(100.0 * revenue / SUM(revenue) OVER (), 1)                 AS share_pct,
    ROUND(100.0 * SUM(revenue) OVER (ORDER BY revenue DESC)
          / SUM(revenue) OVER (), 1)                                 AS cumulative_share_pct
FROM category_revenue
ORDER BY revenue_rank;
