
CREATE OR REPLACE PACKAGE BODY pkg_bottle_operations AS
    FUNCTION fn_checked_batch_size (
        p_batch_size IN NUMBER
    ) RETURN PLS_INTEGER IS
        c_max_batch_size CONSTANT PLS_INTEGER := 2147483647;
        e_invalid_batch_size EXCEPTION;
    BEGIN
        IF fn_is_whole_quantity(p_batch_size, 1) = 0
           OR p_batch_size > c_max_batch_size THEN
            RAISE e_invalid_batch_size;
        END IF;

        RETURN p_batch_size;
    EXCEPTION
        WHEN e_invalid_batch_size THEN
            RAISE_APPLICATION_ERROR(-20140, 'Batch size must be a whole number from 1 to 2147483647.');
    END fn_checked_batch_size;

    PROCEDURE pr_add_delivery (
        p_retailer_code    IN     retailers.retailer_code%TYPE,
        p_delivered_at     IN     deliveries.delivered_at%TYPE,
        p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
        p_delivered_qty    IN     delivery_lines.delivered_qty%TYPE,
        p_delivery_id      IN OUT deliveries.delivery_id%TYPE
    ) IS
    BEGIN
        pr_register_delivery(
            p_retailer_code, p_delivered_at, p_bottle_type_code,
            p_delivered_qty, p_delivery_id
        );
    END pr_add_delivery;

    PROCEDURE pr_add_collection (
        p_retailer_code    IN     retailers.retailer_code%TYPE,
        p_collected_at     IN     collections.collected_at%TYPE,
        p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
        p_collected_qty    IN     collection_lines.collected_qty%TYPE,
        p_collection_id    IN OUT collections.collection_id%TYPE
    ) IS
    BEGIN
        pr_register_collection(
            p_retailer_code, p_collected_at, p_bottle_type_code,
            p_collected_qty, p_collection_id
        );
    END pr_add_collection;

    PROCEDURE pr_receive_collection (
        p_collection_id     IN  collections.collection_id%TYPE,
        p_received_at       IN  warehouse_receipts.received_at%TYPE,
        p_bottle_type_codes IN  SYS.ODCIVARCHAR2LIST,
        p_received_qtys     IN  SYS.ODCINUMBERLIST,
        p_damaged_qtys      IN  SYS.ODCINUMBERLIST,
        p_receipt_id        OUT warehouse_receipts.receipt_id%TYPE
    ) IS
    BEGIN
        pr_record_warehouse_receipt(
            p_collection_id, p_received_at, p_bottle_type_codes,
            p_received_qtys, p_damaged_qtys, p_receipt_id
        );
    END pr_receive_collection;

    FUNCTION fn_get_retailer_balance (
        p_retailer_code    IN retailers.retailer_code%TYPE,
        p_bottle_type_code IN bottle_types.bottle_type_code%TYPE
    ) RETURN NUMBER IS
    BEGIN
        RETURN fn_retailer_balance(p_retailer_code, p_bottle_type_code);
    END fn_get_retailer_balance;

    PROCEDURE pr_get_retailer_balances (
        p_retailer_code IN  retailers.retailer_code%TYPE,
        p_rows          OUT t_balance_rows,
        p_batch_size    IN  NUMBER DEFAULT 100
    ) IS
        CURSOR cur_balances (p_code retailers.retailer_code%TYPE) IS
            SELECT b.*
            FROM vw_retailer_bottle_balance b
            WHERE b.retailer_code = p_code
            ORDER BY b.bottle_type_code;

        v_retailer_code retailers.retailer_code%TYPE;
        v_batch_size    PLS_INTEGER;
        v_batch         t_balance_rows;
    BEGIN
        v_batch_size := fn_checked_batch_size(p_batch_size);

        SELECT retailer_code
        INTO v_retailer_code
        FROM retailers
        WHERE retailer_code = p_retailer_code;

        p_rows.DELETE;
        OPEN cur_balances(v_retailer_code);
        LOOP
            FETCH cur_balances BULK COLLECT INTO v_batch LIMIT v_batch_size;
            EXIT WHEN v_batch.COUNT = 0;

            FOR i IN 1 .. v_batch.COUNT LOOP
                p_rows(p_rows.COUNT + 1) := v_batch(i);
            END LOOP;
        END LOOP;
        CLOSE cur_balances;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20141, 'The retailer code was not found.');
        WHEN OTHERS THEN
            IF cur_balances%ISOPEN THEN
                CLOSE cur_balances;
            END IF;
            RAISE;
    END pr_get_retailer_balances;
END pkg_bottle_operations;
/