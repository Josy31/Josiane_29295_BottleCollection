-- Akimanizanye Kayondo Josiane | Student ID 29295 | Group B
-- Beverage Distribution Empty Bottle Collection and Reconciliation System
-- Phase V: 06_pr_register_collection.sql

CREATE OR REPLACE PROCEDURE pr_register_collection (
    p_retailer_code    IN     retailers.retailer_code%TYPE,
    p_collected_at     IN     collections.collected_at%TYPE,
    p_bottle_type_code IN     bottle_types.bottle_type_code%TYPE,
    p_collected_qty    IN     collection_lines.collected_qty%TYPE,
    p_collection_id    IN OUT collections.collection_id%TYPE
) IS
    v_collection_id collections.collection_id%TYPE;
    v_retailer_code  retailers.retailer_code%TYPE;
    v_collected_at   collections.collected_at%TYPE;
    v_saved_at       collections.collected_at%TYPE;
    v_bottle_name    bottle_types.bottle_type_name%TYPE;
    v_receipt_count  PLS_INTEGER;
BEGIN
    SAVEPOINT register_collection_work;

    IF p_collected_at IS NULL OR fn_is_whole_quantity(p_collected_qty, 1) = 0 THEN
        RAISE_APPLICATION_ERROR(-20120, 'Enter a pickup time and a positive whole bottle count.');
    END IF;
    v_collected_at := p_collected_at;
    v_bottle_name := fn_bottle_type_name(p_bottle_type_code);

    IF p_collection_id IS NULL THEN
        SELECT retailer_code
        INTO v_retailer_code
        FROM retailers
        WHERE retailer_code = p_retailer_code;

        INSERT INTO collections (retailer_code, collected_at)
        VALUES (v_retailer_code, v_collected_at)
        RETURNING collection_id INTO v_collection_id;
    ELSE
        SELECT collection_id, retailer_code, collected_at
        INTO v_collection_id, v_retailer_code, v_saved_at
        FROM collections
        WHERE collection_id = p_collection_id
        FOR UPDATE;

        IF p_retailer_code IS NULL OR p_retailer_code <> v_retailer_code
           OR v_collected_at <> v_saved_at THEN
            RAISE_APPLICATION_ERROR(-20122, 'Retailer and time must match the existing collection.');
        END IF;

        SELECT COUNT(*)
        INTO v_receipt_count
        FROM warehouse_receipts
        WHERE collection_id = v_collection_id;

        IF v_receipt_count > 0 THEN
            RAISE_APPLICATION_ERROR(-20123, 'The warehouse has already received this collection.');
        END IF;
    END IF;

    INSERT INTO collection_lines (collection_id, bottle_type_code, collected_qty)
    VALUES (v_collection_id, p_bottle_type_code, p_collected_qty);

    p_collection_id := v_collection_id;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO register_collection_work;
        RAISE_APPLICATION_ERROR(-20121, 'The retailer or collection ID was not found.');
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK TO register_collection_work;
        RAISE_APPLICATION_ERROR(-20124, 'This collection already has a line for ' || v_bottle_name || '.');
    WHEN OTHERS THEN
        ROLLBACK TO register_collection_work;
        RAISE;
END pr_register_collection;
/