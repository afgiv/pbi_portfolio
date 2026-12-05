-- Clean stock_code and description columns
-- Total Rows: 1033036

WITH source_data AS (
    SELECT *
    FROM {{ ref('invoice')}}
),
trimmed_stock_code AS (
    SELECT
        invoice, TRIM(stock_code) AS stock_code, TRIM(description) AS description, quantity, invoice_date, price, customer_id, country,
        is_cancellation, is_adjustment
    FROM source_data
),
initcap_description AS (
    SELECT
        invoice, stock_code, INITCAP(description) AS description, quantity, invoice_date, price, customer_id, country,
        is_cancellation, is_adjustment
    FROM trimmed_stock_code
), uppercased_stock_code AS (
    SELECT
        invoice, UPPER(stock_code) AS stock_code, description, quantity, invoice_date, price, customer_id, country,
        is_cancellation, is_adjustment
    FROM initcap_description
),