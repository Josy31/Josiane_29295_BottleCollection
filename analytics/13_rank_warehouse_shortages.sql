
WITH shortages AS (
    SELECT retailer_code,
           SUM(GREATEST(collection_receipt_difference, 0)) AS shortage_qty
    FROM vw_collection_receipt_detail
    WHERE received_qty IS NOT NULL
    GROUP BY retailer_code
)
SELECT retailer_code, shortage_qty,
       DENSE_RANK() OVER (ORDER BY shortage_qty DESC) AS shortage_rank
FROM shortages
ORDER BY shortage_rank, retailer_code;