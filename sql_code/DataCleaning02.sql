-- Step 1: clean the raw data into a staging table
CREATE TABLE stg AS
SELECT DISTINCT
    TRIM(invoice_no::TEXT)                AS invoice_no,
    UPPER(TRIM(stock_code::TEXT))         AS stock_code,
    NULLIF(TRIM(description::TEXT), '')   AS description,
    quantity::INT                         AS quantity,
    invoice_date::TIMESTAMP               AS invoice_ts,
    unit_price::NUMERIC(10,2)             AS unit_price,
    NULLIF(TRIM(customer_id::TEXT), '')::NUMERIC::INT AS customer_id,
    TRIM(country::TEXT)                   AS country
FROM ecommerce_data;

-- Step 2: customers
CREATE TABLE customers (
    customer_id INT PRIMARY KEY
);
INSERT INTO customers
SELECT DISTINCT customer_id FROM stg WHERE customer_id IS NOT NULL;

-- Step 3: products (keep the most common description for each code)
CREATE TABLE products (
    stock_code  TEXT PRIMARY KEY,
    description TEXT,
    is_product  BOOLEAN NOT NULL
);
INSERT INTO products
SELECT stock_code,
       mode() WITHIN GROUP (ORDER BY description),
       stock_code NOT IN ('POST','DOT','M','C2','D','S','B','BANK CHARGES','AMAZONFEE','CRUK','PADS')
FROM stg
GROUP BY stock_code;

-- Step 4: invoices (one row per invoice)
CREATE TABLE invoices (
    invoice_no   TEXT PRIMARY KEY,
    customer_id  INT REFERENCES customers,
    invoice_ts   TIMESTAMP NOT NULL,
    country      TEXT NOT NULL,
    is_cancelled BOOLEAN NOT NULL
);
INSERT INTO invoices
SELECT invoice_no, MAX(customer_id), MIN(invoice_ts), MAX(country), invoice_no LIKE 'C%'
FROM stg
GROUP BY invoice_no;

-- Step 5: invoice lines
CREATE TABLE invoice_items (
    item_id    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_no TEXT NOT NULL REFERENCES invoices,
    stock_code TEXT NOT NULL REFERENCES products,
    quantity   INT NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL
);
INSERT INTO invoice_items (invoice_no, stock_code, quantity, unit_price)
SELECT invoice_no, stock_code, quantity, unit_price FROM stg;

-- Step 6: a view of valid sales, for your analysis queries
CREATE VIEW sales AS
SELECT i.invoice_no, i.customer_id, i.invoice_ts, i.country,
       it.stock_code, p.description, it.quantity, it.unit_price,
       it.quantity * it.unit_price AS revenue
FROM invoice_items AS it
JOIN invoices AS i USING (invoice_no)
JOIN products AS p USING (stock_code)
WHERE NOT i.is_cancelled
  AND it.quantity > 0
  AND it.unit_price > 0
  AND p.is_product;

-- Check: expect 536641 and 522568
SELECT (SELECT COUNT(*) FROM invoice_items) AS item_rows,
       (SELECT COUNT(*) FROM sales) AS sales_rows;