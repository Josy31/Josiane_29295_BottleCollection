-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System
-- Phase V: 07_pr_record_warehouse_receipt.sql

CREATE OR REPLACE PROCEDURE pr_record_warehouse_receipt (
    p_collection_id     IN  collections.collection_id%TYPE,
    p_received_at       IN  warehouse_receipts.received_at%TYPE,
    p_bottle_type_codes IN  SYS.ODCIVARCHAR2LIST,
    p_received_qtys     IN  SYS.ODCINUMBERLIST,
    p_damaged_qtys      IN  SYS.ODCINUMBERLIST,
    p_receipt_id        OUT warehouse_receipts.receipt_id%TYPE
) IS
    v_receipt_id       warehouse_receipts.receipt_id%TYPE;
    v_collected_at     collections.collected_at%TYPE;
    v_received_at      warehouse_receipts.received_at%TYPE;
    v_bottle_type_code bottle_types.bottle_type_code%TYPE;
    v_received_qty     warehouse_receipt_lines.received_qty%TYPE;
    v_damaged_qty      warehouse_receipt_lines.damaged_qty%TYPE;
    v_expected_lines   PLS_INTEGER;
    v_matches          PLS_INTEGER;
    v_input_lines      PLS_INTEGER;
BEGIN
    SAVEPOINT record_receipt_work;

    SELECT collected_at
    INTO v_collected_at
    FROM collections
    WHERE collection_id = p_collection_id
    FOR UPDATE;

    v_received_at := p_received_at;
    IF v_received_at IS NULL OR v_received_at < v_collected_at THEN
        RAISE_APPLICATION_ERROR(-20130, 'Receipt time must be on or after the pickup time.');
    END IF;

    SELECT COUNT(*)
    INTO v_expected_lines
    FROM collection_lines
    WHERE collection_id = p_collection_id;

    v_input_lines := p_bottle_type_codes.COUNT;
    IF v_input_lines = 0 OR v_input_lines <> v_expected_lines
       OR v_input_lines <> p_received_qtys.COUNT
       OR v_input_lines <> p_damaged_qtys.COUNT THEN
        RAISE_APPLICATION_ERROR(-20132, 'Provide a bottle type and both counts for every pickup line.');
    END IF;

    BEGIN
        INSERT INTO warehouse_receipts (collection_id, received_at)
        VALUES (p_collection_id, v_received_at)
        RETURNING receipt_id INTO v_receipt_id;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20131, 'This collection already has a warehouse receipt.');
    END;

    FOR i IN 1 .. v_input_lines LOOP
        v_bottle_type_code := p_bottle_type_codes(i);
        v_received_qty := p_received_qtys(i);
        v_damaged_qty := p_damaged_qtys(i);

        SELECT COUNT(*)
        INTO v_matches
        FROM collection_lines
        WHERE collection_id = p_collection_id
          AND bottle_type_code = v_bottle_type_code;

        IF v_matches = 0 THEN
            RAISE_APPLICATION_ERROR(-20132, 'A receipt bottle type does not appear in the pickup.');
        END IF;

        IF fn_is_whole_quantity(v_received_qty, 0) = 0
           OR fn_is_whole_quantity(v_damaged_qty, 0) = 0
           OR v_damaged_qty > v_received_qty THEN
            RAISE_APPLICATION_ERROR(-20133, 'Use whole counts with damaged between zero and received.');
        END IF;

        INSERT INTO warehouse_receipt_lines (
            receipt_id, bottle_type_code, received_qty, damaged_qty
        )
        VALUES (v_receipt_id, v_bottle_type_code, v_received_qty, v_damaged_qty);
    END LOOP;

    p_receipt_id := v_receipt_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO record_receipt_work;
        RAISE_APPLICATION_ERROR(-20134, 'The collection ID was not found.');
    WHEN COLLECTION_IS_NULL THEN
        ROLLBACK TO record_receipt_work;
        RAISE_APPLICATION_ERROR(-20132, 'Supply the bottle type, received count, and damaged count lists.');
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO record_receipt_work;
        RAISE_APPLICATION_ERROR(-20135, 'List each bottle type only once per receipt.');
    WHEN VALUE_ERROR THEN
        ROLLBACK TO record_receipt_work;
        RAISE_APPLICATION_ERROR(-20136, 'A receipt value exceeds the allowed size.');
    WHEN OTHERS THEN
        ROLLBACK TO record_receipt_work;
        RAISE;
END pr_record_warehouse_receipt;
/