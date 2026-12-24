-- Zippto Night Owl | MySQL 8.0
-- Load the processed CSVs into the named tables before running these queries.
-- cleaned_delivered_orders: one row per delivered, non-test order; created_ist is IST.
-- raw_orders: raw input table; experiment_assignment: customer assignment table.
-- Required columns include those referenced below.

-- Q1. Clean delivered orders across all 16 weeks
SELECT COUNT(*) AS delivered_orders
FROM cleaned_delivered_orders;

-- Q2. Net GMV by city since launch, ranked
SELECT city_clean, SUM(gmv - refund_gmv) AS net_gmv
FROM cleaned_delivered_orders
WHERE since_launch = 1
GROUP BY city_clean
ORDER BY net_gmv DESC;

-- Q3. Night share since launch
SELECT 100.0 * SUM(is_night) / COUNT(*) AS night_order_share_pct
FROM cleaned_delivered_orders
WHERE since_launch = 1;

-- Q4. AOV (gross GMV) for night and day
SELECT CASE WHEN is_night=1 THEN 'Night' ELSE 'Day' END AS period,
       AVG(gmv) AS average_order_value
FROM cleaned_delivered_orders
WHERE since_launch = 1
GROUP BY is_night;

-- Q5. On-time percentage
SELECT CASE WHEN is_night=1 THEN 'Night' ELSE 'Day' END AS period,
       100.0 * AVG(on_time) AS on_time_pct
FROM cleaned_delivered_orders
WHERE since_launch = 1
GROUP BY is_night;

-- Q6. CM/order; INR 2,060,800 = 16 night-enabled stores x 56 nights x INR 2,300
SELECT CASE WHEN is_night=1 THEN 'Night' ELSE 'Day' END AS period,
       (SUM(cm_before_store) - CASE WHEN is_night=1 THEN 2060800 ELSE 0 END) / COUNT(*) AS cm_per_order
FROM cleaned_delivered_orders
WHERE since_launch = 1
GROUP BY is_night;

-- Q7. City with lowest night CM/order; INR 515,200 per city = 4 stores x 56 nights x INR 2,300
SELECT city_clean,
       (SUM(cm_before_store) - 515200) / COUNT(*) AS night_cm_per_order
FROM cleaned_delivered_orders
WHERE since_launch = 1 AND is_night = 1
GROUP BY city_clean
ORDER BY night_cm_per_order ASC;

-- Q8. Night repeat rate
WITH night_customer_orders AS (
  SELECT customer_id, COUNT(*) AS night_orders
  FROM cleaned_delivered_orders
  WHERE since_launch=1 AND is_night=1
  GROUP BY customer_id
)
SELECT 100.0 * SUM(CASE WHEN night_orders >= 2 THEN 1 ELSE 0 END) / COUNT(*) AS night_repeat_rate_pct
FROM night_customer_orders;

-- Q9. Refund rate: refunded GMV / gross GMV
SELECT CASE WHEN is_night=1 THEN 'Night' ELSE 'Day' END AS period,
       100.0 * SUM(refund_gmv) / SUM(gmv) AS refund_rate_pct
FROM cleaned_delivered_orders
WHERE since_launch=1
GROUP BY is_night;

-- Q10. Duplicate rows removed from raw table
SELECT COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows_removed
FROM raw_orders;

-- Q11. Raw UTC timestamps
SELECT COUNT(*) AS utc_timestamp_rows
FROM raw_orders
WHERE created_at LIKE '%Z';

-- Q12. Night orders per assigned user (include users with zero orders)
SELECT a.experiment_group,
       COUNT(DISTINCT a.customer_id) AS assigned_users,
       COUNT(o.order_id) AS night_orders,
       1.0 * COUNT(o.order_id) / COUNT(DISTINCT a.customer_id) AS night_orders_per_assigned_user
FROM experiment_assignment a
LEFT JOIN cleaned_delivered_orders o
  ON a.customer_id=o.customer_id
 AND o.since_launch=1
 AND o.is_night=1
GROUP BY a.experiment_group;
-- Lift (%) = (free_delivery rate / control rate - 1) * 100.

-- M4 additional experiment metrics: user-level aggregation with zeros retained
WITH user_outcomes AS (
  SELECT a.customer_id, a.experiment_group,
         COUNT(o.order_id) AS total_orders,
         SUM(CASE WHEN o.is_night=1 THEN 1 ELSE 0 END) AS night_orders,
         SUM(o.gmv) AS gmv,
         COALESCE(SUM(o.net_revenue - o.rider_cost - o.packaging_cost),0) AS variable_cm
  FROM experiment_assignment a
  LEFT JOIN cleaned_delivered_orders o
    ON a.customer_id=o.customer_id AND o.since_launch=1
  GROUP BY a.customer_id, a.experiment_group
)
SELECT experiment_group,
       AVG(total_orders) AS orders_per_assigned_user,
       AVG(night_orders) AS night_orders_per_assigned_user,
       AVG(CASE WHEN total_orders>0 THEN 1.0 ELSE 0.0 END) AS all_order_conversion,
       AVG(CASE WHEN night_orders>0 THEN 1.0 ELSE 0.0 END) AS night_conversion,
       SUM(gmv)/NULLIF(SUM(total_orders),0) AS aov,
       AVG(variable_cm) AS variable_cm_per_assigned_user
FROM user_outcomes
GROUP BY experiment_group;
