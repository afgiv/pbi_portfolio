-- Clean the invoice columns
-- Total Rows: 1033036

WITH source_data AS (
    SELECT *
    FROM {{ ref('deduplicate')}}
),
trimmed_invoice AS (
    SELECT
        TRIM(invoice) AS invoice,
        stock_code, description, quantity, invoice_date, price, customer_id, country
    FROM source_data
),
uppercased_invoice AS (
    SELECT
        UPPER(invoice) AS invoice,
        stock_code, description, quantity, invoice_date, price, customer_id, country
    FROM trimmed_invoice
), -- There are some invoices that have a leading 'C' which indicates that the invoice is a cancellation. We will remove the leading 'C' from these invoices.
C_invoice_clean AS (
    SELECT
        CASE
            WHEN invoice LIKE 'C%' THEN REPLACE(invoice, 'C', '')
            ELSE invoice
        END AS invoice,
        stock_code, description, quantity, invoice_date, price, customer_id, country,
        -- We will add a new column called 'is_cancellation' to flag invoices with C as True or False.
        CASE
            WHEN invoice LIKE 'C%' THEN TRUE
            ELSE FALSE
        END AS is_cancellation
    FROM uppercased_invoice
), -- There are some invoices that have a leading 'A' which indicates that the invoice is an adjustment. We will remove the leading 'A' from these invoices.
A_invoice_clean AS (
    SELECT
        CASE
            WHEN invoice LIKE 'A%' THEN REPLACE(invoice, 'A', '')
            ELSE invoice
        END AS invoice,
        stock_code, description, quantity, invoice_date, price, customer_id, country,
        is_cancellation,
        -- We will add a new column called 'is_adjustment' to flag invoices with A as True or False.
        CASE
            WHEN invoice LIKE 'A%' THEN TRUE
            ELSE FALSE
        END AS is_adjustment
    FROM C_invoice_clean
), final AS (
    SELECT *
    FROM A_invoice_clean
)

SELECT *
FROM final
-- 1033036