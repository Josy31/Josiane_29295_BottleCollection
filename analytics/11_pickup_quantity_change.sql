
WITH pickup_history AS (
    SELECT c.retailer_code, cl.bottle_type_code, c.collection_id,
           c.collected_at, cl.collected_qty,
           LAG(cl.collected_qty) OVER (
               PARTITION BY c.retailer_code, cl.bottle_type_code
               ORDER BY c.collected_at, c.collection_id
           ) AS previous_qty
    FROM collections c
    JOIN collection_lines cl ON cl.collection_id = c.collection_id
)
SELECT retailer_code, bottle_type_code, collection_id, collected_at,
       collected_qty, previous_qty, collected_qty - previous_qty AS qty_change
FROM pickup_history
ORDER BY retailer_code, bottle_type_code, collected_at, collection_id;