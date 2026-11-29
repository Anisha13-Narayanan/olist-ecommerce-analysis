# Data checks (Olist, PostgreSQL)

## 1. Row counts after loading
| Table | Rows |
|---|---|
| customers | 99,441 |
| sellers | 3,095 |
| products | 32,951 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| geolocation | 1,000,163 |
| category_translation | 71 |

## 2. Data-quality checks
| Check | Result | Impact |
|---|---|---|
| Orders with multiple items | 9,803 | Joins can repeat order rows |
| Orders with multiple payments | 2,961 | Joining payments to items multiplies revenue |
| Orders with multiple reviews | 547 | Joins can repeat order rows |
| Unique customers (customer_unique_id) | 96,096 (vs 99,441 customer_id) | Repeat rate must use customer_unique_id |
| Delivered orders with no delivery date | 8 | Excluded from delivery-delay analysis |
| Total item price | 13,591,644 BRL | Product revenue only |
| Total payments | 16,008,872 BRL | Differs from item price; reason to be confirmed |

## Revenue definition used in this project
Sum of item price on delivered orders, by purchase month.
