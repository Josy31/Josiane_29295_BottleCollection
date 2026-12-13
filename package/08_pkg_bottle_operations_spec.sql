
CREATE OR REPLACE PACKAGE pkg_bottle_operations AS
    TYPE t_balance_rows IS TABLE OF vw_retailer_bottle_balance%ROWTYPE
        INDEX BY PLS_INTEGER;

    PROCEDURE pr_add_delivery (
        p_retailer_code    IN     retailers.retailer_code%TYPE,
        p_delivered_at     IN     deliveries.delivered_at%TYPE,
        p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
        p_delivered_qty    IN     delivery_lines.delivered_qty%TYPE,
        p_delivery_id      IN OUT deliveries.delivery_id%TYPE
    );

    PROCEDURE pr_add_collection (
        p_retailer_code    IN     retailers.retailer_code%TYPE,
        p_collected_at     IN     collections.collected_at%TYPE,
        p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
        p_collected_qty    IN     collection_lines.collected_qty%TYPE,
        p_collection_id    IN OUT collections.collection_id%TYPE
    );

    PROCEDURE pr_receive_collection (
        p_collection_id     IN  collections.collection_id%TYPE,
        p_received_at       IN  warehouse_receipts.received_at%TYPE,
        p_bottle_type_codes IN  SYS.ODCIVARCHAR2LIST,
        p_received_qtys     IN  SYS.ODCINUMBERLIST,
        p_damaged_qtys      IN  SYS.ODCINUMBERLIST,
        p_receipt_id        OUT warehouse_receipts.receipt_id%TYPE
    );

    FUNCTION fn_get_retailer_balance (
        p_retailer_code    IN retailers.retailer_code%TYPE,
        p_bottle_type_code IN bottle_types.bottle_type_code%TYPE
    ) RETURN NUMBER;

    PROCEDURE pr_get_retailer_balances (
        p_retailer_code IN  retailers.retailer_code%TYPE,
        p_rows          OUT t_balance_rows,
        p_batch_size    IN  NUMBER DEFAULT 100
    );
END pkg_bottle_operations;
/