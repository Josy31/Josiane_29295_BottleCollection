
WITH events AS (
    SELECT d.retailer_code, dl.bottle_type_code,
           d.delivered_at AS event_at, 1 AS event_order,
           d.delivery_id AS event_id, 'DELIVERY' AS event_type,
           dl.delivered_qty AS qty_change
    FROM deliveries d
    JOIN delivery_lines dl ON dl.delivery_id = d.delivery_id
    UNION ALL
    SELECT c.retailer_code, cl.bottle_type_code,
           c.collected_at, 2, c.collection_id, 'PICKUP', -cl.collected_qty
    FROM collections c
    JOIN collection_lines cl ON cl.collection_id = c.collection_id
)
SELECT retailer_code, bottle_type_code, event_at, event_type, qty_change,
       SUM(qty_change) OVER (
           PARTITION BY retailer_code, bottle_type_code
           ORDER BY event_at, event_order, event_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_balance
FROM events
ORDER BY retailer_code, bottle_type_code, event_at, event_order, event_id;