
SELECT retailer_code, collection_id, collected_at
FROM (
    SELECT c.retailer_code, c.collection_id, c.collected_at,
           ROW_NUMBER() OVER (
               PARTITION BY c.retailer_code
               ORDER BY c.collected_at DESC, c.collection_id DESC
           ) AS pickup_order
    FROM collections c
)
WHERE pickup_order = 1
ORDER BY retailer_code;