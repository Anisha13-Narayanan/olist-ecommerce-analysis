-- Query 3: Does late delivery lead to lower review scores?
-- Delay (days) = delivered date minus estimated date. Positive = late.
-- Some orders have more than one review, so we keep ONE review per order
-- (the most recently answered) before joining. This avoids repeated order rows.
-- Orders with no delivery date or no review are left out of this analysis.

-- 3a. Review score by delivery-delay bucket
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
delivery AS (
    SELECT
        o.order_id,
        (o.order_delivered_customer_date::date
         - o.order_estimated_delivery_date::date)  AS delay_days
    FROM olist.orders o
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
)
SELECT
    CASE
        WHEN d.delay_days <= 0 THEN 'A. On time or early'
        WHEN d.delay_days BETWEEN 1 AND 3 THEN 'B. 1-3 days late'
        WHEN d.delay_days BETWEEN 4 AND 7 THEN 'C. 4-7 days late'
        ELSE 'D. 8+ days late'
    END                                                    AS delivery_bucket,
    COUNT(*)                                               AS orders,
    ROUND(AVG(r.review_score), 2)                          AS avg_review_score,
    ROUND(100.0 * AVG((r.review_score <= 2)::int), 1)      AS pct_low_reviews_1_2,
    ROUND(100.0 * AVG((r.review_score >= 4)::int), 1)      AS pct_high_reviews_4_5
FROM delivery d
JOIN latest_review r ON r.order_id = d.order_id
GROUP BY 1
ORDER BY 1;

-- 3b. Simple summary: late vs not late (run this one separately)
-- WITH latest_review AS ( ...same as above... ), delivery AS ( ...same as above... )
-- SELECT
--     CASE WHEN d.delay_days > 0 THEN 'Late' ELSE 'On time or early' END AS status,
--     COUNT(*) AS orders,
--     ROUND(AVG(r.review_score), 2) AS avg_review_score
-- FROM delivery d JOIN latest_review r ON r.order_id = d.order_id
-- GROUP BY 1;
