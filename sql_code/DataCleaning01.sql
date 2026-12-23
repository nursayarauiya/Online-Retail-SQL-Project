-- 1. Total rows
SELECT COUNT(*) FROM ecommerce_data;

-- 2. Missing customer IDs and descriptions
SELECT COUNT(*) FILTER (WHERE NULLIF(TRIM(customer_id), '') IS NULL) AS no_customer,
       COUNT(*) FILTER (WHERE NULLIF(TRIM(description), '') IS NULL) AS no_description
FROM ecommerce_data;

-- 3. Extra copies of exactly repeated rows
SELECT COUNT(*) - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM ecommerce_data) AS d) AS duplicate_rows
FROM ecommerce_data;

-- 4. Cancellations, negative quantities, zero or negative prices
SELECT COUNT(*) FILTER (WHERE invoice_no LIKE 'C%') AS cancelled_rows,
       COUNT(*) FILTER (WHERE quantity::INT < 0 AND invoice_no NOT LIKE 'C%') AS negative_not_cancelled,
       COUNT(*) FILTER (WHERE unit_price::NUMERIC <= 0) AS bad_price
FROM ecommerce_data;

-- 5. Codes that may not be products
SELECT stock_code, MAX(description) AS example, COUNT(*) AS row_count
FROM ecommerce_data
WHERE stock_code !~ '^[0-9]{5}'
GROUP BY stock_code
ORDER BY row_count DESC;