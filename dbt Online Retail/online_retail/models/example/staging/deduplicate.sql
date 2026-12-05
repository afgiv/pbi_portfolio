-- Total Rows: 1067371

WITH raw_data AS (
    SELECT *
    FROM {{ source('raw_data', 'raw_data') }}
),
-- Deduplicate the data using all the columns in the table
deduplicated_data AS (
    SELECT DISTINCT *
    FROM raw_data
),
final AS (
    SELECT *
    FROM deduplicated_data
)

SELECT *
FROM final
-- 1033036