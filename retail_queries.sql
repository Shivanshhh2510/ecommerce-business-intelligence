-- retail analytics project
-- working with cleaned UK online retail data (802K rows, 2009-2011)

USE retail_analytics;

-- ============================================
-- REVENUE ANALYSIS
-- ============================================

-- monthly revenue
SELECT 
    DATE_FORMAT(InvoiceDate, '%Y-%m') as month,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT Invoice) as orders,
    COUNT(DISTINCT CustomerID) as customers
FROM transactions
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY month;

-- revenue by country
SELECT 
    Country,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT CustomerID) as customers,
    COUNT(DISTINCT Invoice) as orders,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2) as avg_order_value
FROM transactions
GROUP BY Country
ORDER BY revenue DESC
LIMIT 15;

-- month over month revenue growth
WITH monthly_rev AS (
    SELECT 
        DATE_FORMAT(InvoiceDate, '%Y-%m') as month,
        SUM(Revenue) as revenue
    FROM transactions
    GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
)
SELECT 
    month,
    ROUND(revenue, 2) as revenue,
    ROUND(LAG(revenue) OVER (ORDER BY month), 2) as prev_month,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month) * 100, 1) as growth_pct
FROM monthly_rev
ORDER BY month;

-- revenue by day of week
SELECT 
    DAYNAME(InvoiceDate) as day_name,
    DAYOFWEEK(InvoiceDate) as day_num,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT Invoice) as orders
FROM transactions
GROUP BY DAYNAME(InvoiceDate), DAYOFWEEK(InvoiceDate)
ORDER BY day_num;

-- hourly revenue pattern
SELECT 
    HOUR(InvoiceDate) as hour,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT Invoice) as orders
FROM transactions
GROUP BY HOUR(InvoiceDate)
ORDER BY hour;

-- ============================================
-- PRODUCT ANALYSIS
-- ============================================

-- top 20 products by revenue
SELECT 
    StockCode,
    Description,
    SUM(Quantity) as units_sold,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT Invoice) as times_ordered,
    COUNT(DISTINCT CustomerID) as unique_buyers
FROM transactions
GROUP BY StockCode, Description
ORDER BY revenue DESC
LIMIT 20;

-- bottom 20 products (low performers worth reviewing)
SELECT 
    StockCode,
    Description,
    SUM(Quantity) as units_sold,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT CustomerID) as unique_buyers
FROM transactions
GROUP BY StockCode, Description
HAVING revenue > 0
ORDER BY revenue ASC
LIMIT 20;

-- products ranked by revenue with running total
WITH product_rev AS (
    SELECT 
        Description,
        ROUND(SUM(Revenue), 2) as revenue
    FROM transactions
    GROUP BY Description
)
SELECT 
    Description,
    revenue,
    ROUND(SUM(revenue) OVER (ORDER BY revenue DESC), 2) as running_total,
    ROUND(SUM(revenue) OVER (ORDER BY revenue DESC) / SUM(revenue) OVER () * 100, 2) as cumulative_pct
FROM product_rev
ORDER BY revenue DESC
LIMIT 30;

-- ============================================
-- CUSTOMER ANALYSIS
-- ============================================

-- basic customer metrics
SELECT 
    COUNT(DISTINCT CustomerID) as total_customers,
    ROUND(SUM(Revenue), 2) as total_revenue,
    ROUND(SUM(Revenue) / COUNT(DISTINCT CustomerID), 2) as revenue_per_customer,
    ROUND(AVG(order_total), 2) as avg_order_value
FROM transactions, 
    (SELECT Invoice, SUM(Revenue) as order_total FROM transactions GROUP BY Invoice) o
WHERE 1=1
LIMIT 1;

-- actually lets do this cleaner
SELECT 
    COUNT(DISTINCT CustomerID) as total_customers,
    COUNT(DISTINCT Invoice) as total_orders,
    ROUND(SUM(Revenue), 2) as total_revenue,
    ROUND(SUM(Revenue) / COUNT(DISTINCT CustomerID), 2) as avg_revenue_per_customer,
    ROUND(COUNT(DISTINCT Invoice) / COUNT(DISTINCT CustomerID), 2) as avg_orders_per_customer
FROM transactions;

-- top 20 customers by revenue
SELECT 
    CustomerID,
    COUNT(DISTINCT Invoice) as orders,
    SUM(Quantity) as items_bought,
    ROUND(SUM(Revenue), 2) as total_spent,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2) as avg_order_value,
    MIN(InvoiceDate) as first_purchase,
    MAX(InvoiceDate) as last_purchase,
    DATEDIFF(MAX(InvoiceDate), MIN(InvoiceDate)) as customer_lifetime_days
FROM transactions
GROUP BY CustomerID
ORDER BY total_spent DESC
LIMIT 20;

-- customer spend distribution
SELECT 
    CASE 
        WHEN total_spent < 100 THEN 'Under £100'
        WHEN total_spent < 500 THEN '£100-500'
        WHEN total_spent < 1000 THEN '£500-1000'
        WHEN total_spent < 5000 THEN '£1000-5000'
        ELSE '£5000+'
    END as spend_bucket,
    COUNT(*) as num_customers,
    ROUND(SUM(total_spent), 2) as bucket_revenue
FROM (
    SELECT CustomerID, SUM(Revenue) as total_spent
    FROM transactions
    GROUP BY CustomerID
) customer_totals
GROUP BY spend_bucket
ORDER BY MIN(total_spent);

-- one-time vs repeat buyers
SELECT 
    CASE WHEN order_count = 1 THEN 'One-time' ELSE 'Repeat' END as customer_type,
    COUNT(*) as num_customers,
    ROUND(AVG(total_spent), 2) as avg_spend,
    ROUND(SUM(total_spent), 2) as total_revenue
FROM (
    SELECT 
        CustomerID,
        COUNT(DISTINCT Invoice) as order_count,
        SUM(Revenue) as total_spent
    FROM transactions
    GROUP BY CustomerID
) c
GROUP BY CASE WHEN order_count = 1 THEN 'One-time' ELSE 'Repeat' END;

-- ============================================
-- RFM SEGMENTATION (the big one)
-- ============================================

-- using dec 10 2011 as reference date since thats the last day in the dataset
WITH rfm_calc AS (
    SELECT 
        CustomerID,
        DATEDIFF('2011-12-10', MAX(InvoiceDate)) as recency,
        COUNT(DISTINCT Invoice) as frequency,
        ROUND(SUM(Revenue), 2) as monetary
    FROM transactions
    GROUP BY CustomerID
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC) as r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) as f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) as m_score
    FROM rfm_calc
)
SELECT *,
    CONCAT(r_score, f_score, m_score) as rfm_combined,
    CASE 
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
        WHEN r_score >= 3 AND f_score >= 1 AND m_score >= 2 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score >= 4 THEN 'Cant Lose Them'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Others'
    END as segment
FROM rfm_scores
ORDER BY monetary DESC;

-- segment summary
WITH rfm_calc AS (
    SELECT 
        CustomerID,
        DATEDIFF('2011-12-10', MAX(InvoiceDate)) as recency,
        COUNT(DISTINCT Invoice) as frequency,
        ROUND(SUM(Revenue), 2) as monetary
    FROM transactions
    GROUP BY CustomerID
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC) as r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) as f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) as m_score
    FROM rfm_calc
),
segmented AS (
    SELECT *,
        CASE 
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
            WHEN r_score >= 3 AND f_score >= 1 AND m_score >= 2 THEN 'Potential Loyalists'
            WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk'
            WHEN r_score <= 2 AND f_score >= 4 THEN 'Cant Lose Them'
            WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
            ELSE 'Others'
        END as segment
    FROM rfm_scores
)
SELECT 
    segment,
    COUNT(*) as num_customers,
    ROUND(AVG(recency), 0) as avg_recency_days,
    ROUND(AVG(frequency), 1) as avg_frequency,
    ROUND(AVG(monetary), 2) as avg_monetary,
    ROUND(SUM(monetary), 2) as total_revenue
FROM segmented
GROUP BY segment
ORDER BY total_revenue DESC;

-- ============================================
-- COHORT RETENTION ANALYSIS
-- ============================================

-- assign each customer to their first purchase month (cohort)
WITH customer_cohort AS (
    SELECT 
        CustomerID,
        DATE_FORMAT(MIN(InvoiceDate), '%Y-%m') as cohort_month
    FROM transactions
    GROUP BY CustomerID
),
-- get each customers activity months
customer_activity AS (
    SELECT DISTINCT
        t.CustomerID,
        DATE_FORMAT(t.InvoiceDate, '%Y-%m') as activity_month,
        c.cohort_month
    FROM transactions t
    JOIN customer_cohort c ON t.CustomerID = c.CustomerID
),
-- calculate month number relative to cohort
cohort_data AS (
    SELECT 
        cohort_month,
        activity_month,
        PERIOD_DIFF(REPLACE(activity_month, '-', ''), REPLACE(cohort_month, '-', '')) as month_number,
        COUNT(DISTINCT CustomerID) as active_customers
    FROM customer_activity
    GROUP BY cohort_month, activity_month
)
SELECT 
    cohort_month,
    month_number,
    active_customers,
    FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY month_number) as cohort_size,
    ROUND(active_customers / FIRST_VALUE(active_customers) OVER (PARTITION BY cohort_month ORDER BY month_number) * 100, 1) as retention_pct
FROM cohort_data
WHERE month_number <= 12
ORDER BY cohort_month, month_number;

-- cohort sizes
SELECT 
    DATE_FORMAT(MIN(InvoiceDate), '%Y-%m') as cohort_month,
    COUNT(DISTINCT CustomerID) as new_customers
FROM transactions
GROUP BY CustomerID
HAVING cohort_month IS NOT NULL
ORDER BY cohort_month;

-- wait that wont work, let me redo
SELECT 
    cohort_month,
    COUNT(*) as new_customers
FROM (
    SELECT 
        CustomerID,
        DATE_FORMAT(MIN(InvoiceDate), '%Y-%m') as cohort_month
    FROM transactions
    GROUP BY CustomerID
) cohorts
GROUP BY cohort_month
ORDER BY cohort_month;

-- ============================================
-- ADDITIONAL METRICS
-- ============================================

-- avg time between orders for repeat customers
WITH customer_orders AS (
    SELECT 
        CustomerID,
        InvoiceDate,
        LAG(InvoiceDate) OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) as prev_order
    FROM (
        SELECT DISTINCT CustomerID, DATE(InvoiceDate) as InvoiceDate
        FROM transactions
    ) daily_orders
)
SELECT 
    ROUND(AVG(DATEDIFF(InvoiceDate, prev_order)), 1) as avg_days_between_orders,
    ROUND(MEDIAN(DATEDIFF(InvoiceDate, prev_order)), 1) as median_days
FROM customer_orders
WHERE prev_order IS NOT NULL;

-- median doesnt exist in mysql, doing percentile instead
WITH customer_orders AS (
    SELECT 
        CustomerID,
        InvoiceDate,
        LAG(InvoiceDate) OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) as prev_order
    FROM (
        SELECT DISTINCT CustomerID, DATE(InvoiceDate) as InvoiceDate
        FROM transactions
    ) daily_orders
),
gaps AS (
    SELECT DATEDIFF(InvoiceDate, prev_order) as days_gap
    FROM customer_orders
    WHERE prev_order IS NOT NULL
)
SELECT 
    ROUND(AVG(days_gap), 1) as avg_days_between_orders,
    MIN(days_gap) as min_gap,
    MAX(days_gap) as max_gap,
    COUNT(*) as total_repeat_visits
FROM gaps;

-- basket analysis: avg items per order
SELECT 
    ROUND(AVG(items), 1) as avg_items_per_order,
    ROUND(AVG(unique_products), 1) as avg_unique_products_per_order,
    ROUND(AVG(order_total), 2) as avg_order_value
FROM (
    SELECT 
        Invoice,
        SUM(Quantity) as items,
        COUNT(DISTINCT StockCode) as unique_products,
        SUM(Revenue) as order_total
    FROM transactions
    GROUP BY Invoice
) order_summary;

-- new vs returning customer revenue by month
WITH first_purchase AS (
    SELECT CustomerID, MIN(DATE_FORMAT(InvoiceDate, '%Y-%m')) as first_month
    FROM transactions
    GROUP BY CustomerID
)
SELECT 
    DATE_FORMAT(t.InvoiceDate, '%Y-%m') as month,
    SUM(CASE WHEN DATE_FORMAT(t.InvoiceDate, '%Y-%m') = fp.first_month THEN t.Revenue ELSE 0 END) as new_customer_revenue,
    SUM(CASE WHEN DATE_FORMAT(t.InvoiceDate, '%Y-%m') != fp.first_month THEN t.Revenue ELSE 0 END) as returning_customer_revenue
FROM transactions t
JOIN first_purchase fp ON t.CustomerID = fp.CustomerID
GROUP BY DATE_FORMAT(t.InvoiceDate, '%Y-%m')
ORDER BY month;

-- quarterly comparison
SELECT 
    YEAR(InvoiceDate) as yr,
    QUARTER(InvoiceDate) as qtr,
    ROUND(SUM(Revenue), 2) as revenue,
    COUNT(DISTINCT CustomerID) as active_customers,
    COUNT(DISTINCT Invoice) as orders,
    ROUND(SUM(Revenue) / COUNT(DISTINCT Invoice), 2) as aov
FROM transactions
GROUP BY YEAR(InvoiceDate), QUARTER(InvoiceDate)
ORDER BY yr, qtr;

-- country growth: compare 2010 vs 2011 revenue by country
SELECT 
    Country,
    ROUND(SUM(CASE WHEN YEAR(InvoiceDate) = 2010 THEN Revenue ELSE 0 END), 2) as rev_2010,
    ROUND(SUM(CASE WHEN YEAR(InvoiceDate) = 2011 THEN Revenue ELSE 0 END), 2) as rev_2011,
    ROUND(
        (SUM(CASE WHEN YEAR(InvoiceDate) = 2011 THEN Revenue ELSE 0 END) - 
         SUM(CASE WHEN YEAR(InvoiceDate) = 2010 THEN Revenue ELSE 0 END)) / 
        NULLIF(SUM(CASE WHEN YEAR(InvoiceDate) = 2010 THEN Revenue ELSE 0 END), 0) * 100
    , 1) as yoy_growth_pct
FROM transactions
WHERE YEAR(InvoiceDate) IN (2010, 2011)
GROUP BY Country
HAVING rev_2010 > 0
ORDER BY yoy_growth_pct DESC;